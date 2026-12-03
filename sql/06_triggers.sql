-- =====================================================================
-- MediCita IPS · 06_triggers.sql
-- Fase 5.3: 5 triggers + pruebas
-- Autor: Oscar Mora
--
-- Error 1442: un trigger NO puede modificar la tabla que lo disparó.
--   * T-3 se dispara en appointments y escribe en appointment_status_history.
--   * T-4 se dispara en payments y actualiza invoices.
-- Ninguno toca su propia tabla, por eso no aparece el 1442.
-- =====================================================================

USE medicita_ips;

-- ---------------------------------------------------------------------
-- T-1 · trg_vital_signs_before_insert
-- Rechaza signos vitales imposibles con un mensaje claro en español.
-- (Los CHECK de la tabla son la segunda barrera: el trigger BEFORE se
-- ejecuta primero y explica cuál valor está mal.)
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_vital_signs_before_insert;
DELIMITER $$
CREATE TRIGGER trg_vital_signs_before_insert
BEFORE INSERT ON vital_signs
FOR EACH ROW
BEGIN
    DECLARE v_mensaje VARCHAR(255);

    IF NEW.systolic_bp NOT BETWEEN 60 AND 260 THEN
        SET v_mensaje = CONCAT('Presión sistólica imposible: ', NEW.systolic_bp, ' (rango 60–260)');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
    END IF;
    IF NEW.diastolic_bp NOT BETWEEN 30 AND 160 THEN
        SET v_mensaje = CONCAT('Presión diastólica imposible: ', NEW.diastolic_bp, ' (rango 30–160)');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
    END IF;
    IF NEW.diastolic_bp >= NEW.systolic_bp THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La presión diastólica debe ser menor que la sistólica';
    END IF;
    IF NEW.temperature_c NOT BETWEEN 30 AND 45 THEN
        SET v_mensaje = CONCAT('Temperatura imposible: ', NEW.temperature_c, ' °C (rango 30–45)');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
    END IF;
    IF NEW.heart_rate NOT BETWEEN 20 AND 250 THEN
        SET v_mensaje = CONCAT('Frecuencia cardíaca imposible: ', NEW.heart_rate, ' (rango 20–250)');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
    END IF;
END$$
DELIMITER ;

-- Pruebas T-1 (atención 201)
INSERT INTO vital_signs (attendance_id, measured_at, systolic_bp, diastolic_bp, heart_rate, temperature_c, weight_kg, height_cm)
VALUES (201, '2026-11-30 08:20:00', 128, 82, 76, 36.8, 72.40, 168.0);

-- ---------------------------------------------------------------------
-- T-2 · trg_invoices_before_delete
-- Las facturas nunca se borran (DIAN y auditoría): se anulan con
-- sp_anular_factura (08_dcl.sql).
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_invoices_before_delete;
DELIMITER $$
CREATE TRIGGER trg_invoices_before_delete
BEFORE DELETE ON invoices
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Las facturas no se borran: anúlela';
END$$
DELIMITER ;

-- Prueba T-2
SELECT id, invoice_number, status FROM invoices WHERE id = 1;   -- sigue ahí

-- ---------------------------------------------------------------------
-- T-3 · trg_appointments_after_update
-- Si cambió el estado, deja en el historial: anterior, nuevo, cuándo y quién.
--   cuándo → status_changed_at que puso quien hizo el cambio
--            (procedimiento o evento); si no lo cambió, NOW().
--   quién  → updated_by; si viene vacío, el usuario de MySQL (CURRENT_USER).
-- Es AFTER (no BEFORE) porque solo se registra lo que de verdad quedó guardado.
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_appointments_after_update;
DELIMITER $$
CREATE TRIGGER trg_appointments_after_update
AFTER UPDATE ON appointments
FOR EACH ROW
BEGIN
    IF NOT (OLD.status <=> NEW.status) THEN
        INSERT INTO appointment_status_history (appointment_id, old_status, new_status, changed_at, changed_by)
        VALUES (NEW.id,
                OLD.status,
                NEW.status,
                IF(NEW.status_changed_at IS NULL OR NEW.status_changed_at <=> OLD.status_changed_at,
                   NOW(), NEW.status_changed_at),
                COALESCE(NULLIF(TRIM(NEW.updated_by), ''), CURRENT_USER()));
    END IF;
