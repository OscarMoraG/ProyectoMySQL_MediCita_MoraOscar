-- =====================================================================
-- MediCita IPS · 05_procedimientos.sql
-- Fase 5.2: 5 procedimientos + 1 de apoyo + pruebas
-- Autor: Oscar Mora
--
-- Patrón de errores: se arma el mensaje en v_mensaje y se lanza con
-- SIGNAL SQLSTATE '45000' (error 1644 definido por el usuario).
-- =====================================================================

USE medicita_ips;

-- ---------------------------------------------------------------------
-- P-1 · sp_registrar_paciente: crea el paciente y su teléfono principal
-- en una sola transacción. Rechaza documento repetido dentro del tipo.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_registrar_paciente;
DELIMITER $$
CREATE PROCEDURE sp_registrar_paciente(
    IN  p_tipo_documento   VARCHAR(5),
    IN  p_numero_documento VARCHAR(20),
    IN  p_nombres          VARCHAR(60),
    IN  p_apellidos        VARCHAR(60),
    IN  p_fecha_nacimiento DATE,
    IN  p_sexo             VARCHAR(15),
    IN  p_direccion        VARCHAR(150),
    IN  p_ciudad           BIGINT,
    IN  p_correo           VARCHAR(120),
    IN  p_telefono         VARCHAR(20),
    OUT p_paciente_id      BIGINT
)
BEGIN
    DECLARE v_tipo_id  BIGINT;
    DECLARE v_mensaje  VARCHAR(255);

    -- Si algo falla después del START TRANSACTION, se deshace todo.
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT id INTO v_tipo_id FROM document_types WHERE code = p_tipo_documento;
    IF v_tipo_id IS NULL THEN
        SET v_mensaje = CONCAT('El tipo de documento ', COALESCE(p_tipo_documento, 'NULL'), ' no existe');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
    END IF;

    IF EXISTS (SELECT 1 FROM patients
               WHERE document_type_id = v_tipo_id AND document_number = p_numero_documento) THEN
        SET v_mensaje = CONCAT('Ya existe un paciente con documento ', p_tipo_documento, ' ', p_numero_documento);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
    END IF;

    IF p_telefono IS NULL OR TRIM(p_telefono) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El teléfono principal es obligatorio';
    END IF;

    START TRANSACTION;
        INSERT INTO patients (document_type_id, document_number, first_name, last_name, birth_date,
                              sex, address, city_id, email, created_at)
        VALUES (v_tipo_id, p_numero_documento, p_nombres, p_apellidos, p_fecha_nacimiento,
                p_sexo, p_direccion, p_ciudad, NULLIF(TRIM(p_correo), ''), NOW());
        SET p_paciente_id = LAST_INSERT_ID();

        INSERT INTO patient_phones (patient_id, phone_number, phone_type, is_main)
        VALUES (p_paciente_id, p_telefono, 'CELULAR', TRUE);
    COMMIT;
END$$
DELIMITER ;

-- Pruebas P-1
CALL sp_registrar_paciente('CC', '1098555777', 'Juliana', 'Rey Calderón', '2000-06-15', 'FEMENINO',
                           'Calle 36 # 27-50', 1, 'jrey@gmail.com', '3158887766', @nuevo_paciente);
SELECT @nuevo_paciente AS paciente_creado;
SELECT p.id, p.first_name, p.last_name, ph.phone_number, ph.is_main
FROM patients p JOIN patient_phones ph ON ph.patient_id = p.id
WHERE p.id = @nuevo_paciente;
-- El mismo número con OTRO tipo sí se permite (RP-01):
CALL sp_registrar_paciente('PA', '1098555777', 'Juliana', 'Rey Calderón', '2000-06-15', 'FEMENINO',
                           NULL, 1, NULL, '3158887766', @otro_paciente);
SELECT @otro_paciente AS mismo_numero_otro_tipo;

-- ---------------------------------------------------------------------
-- P-2 · sp_cancelar_cita: cancela una cita PROGRAMADA o CONFIRMADA.
-- El motivo es obligatorio y debe existir en el catálogo.
-- El historial lo escribe el trigger T-3 (por eso se llenan
-- updated_by y status_changed_at en el mismo UPDATE).
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_cancelar_cita;
DELIMITER $$
CREATE PROCEDURE sp_cancelar_cita(
    IN p_cita         BIGINT,
    IN p_motivo       VARCHAR(60),
    IN p_responsable  VARCHAR(60),
    IN p_fecha        DATETIME
)
BEGIN
    DECLARE v_estado     VARCHAR(15);
    DECLARE v_motivo_id  BIGINT;
    DECLARE v_mensaje    VARCHAR(255);

    SELECT status INTO v_estado FROM appointments WHERE id = p_cita;
    IF v_estado IS NULL THEN
        SET v_mensaje = CONCAT('La cita ', p_cita, ' no existe');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
    END IF;

    IF p_motivo IS NULL OR TRIM(p_motivo) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El motivo de cancelación es obligatorio';
    END IF;

    SELECT id INTO v_motivo_id FROM cancellation_reasons WHERE name = TRIM(p_motivo);
    IF v_motivo_id IS NULL THEN
        SET v_mensaje = CONCAT('El motivo "', p_motivo, '" no existe en el catálogo');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
    END IF;

    IF v_estado NOT IN ('PROGRAMADA', 'CONFIRMADA') THEN
        SET v_mensaje = CONCAT('No se puede cancelar una cita en estado ', v_estado);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
    END IF;

    IF p_responsable IS NULL OR TRIM(p_responsable) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El responsable de la cancelación es obligatorio';
    END IF;

    UPDATE appointments
    SET status                 = 'CANCELADA',
        cancellation_reason_id = v_motivo_id,
        updated_by             = p_responsable,
        status_changed_at      = p_fecha
    WHERE id = p_cita;
END$$
DELIMITER ;

-- Pruebas P-2. Ojo: el historial de esta cancelación lo escribe T-3, que
-- se crea en 06_triggers.sql; allí se repite la prueba y se ve el historial.
CALL sp_cancelar_cita(277, 'VIAJE', 'recepcion.cabecera', '2026-11-30 10:15:00');
SELECT id, status, cancellation_reason_id, updated_by, status_changed_at FROM appointments WHERE id = 277;

-- ---------------------------------------------------------------------
-- P-3 · sp_agendar_cita: agenda validando, cada cosa con su mensaje:
--   1) paciente, médico, tipo y consultorio existen
--   2) el médico tiene la especialidad
--   3) el médico atiende en la sede del consultorio
--   4) el médico está disponible (fn_medico_disponible)
--   5) el consultorio está libre en ese intervalo
-- Registra también la primera fila del historial (NULL → PROGRAMADA).
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_agendar_cita;
DELIMITER $$
CREATE PROCEDURE sp_agendar_cita(
    IN  p_paciente     BIGINT,
    IN  p_medico       BIGINT,
    IN  p_especialidad BIGINT,
    IN  p_consultorio  BIGINT,
    IN  p_tipo_cita    BIGINT,
    IN  p_inicio       DATETIME,
    IN  p_responsable  VARCHAR(60),
    OUT p_cita_id      BIGINT
)
BEGIN
    DECLARE v_duracion  INT;
    DECLARE v_sede      BIGINT;
    DECLARE v_fin       DATETIME;
    DECLARE v_ahora     DATETIME;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF NOT EXISTS (SELECT 1 FROM patients WHERE id = p_paciente) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El paciente no existe';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM doctors WHERE id = p_medico AND is_active = TRUE) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El médico no existe o no está activo';
    END IF;

    SELECT duration_min INTO v_duracion FROM appointment_types WHERE id = p_tipo_cita;
    IF v_duracion IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El tipo de cita no existe';
    END IF;

    SELECT site_id INTO v_sede FROM offices WHERE id = p_consultorio;
    IF v_sede IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El consultorio no existe';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM doctor_specialties
                   WHERE doctor_id = p_medico AND specialty_id = p_especialidad) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El médico no tiene la especialidad indicada';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM doctor_sites
                   WHERE doctor_id = p_medico AND site_id = v_sede) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El médico no atiende en la sede del consultorio';
    END IF;

    IF fn_medico_disponible(p_medico, p_inicio, v_duracion) = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El médico no está disponible: fuera de horario, con novedad o con otra cita';
    END IF;

    SET v_fin = p_inicio + INTERVAL v_duracion MINUTE;
    IF EXISTS (SELECT 1
               FROM appointments a
               JOIN appointment_types t ON t.id = a.appointment_type_id
               WHERE a.office_id = p_consultorio
                 AND a.status <> 'CANCELADA'
                 AND a.start_at < v_fin
                 AND p_inicio   < a.start_at + INTERVAL t.duration_min MINUTE) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El consultorio ya está ocupado en ese horario';
    END IF;

    SET v_ahora = NOW();
    START TRANSACTION;
        INSERT INTO appointments (patient_id, doctor_id, specialty_id, office_id, appointment_type_id,
                                  start_at, status, created_at, created_by, status_changed_at, updated_by)
        VALUES (p_paciente, p_medico, p_especialidad, p_consultorio, p_tipo_cita,
                p_inicio, 'PROGRAMADA', v_ahora, p_responsable, v_ahora, p_responsable);
        SET p_cita_id = LAST_INSERT_ID();

        INSERT INTO appointment_status_history (appointment_id, old_status, new_status, changed_at, changed_by)
        VALUES (p_cita_id, NULL, 'PROGRAMADA', v_ahora, p_responsable);
    COMMIT;