END$$
DELIMITER ;

-- Pruebas T-3
-- a) La recepción confirma la cita 278 (cambio de estado → 1 fila nueva)
UPDATE appointments
SET status = 'CONFIRMADA', updated_by = 'recepcion.canaveral', status_changed_at = '2026-11-30 16:00:00'
WHERE id = 278;
-- b) sp_cancelar_cita ahora sí deja historial (cita 279)
CALL sp_cancelar_cita(279, 'ENFERMEDAD', 'recepcion.canaveral', '2026-11-30 16:05:00');
SELECT * FROM appointment_status_history WHERE appointment_id IN (278, 279) ORDER BY id;
-- c) Un UPDATE que NO cambia el estado no deja historial
UPDATE appointments SET updated_by = 'recepcion.canaveral' WHERE id = 278;
SELECT COUNT(*) AS filas_historial_278 FROM appointment_status_history WHERE appointment_id = 278;

-- ---------------------------------------------------------------------
-- T-4 · trg_payments_after_insert
-- Después de cada abono recalcula el estado de la factura:
--   saldo = 0 → PAGADA;  saldo > 0 → PARCIAL (una VENCIDA sigue VENCIDA).
-- También rechaza abonar a una factura ANULADA o pagar más que el saldo
-- (un SIGNAL en un AFTER deshace el INSERT del abono).
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_payments_after_insert;
DELIMITER $$
CREATE TRIGGER trg_payments_after_insert
AFTER INSERT ON payments
FOR EACH ROW
BEGIN
    DECLARE v_estado VARCHAR(10);
    DECLARE v_saldo  DECIMAL(12,2);

    SELECT status INTO v_estado FROM invoices WHERE id = NEW.invoice_id;

    IF v_estado = 'ANULADA' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se pueden registrar abonos a una factura anulada';
    END IF;

    SET v_saldo = fn_saldo_factura(NEW.invoice_id);   -- ya incluye este abono

    IF v_saldo < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El abono supera el saldo de la factura';
    END IF;

    UPDATE invoices
    SET status = CASE
                     WHEN v_saldo = 0          THEN 'PAGADA'
                     WHEN status = 'VENCIDA'   THEN 'VENCIDA'
                     ELSE 'PARCIAL'
                 END
    WHERE id = NEW.invoice_id;
END$$
DELIMITER ;

-- Pruebas T-4 sobre la factura recién creada por sp_facturar_atencion
-- (atención 201, PENDIENTE, total 39.000: copago 1.950 + EPS 37.050)
SET @f201 = (SELECT id FROM invoices WHERE attendance_id = 201);
SELECT id, status, total_amount, fn_saldo_factura(id) AS saldo FROM invoices WHERE id = @f201;
INSERT INTO payments (invoice_id, payment_method_id, amount, paid_at, reference)
VALUES (@f201, 1, 1950.00, '2026-11-30 09:00:00', NULL);
SELECT id, status, fn_saldo_factura(id) AS saldo FROM invoices WHERE id = @f201;   -- PARCIAL
INSERT INTO payments (invoice_id, payment_method_id, amount, paid_at, reference)
VALUES (@f201, 4, 37050.00, '2026-11-30 10:00:00', 'REF-EPS-201');
SELECT id, status, fn_saldo_factura(id) AS saldo FROM invoices WHERE id = @f201;   -- PAGADA

-- ---------------------------------------------------------------------
-- T-5 · trg_prescription_items_before_insert
-- Busca el paciente de la fórmula (fórmula → atención → cita → paciente)
-- y rechaza el medicamento si su PRINCIPIO ACTIVO está en sus alergias.
-- Como se compara el principio activo y no la marca, ninguna marca de
-- ibuprofeno (Advil, Motrin…) pasa para un alérgico al ibuprofeno.
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_prescription_items_before_insert;
DELIMITER $$
CREATE TRIGGER trg_prescription_items_before_insert
BEFORE INSERT ON prescription_items
FOR EACH ROW
BEGIN
    DECLARE v_paciente  BIGINT;
    DECLARE v_principio VARCHAR(80);
    DECLARE v_mensaje   VARCHAR(255);

    SELECT a.patient_id INTO v_paciente
    FROM prescriptions rx
    JOIN attendances t  ON t.id = rx.attendance_id
    JOIN appointments a ON a.id = t.appointment_id
    WHERE rx.id = NEW.prescription_id;

    SELECT ai.name INTO v_principio
    FROM medications m
    JOIN patient_allergies pa  ON pa.active_ingredient_id = m.active_ingredient_id
    JOIN active_ingredients ai ON ai.id = m.active_ingredient_id
    WHERE m.id = NEW.medication_id
      AND pa.patient_id = v_paciente
    LIMIT 1;

    IF v_principio IS NOT NULL THEN
        SET v_mensaje = CONCAT('El paciente es alérgico a ', v_principio, ': no se puede formular este medicamento');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
    END IF;
END$$
DELIMITER ;

-- Pruebas T-5: la fórmula 144 es de Valentina (paciente 6), alérgica al IBUPROFENO.
SELECT p.first_name, ai.name AS alergia
FROM patient_allergies pa
JOIN patients p ON p.id = pa.patient_id
JOIN active_ingredients ai ON ai.id = pa.active_ingredient_id
WHERE pa.patient_id = 6;
-- Funciona: Dolex (acetaminofén, id 5)
INSERT INTO prescription_items (prescription_id, medication_id, dose, frequency, duration_days)
VALUES (144, 5, '250 mg', 'cada 8 horas', 3);

-- =====================================================================
-- PRUEBAS QUE DEBEN FALLAR
-- Van todas al final para que Workbench cree primero todos los objetos.
-- Workbench se detiene en el primer error: ejecuta cada una con el
-- cursor encima y Cmd + Enter, o activa "continue on SQL script error".
-- El error que aparece ES el resultado correcto de la prueba.
-- =====================================================================

-- ⚠️ ESPERADO: ERROR 1644 (45000): Presión sistólica imposible: 1200 (rango 60–260)
INSERT INTO vital_signs (attendance_id, measured_at, systolic_bp, diastolic_bp, heart_rate, temperature_c, weight_kg, height_cm)
VALUES (201, '2026-11-30 08:25:00', 1200, 80, 76, 36.8, 72.40, 168.0);

-- ⚠️ ESPERADO: ERROR 1644 (45000): Temperatura imposible: 5.0 °C (rango 30–45)
INSERT INTO vital_signs (attendance_id, measured_at, systolic_bp, diastolic_bp, heart_rate, temperature_c, weight_kg, height_cm)
VALUES (201, '2026-11-30 08:25:00', 120, 80, 76, 5, 72.40, 168.0);

-- ⚠️ ESPERADO: ERROR 1644 (45000): La presión diastólica debe ser menor que la sistólica
INSERT INTO vital_signs (attendance_id, measured_at, systolic_bp, diastolic_bp, heart_rate, temperature_c, weight_kg, height_cm)
VALUES (201, '2026-11-30 08:25:00', 110, 120, 76, 36.5, 72.40, 168.0);

-- ⚠️ ESPERADO: ERROR 1644 (45000): Las facturas no se borran: anúlela
DELETE FROM invoices WHERE id = 1;

-- ⚠️ ESPERADO: ERROR 1644 (45000): El abono supera el saldo de la factura
INSERT INTO payments (invoice_id, payment_method_id, amount, paid_at, reference)
VALUES (@f201, 4, 99999.00, '2026-11-30 09:30:00', 'REF-PRUEBA');

-- ⚠️ ESPERADO: ERROR 1644 (45000): No se pueden registrar abonos a una factura anulada
INSERT INTO payments (invoice_id, payment_method_id, amount, paid_at, reference)
VALUES (70, 1, 1000.00, '2026-11-30 10:30:00', NULL);

-- ⚠️ ESPERADO: ERROR 1644 (45000): El paciente es alérgico a IBUPROFENO: no se puede formular este medicamento
-- (Motrin es otra marca, pero el principio activo es el mismo)
INSERT INTO prescription_items (prescription_id, medication_id, dose, frequency, duration_days)
VALUES (144, 4, '5 mL', 'cada 8 horas', 3);