END$$
DELIMITER ;

-- Pruebas P-3
-- Funciona: Pabón (2) es pediatra Y dermatólogo, y atiende en Cabecera Y en
-- Girón. Aquí atiende DERMATOLOGIA (5) en Girón, consultorio 302 (id 8),
-- el jueves 3 de diciembre: el caso de la 4FN.
CALL sp_agendar_cita(8, 2, 5, 8, 2, '2026-12-03 09:00:00', 'recepcion.giron', @cita_nueva);
SELECT @cita_nueva AS cita_creada;
SELECT * FROM appointment_status_history WHERE appointment_id = @cita_nueva;

-- ---------------------------------------------------------------------
-- P-4 · sp_facturar_atencion: factura una atención en UNA transacción.
--   * plan = el de la afiliación vigente el DÍA DE LA ATENCIÓN;
--     si no hay ninguna, PARTICULAR (copago 100 %).
--   * un renglón por servicio prestado, con fn_tarifa_vigente del día
--     de la atención (precio copiado: si la tarifa cambia, la factura no).
--   * patient_amount = total × copago; insurer_amount = el resto.
-- Si cualquier paso falla (por ejemplo, un servicio sin tarifa), el
-- EXIT HANDLER hace ROLLBACK y no queda factura a medias.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_facturar_atencion;
DELIMITER $$
CREATE PROCEDURE sp_facturar_atencion(
    IN  p_atencion    BIGINT,
    IN  p_fecha       DATE,
    OUT p_factura_id  BIGINT
)
BEGIN
    DECLARE v_fecha_atencion DATE;
    DECLARE v_paciente       BIGINT;
    DECLARE v_aseguradora    BIGINT;
    DECLARE v_plan           BIGINT;
    DECLARE v_copago         DECIMAL(5,2);
    DECLARE v_total          DECIMAL(12,2);
    DECLARE v_parte_paciente DECIMAL(12,2);
    DECLARE v_factura_previa VARCHAR(20);
    DECLARE v_mensaje        VARCHAR(255);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_factura_id = NULL;
        RESIGNAL;
    END;

    SELECT DATE(t.attended_at), a.patient_id
      INTO v_fecha_atencion, v_paciente
    FROM attendances t
    JOIN appointments a ON a.id = t.appointment_id
    WHERE t.id = p_atencion;

    IF v_fecha_atencion IS NULL THEN
        SET v_mensaje = CONCAT('La atención ', p_atencion, ' no existe');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
    END IF;

    SELECT invoice_number INTO v_factura_previa FROM invoices WHERE attendance_id = p_atencion;
    IF v_factura_previa IS NOT NULL THEN
        SET v_mensaje = CONCAT('La atención ', p_atencion, ' ya fue facturada (', v_factura_previa, ')');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM attendance_procedures WHERE attendance_id = p_atencion) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La atención no tiene servicios para facturar';
    END IF;

    -- Afiliación vigente el día de la atención (puede no haber ninguna).
    SELECT insurer_id, plan_id INTO v_aseguradora, v_plan
    FROM affiliations
    WHERE patient_id = v_paciente
      AND start_date <= v_fecha_atencion
      AND (end_date IS NULL OR end_date >= v_fecha_atencion)
    ORDER BY start_date DESC
    LIMIT 1;

    IF v_plan IS NULL THEN
        SET v_aseguradora = NULL;
        SELECT id INTO v_plan FROM plans WHERE name = 'PARTICULAR';
    END IF;
    SELECT copay_percentage INTO v_copago FROM plans WHERE id = v_plan;

    START TRANSACTION;
        INSERT INTO invoices (invoice_number, attendance_id, insurer_id, plan_id, copay_percentage,
                              issued_at, total_amount, patient_amount, insurer_amount, status)
        VALUES (CONCAT('FV-', LPAD(p_atencion, 6, '0')), p_atencion, v_aseguradora, v_plan, v_copago,
                p_fecha, 0, 0, 0, 'PENDIENTE');
        SET p_factura_id = LAST_INSERT_ID();

        -- Si un servicio no tiene tarifa, fn_tarifa_vigente lanza error → ROLLBACK.
        INSERT INTO invoice_items (invoice_id, service_id, quantity, unit_price)
        SELECT p_factura_id, ap.service_id, ap.quantity,
               fn_tarifa_vigente(ap.service_id, v_plan, v_fecha_atencion)
        FROM attendance_procedures ap
        WHERE ap.attendance_id = p_atencion;

        SELECT SUM(line_total) INTO v_total FROM invoice_items WHERE invoice_id = p_factura_id;
        SET v_parte_paciente = ROUND(v_total * v_copago / 100, 2);

        UPDATE invoices
        SET total_amount   = v_total,
            patient_amount = v_parte_paciente,
            insurer_amount = v_total - v_parte_paciente
        WHERE id = p_factura_id;
    COMMIT;
END$$
DELIMITER ;

-- Pruebas P-4
-- Funciona: la atención 201 (30/11) no tiene factura.
CALL sp_facturar_atencion(201, '2026-11-30', @factura);
SELECT f.invoice_number, f.plan_id, f.copay_percentage, f.total_amount, f.patient_amount, f.insurer_amount, f.status
FROM invoices f WHERE f.id = @factura;
SELECT * FROM invoice_items WHERE invoice_id = @factura;


-- ---------------------------------------------------------------------
-- P-5 · sp_reporte_produccion: con un CURSOR recorre los médicos y, para
-- cada uno, calcula atenciones, valor facturado (sin anuladas) y
-- promedio por atención en el rango. Devuelve el reporte con un SELECT.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_reporte_produccion;
DELIMITER $$
CREATE PROCEDURE sp_reporte_produccion(IN p_desde DATE, IN p_hasta DATE)
BEGIN
    DECLARE v_fin        BOOLEAN DEFAULT FALSE;
    DECLARE v_medico_id  BIGINT;
    DECLARE v_medico     VARCHAR(130);
    DECLARE v_atenciones INT;
    DECLARE v_facturado  DECIMAL(12,2);

    DECLARE cur_medicos CURSOR FOR
        SELECT id, CONCAT(first_name, ' ', last_name) FROM doctors ORDER BY last_name;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = TRUE;

    IF p_desde IS NULL OR p_hasta IS NULL OR p_hasta < p_desde THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Rango de fechas inválido';
    END IF;

    DROP TEMPORARY TABLE IF EXISTS tmp_reporte_produccion;
    CREATE TEMPORARY TABLE tmp_reporte_produccion (
        medico                 VARCHAR(130),
        atenciones             INT,
        valor_facturado        DECIMAL(12,2),
        promedio_por_atencion  DECIMAL(12,2)
    );

    OPEN cur_medicos;
    recorrer: LOOP
        FETCH cur_medicos INTO v_medico_id, v_medico;
        IF v_fin THEN
            LEAVE recorrer;
        END IF;

        SELECT COUNT(*) INTO v_atenciones
        FROM attendances t
        JOIN appointments a ON a.id = t.appointment_id
        WHERE a.doctor_id = v_medico_id
          AND t.attended_at >= p_desde
          AND t.attended_at <  p_hasta + INTERVAL 1 DAY;

        SELECT COALESCE(SUM(f.total_amount), 0) INTO v_facturado
        FROM invoices f
        JOIN attendances t  ON t.id = f.attendance_id
        JOIN appointments a ON a.id = t.appointment_id
        WHERE a.doctor_id = v_medico_id
          AND f.status <> 'ANULADA'
          AND t.attended_at >= p_desde
          AND t.attended_at <  p_hasta + INTERVAL 1 DAY;

        INSERT INTO tmp_reporte_produccion
        VALUES (v_medico, v_atenciones, v_facturado,
                IF(v_atenciones = 0, 0, ROUND(v_facturado / v_atenciones, 2)));
    END LOOP;
    CLOSE cur_medicos;

    SELECT * FROM tmp_reporte_produccion ORDER BY valor_facturado DESC;
    DROP TEMPORARY TABLE tmp_reporte_produccion;
END$$
DELIMITER ;

-- Pruebas P-5
CALL sp_reporte_produccion('2026-11-01', '2026-11-30');

-- ---------------------------------------------------------------------
-- Procedimiento de apoyo · sp_registrar_atencion
-- El médico no tiene UPDATE sobre appointments (ver 08_dcl.sql). Para
-- marcar una cita como ATENDIDA usa este procedimiento, que cambia el
-- estado (T-3 deja el historial) y crea la atención en una transacción.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_registrar_atencion;
DELIMITER $$
CREATE PROCEDURE sp_registrar_atencion(
    IN  p_cita         BIGINT,
    IN  p_fecha        DATETIME,
    IN  p_motivo       VARCHAR(255),
    IN  p_responsable  VARCHAR(60),
    OUT p_atencion_id  BIGINT
)
BEGIN
    DECLARE v_estado  VARCHAR(15);
    DECLARE v_mensaje VARCHAR(255);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT status INTO v_estado FROM appointments WHERE id = p_cita;
    IF v_estado IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cita no existe';
    END IF;
    IF v_estado NOT IN ('PROGRAMADA', 'CONFIRMADA') THEN
        SET v_mensaje = CONCAT('Solo se atiende una cita PROGRAMADA o CONFIRMADA; esta está ', v_estado);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
    END IF;
    IF p_motivo IS NULL OR TRIM(p_motivo) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El motivo de consulta es obligatorio';
    END IF;

    START TRANSACTION;
        UPDATE appointments
        SET status = 'ATENDIDA', updated_by = p_responsable, status_changed_at = p_fecha
        WHERE id = p_cita;

        INSERT INTO attendances (appointment_id, attended_at, consultation_reason)
        VALUES (p_cita, p_fecha, p_motivo);
        SET p_atencion_id = LAST_INSERT_ID();
    COMMIT;
END$$
DELIMITER ;

-- Pruebas del procedimiento de apoyo
-- (la cita 254 del 30/11 quedó PROGRAMADA: el paciente sí llegó)
CALL sp_registrar_atencion(254, '2026-11-30 13:25:00', 'Control de rutina', 'lgomez', @atencion_nueva);
SELECT a.id, a.status, t.id AS atencion, t.attended_at
FROM appointments a JOIN attendances t ON t.appointment_id = a.id WHERE a.id = 254;

-- =====================================================================
-- PRUEBAS QUE DEBEN FALLAR
-- Van todas al final para que Workbench cree primero todos los objetos.
-- Workbench se detiene en el primer error: ejecuta cada una con el
-- cursor encima y Cmd + Enter, o activa "continue on SQL script error".
-- El error que aparece ES el resultado correcto de la prueba.
-- =====================================================================

-- ⚠️ ESPERADO: ERROR 1644 (45000): Ya existe un paciente con documento CC 1098555777
CALL sp_registrar_paciente('CC', '1098555777', 'Otra', 'Persona', '1990-01-01', 'FEMENINO',
                           NULL, 1, NULL, '3000000001', @duplicado);

-- ⚠️ ESPERADO: ERROR 1644 (45000): El tipo de documento XX no existe
CALL sp_registrar_paciente('XX', '123', 'Otra', 'Persona', '1990-01-01', 'FEMENINO',
                           NULL, 1, NULL, '3000000001', @tipo_malo);

-- ⚠️ ESPERADO: ERROR 1644 (45000): El motivo de cancelación es obligatorio
CALL sp_cancelar_cita(278, '', 'recepcion.canaveral', '2026-11-30 10:20:00');

-- ⚠️ ESPERADO: ERROR 1644 (45000): El motivo "PEREZA" no existe en el catálogo
CALL sp_cancelar_cita(278, 'PEREZA', 'recepcion.canaveral', '2026-11-30 10:20:00');

-- ⚠️ ESPERADO: ERROR 1644 (45000): No se puede cancelar una cita en estado ATENDIDA
CALL sp_cancelar_cita(1, 'OLVIDO', 'recepcion.cabecera', '2026-11-30 10:25:00');

-- ⚠️ ESPERADO: ERROR 1644 (45000): No se puede cancelar una cita en estado CANCELADA
CALL sp_cancelar_cita(277, 'OLVIDO', 'recepcion.cabecera', '2026-11-30 10:30:00');

-- ⚠️ ESPERADO: ERROR 1644 (45000): El médico no tiene la especialidad indicada
CALL sp_agendar_cita(8, 3, 6, 1, 2, '2026-12-03 09:00:00', 'recepcion.cabecera', @c1);

-- ⚠️ ESPERADO: ERROR 1644 (45000): El médico no atiende en la sede del consultorio
CALL sp_agendar_cita(8, 3, 1, 4, 2, '2026-12-03 09:00:00', 'recepcion.canaveral', @c2);

-- ⚠️ ESPERADO: ERROR 1644 (45000): El médico no está disponible: fuera de horario, con novedad o con otra cita
CALL sp_agendar_cita(8, 8, 1, 1, 2, '2026-12-02 14:00:00', 'recepcion.cabecera', @c3);

-- ⚠️ ESPERADO: ERROR 1644 (45000): El consultorio ya está ocupado en ese horario
-- (Rincón está libre a las 07:40, pero el consultorio 102 lo usa Duarte)
CALL sp_agendar_cita(8, 3, 1, 2, 2, '2026-12-01 07:40:00', 'recepcion.cabecera', @c4);

-- ⚠️ ESPERADO: ERROR 1644 (45000): La atención 201 ya fue facturada (FV-000201)
CALL sp_facturar_atencion(201, '2026-11-30', @factura_doble);

-- Transacción: se agrega a la atención 204 un servicio SIN tarifa. La
-- factura alcanza a insertarse, pero el renglón falla → ROLLBACK total.
INSERT INTO services (cups_code, name) VALUES ('999999', 'Servicio de prueba sin tarifa');
INSERT INTO attendance_procedures (attendance_id, service_id, quantity)
VALUES (204, LAST_INSERT_ID(), 1);
-- ⚠️ ESPERADO: ERROR 1644 (45000): No hay tarifa vigente para el servicio 13 y el plan 1 en la fecha 2026-11-30
CALL sp_facturar_atencion(204, '2026-11-30', @factura_fallida);
SELECT COUNT(*) AS facturas_de_la_204_debe_ser_0 FROM invoices WHERE attendance_id = 204;
-- Limpieza de la prueba
DELETE FROM attendance_procedures
WHERE attendance_id = 204
  AND service_id = (SELECT id FROM services WHERE cups_code = '999999');
DELETE FROM services WHERE cups_code = '999999';

-- ⚠️ ESPERADO: ERROR 1644 (45000): Rango de fechas inválido
CALL sp_reporte_produccion('2026-11-30', '2026-11-01');

-- ⚠️ ESPERADO: ERROR 1644 (45000): Solo se atiende una cita PROGRAMADA o CONFIRMADA; esta está CANCELADA
CALL sp_registrar_atencion(277, '2026-12-07 07:40:00', 'Control', 'asalazar', @x);
