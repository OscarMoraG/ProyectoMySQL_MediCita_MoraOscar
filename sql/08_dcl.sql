-- =====================================================================
-- MediCita IPS · 08_dcl.sql
-- Fase 6: roles, usuarios, permisos, procedimiento de apoyo y pruebas
-- Autor: Oscar Mora
--
-- Principio de privilegio mínimo: cada rol recibe solo lo que su trabajo
-- necesita. Los cambios delicados (agendar, cancelar, facturar, anular)
-- se hacen solo con procedimientos: el rol tiene EXECUTE sobre el
-- procedimiento, pero no INSERT/UPDATE sobre la tabla.
-- Esto funciona porque los procedimientos son SQL SECURITY DEFINER (el
-- valor por defecto): corren con los permisos de quien los creó.
-- =====================================================================

USE medicita_ips;

-- ---------------------------------------------------------------------
-- Procedimiento de apoyo · sp_anular_factura(p_factura, p_fecha, p_motivo)
-- Rechaza: factura que no existe, ya anulada, motivo vacío o con abonos.
-- Así facturación nunca cambia el estado a mano:
--   PARCIAL/PAGADA → T-4 · VENCIDA → E-4 · ANULADA → este procedimiento.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_anular_factura;
DELIMITER $$
CREATE PROCEDURE sp_anular_factura(
    IN p_factura BIGINT,
    IN p_fecha   DATETIME,
    IN p_motivo  VARCHAR(255)
)
BEGIN
    DECLARE v_estado  VARCHAR(10);
    DECLARE v_mensaje VARCHAR(255);

    SELECT status INTO v_estado FROM invoices WHERE id = p_factura;

    IF v_estado IS NULL THEN
        SET v_mensaje = CONCAT('La factura ', p_factura, ' no existe');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
    END IF;
    IF v_estado = 'ANULADA' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La factura ya está anulada';
    END IF;
    IF p_motivo IS NULL OR TRIM(p_motivo) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El motivo de anulación es obligatorio';
    END IF;
    IF EXISTS (SELECT 1 FROM payments WHERE invoice_id = p_factura) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se puede anular una factura que tiene abonos';
    END IF;

    UPDATE invoices
    SET status      = 'ANULADA',
        voided_at   = p_fecha,
        void_reason = TRIM(p_motivo)
    WHERE id = p_factura;
END$$
DELIMITER ;

-- Pruebas sp_anular_factura
-- Funciona: una factura PENDIENTE sin abonos.
SET @f_anular = (SELECT f.id FROM invoices f
                 WHERE f.status = 'PENDIENTE'
                   AND NOT EXISTS (SELECT 1 FROM payments p WHERE p.invoice_id = f.id)
                 ORDER BY f.id LIMIT 1);
CALL sp_anular_factura(@f_anular, '2026-11-30 11:00:00', 'Servicio facturado al plan equivocado');
SELECT id, invoice_number, status, voided_at, void_reason FROM invoices WHERE id = @f_anular;

-- ---------------------------------------------------------------------
-- Limpieza previa (para que el script se pueda correr varias veces)
-- ---------------------------------------------------------------------
DROP USER IF EXISTS 'usr_recepcion'@'localhost', 'usr_medico'@'localhost',
                    'usr_facturacion'@'localhost', 'usr_auditor'@'localhost',
                    'usr_admin_bd'@'localhost';
DROP ROLE IF EXISTS rol_recepcion, rol_medico, rol_facturacion, rol_auditor, rol_admin_bd;

CREATE ROLE rol_recepcion, rol_medico, rol_facturacion, rol_auditor, rol_admin_bd;

-- ---------------------------------------------------------------------
-- rol_recepcion
-- Puede: consultar pacientes, médicos, agenda y catálogos; registrar
--        pacientes, agendar y cancelar SOLO con procedimientos.
-- No puede: ver datos clínicos ni de facturación; modificar citas directo.
-- ---------------------------------------------------------------------
GRANT SELECT ON medicita_ips.patients             TO rol_recepcion;
GRANT SELECT ON medicita_ips.patient_phones       TO rol_recepcion;
GRANT SELECT ON medicita_ips.emergency_contacts   TO rol_recepcion;
GRANT SELECT ON medicita_ips.document_types       TO rol_recepcion;
GRANT SELECT ON medicita_ips.cities               TO rol_recepcion;
GRANT SELECT ON medicita_ips.insurers             TO rol_recepcion;
GRANT SELECT ON medicita_ips.plans                TO rol_recepcion;
GRANT SELECT ON medicita_ips.affiliations         TO rol_recepcion;
GRANT SELECT ON medicita_ips.doctors              TO rol_recepcion;
GRANT SELECT ON medicita_ips.specialties          TO rol_recepcion;
GRANT SELECT ON medicita_ips.doctor_specialties   TO rol_recepcion;
GRANT SELECT ON medicita_ips.doctor_sites         TO rol_recepcion;
GRANT SELECT ON medicita_ips.doctor_schedules     TO rol_recepcion;
GRANT SELECT ON medicita_ips.doctor_absences      TO rol_recepcion;
GRANT SELECT ON medicita_ips.sites                TO rol_recepcion;
GRANT SELECT ON medicita_ips.offices              TO rol_recepcion;
GRANT SELECT ON medicita_ips.appointments         TO rol_recepcion;
GRANT SELECT ON medicita_ips.appointment_types    TO rol_recepcion;
GRANT SELECT ON medicita_ips.cancellation_reasons TO rol_recepcion;
GRANT SELECT ON medicita_ips.reminders            TO rol_recepcion;
GRANT EXECUTE ON PROCEDURE medicita_ips.sp_registrar_paciente TO rol_recepcion;
GRANT EXECUTE ON PROCEDURE medicita_ips.sp_agendar_cita       TO rol_recepcion;
GRANT EXECUTE ON PROCEDURE medicita_ips.sp_cancelar_cita      TO rol_recepcion;
GRANT EXECUTE ON FUNCTION  medicita_ips.fn_medico_disponible  TO rol_recepcion;

-- ---------------------------------------------------------------------
-- rol_medico
-- Puede: consultar pacientes y su agenda; registrar atenciones, signos
--        vitales, diagnósticos, procedimientos, fórmulas y laboratorio.
-- No puede: ver ni modificar facturación; borrar datos clínicos (sin DELETE).
-- Marca la cita ATENDIDA con sp_registrar_atencion (no tiene UPDATE sobre citas).
-- ---------------------------------------------------------------------
GRANT SELECT ON medicita_ips.patients           TO rol_medico;
GRANT SELECT ON medicita_ips.document_types     TO rol_medico;
GRANT SELECT ON medicita_ips.appointments       TO rol_medico;
GRANT SELECT ON medicita_ips.appointment_types  TO rol_medico;
GRANT SELECT ON medicita_ips.doctors            TO rol_medico;
GRANT SELECT ON medicita_ips.specialties        TO rol_medico;
GRANT SELECT ON medicita_ips.doctor_schedules   TO rol_medico;
GRANT SELECT ON medicita_ips.offices            TO rol_medico;
GRANT SELECT ON medicita_ips.sites              TO rol_medico;
GRANT SELECT ON medicita_ips.diagnoses          TO rol_medico;
GRANT SELECT ON medicita_ips.services           TO rol_medico;
GRANT SELECT ON medicita_ips.medications        TO rol_medico;
GRANT SELECT ON medicita_ips.active_ingredients TO rol_medico;
GRANT SELECT ON medicita_ips.lab_tests          TO rol_medico;
GRANT SELECT, INSERT, UPDATE ON medicita_ips.attendances           TO rol_medico;
GRANT SELECT, INSERT, UPDATE ON medicita_ips.vital_signs           TO rol_medico;
GRANT SELECT, INSERT, UPDATE ON medicita_ips.attendance_diagnoses  TO rol_medico;
GRANT SELECT, INSERT, UPDATE ON medicita_ips.attendance_procedures TO rol_medico;
GRANT SELECT, INSERT, UPDATE ON medicita_ips.prescriptions         TO rol_medico;
GRANT SELECT, INSERT, UPDATE ON medicita_ips.prescription_items    TO rol_medico;
GRANT SELECT, INSERT, UPDATE ON medicita_ips.lab_orders            TO rol_medico;
GRANT SELECT, INSERT, UPDATE ON medicita_ips.lab_order_items       TO rol_medico;
GRANT SELECT, INSERT, UPDATE ON medicita_ips.lab_results           TO rol_medico;
GRANT SELECT, INSERT, UPDATE ON medicita_ips.patient_allergies     TO rol_medico;
GRANT EXECUTE ON PROCEDURE medicita_ips.sp_registrar_atencion TO rol_medico;
GRANT EXECUTE ON FUNCTION  medicita_ips.fn_edad               TO rol_medico;
GRANT EXECUTE ON FUNCTION  medicita_ips.fn_imc                TO rol_medico;

-- ---------------------------------------------------------------------
-- rol_facturacion
-- Puede: consultar atenciones y tarifas; facturar con sp_facturar_atencion;
--        registrar abonos (INSERT en payments); anular con sp_anular_factura.
-- No puede: ver datos clínicos (diagnósticos, fórmulas, laboratorio);
--           UPDATE ni DELETE sobre invoices.
-- ---------------------------------------------------------------------
GRANT SELECT ON medicita_ips.attendances           TO rol_facturacion;
GRANT SELECT ON medicita_ips.attendance_procedures TO rol_facturacion;
GRANT SELECT ON medicita_ips.appointments          TO rol_facturacion;
GRANT SELECT ON medicita_ips.patients              TO rol_facturacion;
GRANT SELECT ON medicita_ips.document_types        TO rol_facturacion;
GRANT SELECT ON medicita_ips.doctors               TO rol_facturacion;
GRANT SELECT ON medicita_ips.offices               TO rol_facturacion;
GRANT SELECT ON medicita_ips.sites                 TO rol_facturacion;
GRANT SELECT ON medicita_ips.services              TO rol_facturacion;
GRANT SELECT ON medicita_ips.tariffs               TO rol_facturacion;
GRANT SELECT ON medicita_ips.plans                 TO rol_facturacion;
GRANT SELECT ON medicita_ips.insurers              TO rol_facturacion;
GRANT SELECT ON medicita_ips.affiliations          TO rol_facturacion;
GRANT SELECT ON medicita_ips.invoices              TO rol_facturacion;
GRANT SELECT ON medicita_ips.invoice_items         TO rol_facturacion;
GRANT SELECT ON medicita_ips.payment_methods       TO rol_facturacion;
GRANT SELECT ON medicita_ips.monthly_production_summary TO rol_facturacion;
GRANT SELECT, INSERT ON medicita_ips.payments      TO rol_facturacion;
GRANT EXECUTE ON PROCEDURE medicita_ips.sp_facturar_atencion  TO rol_facturacion;
GRANT EXECUTE ON PROCEDURE medicita_ips.sp_anular_factura     TO rol_facturacion;
GRANT EXECUTE ON PROCEDURE medicita_ips.sp_reporte_produccion TO rol_facturacion;
GRANT EXECUTE ON FUNCTION  medicita_ips.fn_saldo_factura      TO rol_facturacion;
GRANT EXECUTE ON FUNCTION  medicita_ips.fn_tarifa_vigente     TO rol_facturacion;

-- ---------------------------------------------------------------------
-- rol_auditor
-- Puede: leer todo, EXCEPTO el documento y los datos de contacto de los
--        pacientes. En patients se da SELECT solo sobre algunas columnas
--        (permiso por columnas); patient_phones y emergency_contacts no
--        se le dan.
-- No puede: modificar nada (solo SELECT).
-- ---------------------------------------------------------------------
GRANT SELECT (id, document_type_id, first_name, last_name, birth_date, sex, city_id, created_at)
      ON medicita_ips.patients TO rol_auditor;
GRANT SELECT ON medicita_ips.cities                     TO rol_auditor;
GRANT SELECT ON medicita_ips.sites                      TO rol_auditor;
GRANT SELECT ON medicita_ips.offices                    TO rol_auditor;
GRANT SELECT ON medicita_ips.specialties                TO rol_auditor;
GRANT SELECT ON medicita_ips.doctors                    TO rol_auditor;
GRANT SELECT ON medicita_ips.doctor_specialties         TO rol_auditor;
GRANT SELECT ON medicita_ips.doctor_sites               TO rol_auditor;
GRANT SELECT ON medicita_ips.doctor_schedules           TO rol_auditor;
GRANT SELECT ON medicita_ips.doctor_absences            TO rol_auditor;
GRANT SELECT ON medicita_ips.document_types             TO rol_auditor;
GRANT SELECT ON medicita_ips.insurers                   TO rol_auditor;
GRANT SELECT ON medicita_ips.plans                      TO rol_auditor;
GRANT SELECT ON medicita_ips.affiliations               TO rol_auditor;
GRANT SELECT ON medicita_ips.appointment_types          TO rol_auditor;
GRANT SELECT ON medicita_ips.cancellation_reasons       TO rol_auditor;
GRANT SELECT ON medicita_ips.appointments               TO rol_auditor;
GRANT SELECT ON medicita_ips.appointment_status_history TO rol_auditor;
GRANT SELECT ON medicita_ips.reminders                  TO rol_auditor;
GRANT SELECT ON medicita_ips.attendances                TO rol_auditor;
GRANT SELECT ON medicita_ips.satisfaction_surveys       TO rol_auditor;
GRANT SELECT ON medicita_ips.vital_signs                TO rol_auditor;
GRANT SELECT ON medicita_ips.diagnoses                  TO rol_auditor;
GRANT SELECT ON medicita_ips.attendance_diagnoses       TO rol_auditor;
GRANT SELECT ON medicita_ips.services                   TO rol_auditor;
GRANT SELECT ON medicita_ips.attendance_procedures      TO rol_auditor;
GRANT SELECT ON medicita_ips.active_ingredients         TO rol_auditor;
GRANT SELECT ON medicita_ips.medications                TO rol_auditor;
GRANT SELECT ON medicita_ips.patient_allergies          TO rol_auditor;
GRANT SELECT ON medicita_ips.prescriptions              TO rol_auditor;
GRANT SELECT ON medicita_ips.prescription_items         TO rol_auditor;
GRANT SELECT ON medicita_ips.lab_tests                  TO rol_auditor;
GRANT SELECT ON medicita_ips.lab_orders                 TO rol_auditor;
GRANT SELECT ON medicita_ips.lab_order_items            TO rol_auditor;
GRANT SELECT ON medicita_ips.lab_results                TO rol_auditor;
GRANT SELECT ON medicita_ips.tariffs                    TO rol_auditor;
GRANT SELECT ON medicita_ips.payment_methods            TO rol_auditor;
GRANT SELECT ON medicita_ips.invoices                   TO rol_auditor;
GRANT SELECT ON medicita_ips.invoice_items              TO rol_auditor;
GRANT SELECT ON medicita_ips.payments                   TO rol_auditor;
GRANT SELECT ON medicita_ips.monthly_production_summary TO rol_auditor;

-- ---------------------------------------------------------------------
-- rol_admin_bd: todo sobre medicita_ips y nada fuera de ella.
-- ---------------------------------------------------------------------
GRANT ALL PRIVILEGES ON medicita_ips.* TO rol_admin_bd;

-- ---------------------------------------------------------------------
-- Usuarios de prueba (contraseñas de práctica) y rol por defecto.
-- Sin SET DEFAULT ROLE el usuario entra sin ningún rol activo.
-- ---------------------------------------------------------------------
CREATE USER 'usr_recepcion'@'localhost'   IDENTIFIED BY 'Recepcion#2026';
CREATE USER 'usr_medico'@'localhost'      IDENTIFIED BY 'Medico#2026';
CREATE USER 'usr_facturacion'@'localhost' IDENTIFIED BY 'Facturacion#2026';
CREATE USER 'usr_auditor'@'localhost'     IDENTIFIED BY 'Auditor#2026';
CREATE USER 'usr_admin_bd'@'localhost'    IDENTIFIED BY 'AdminBD#2026';

GRANT rol_recepcion   TO 'usr_recepcion'@'localhost';
GRANT rol_medico      TO 'usr_medico'@'localhost';
GRANT rol_facturacion TO 'usr_facturacion'@'localhost';
GRANT rol_auditor     TO 'usr_auditor'@'localhost';
GRANT rol_admin_bd    TO 'usr_admin_bd'@'localhost';

SET DEFAULT ROLE ALL TO 'usr_recepcion'@'localhost', 'usr_medico'@'localhost',
                        'usr_facturacion'@'localhost', 'usr_auditor'@'localhost',
                        'usr_admin_bd'@'localhost';

-- ---------------------------------------------------------------------
-- Evidencia 1 · SHOW GRANTS de cada usuario (USING muestra lo que el rol le da)
-- ---------------------------------------------------------------------
SHOW GRANTS FOR 'usr_recepcion'@'localhost'   USING rol_recepcion;
SHOW GRANTS FOR 'usr_medico'@'localhost'      USING rol_medico;
SHOW GRANTS FOR 'usr_facturacion'@'localhost' USING rol_facturacion;
SHOW GRANTS FOR 'usr_auditor'@'localhost'     USING rol_auditor;
SHOW GRANTS FOR 'usr_admin_bd'@'localhost'    USING rol_admin_bd;

-- ---------------------------------------------------------------------
-- Evidencia 2 · Una acción permitida y una denegada por rol.
-- Se ejecutan en OTRA sesión, conectado con cada usuario, por ejemplo:
--     mysql -u usr_recepcion -p medicita_ips
-- Por eso van comentadas: este script corre como root. Debajo de cada
-- sentencia está la respuesta REAL que dio MySQL 8.0.
-- ---------------------------------------------------------------------

-- ===== usr_recepcion =====
-- ✅ SELECT id, first_name, last_name FROM patients WHERE id = 1;
--    1  Luis Alberto  Cárdenas Pinto
-- ✅ CALL sp_agendar_cita(16, 4, 1, 10, 2, '2026-12-08 10:00:00', 'usr_recepcion', @cita);
--    Query OK  (crea la cita y su historial)
-- ❌ UPDATE appointments SET status = 'CANCELADA' WHERE id = 278;
--    ERROR 1142 (42000): UPDATE command denied to user 'usr_recepcion'@'localhost' for table 'appointments'
-- ❌ SELECT * FROM attendance_diagnoses LIMIT 1;
--    ERROR 1142 (42000): SELECT command denied to user 'usr_recepcion'@'localhost' for table 'attendance_diagnoses'
-- ❌ CALL sp_facturar_atencion(202, '2026-11-30', @f);
--    ERROR 1370 (42000): execute command denied to user 'usr_recepcion'@'localhost' for routine 'medicita_ips.sp_facturar_atencion'

-- ===== usr_medico =====
-- ✅ INSERT INTO vital_signs (attendance_id, measured_at, systolic_bp, diastolic_bp, heart_rate, temperature_c, weight_kg, height_cm)
--    VALUES (202, '2026-11-30 09:20:00', 118, 76, 72, 36.6, 64.00, 160.0);
--    Query OK, 1 row affected
-- ✅ CALL sp_registrar_atencion(272, '2026-12-01 14:40:00', 'Dolor lumbar', 'svillamizar', @at);
--    Query OK  (la cita queda ATENDIDA y T-3 deja el historial)
-- ❌ SELECT * FROM invoices LIMIT 1;
--    ERROR 1142 (42000): SELECT command denied to user 'usr_medico'@'localhost' for table 'invoices'
-- ❌ DELETE FROM vital_signs WHERE id = 1;
--    ERROR 1142 (42000): DELETE command denied to user 'usr_medico'@'localhost' for table 'vital_signs'

-- ===== usr_facturacion =====
-- ✅ CALL sp_facturar_atencion(202, '2026-11-30', @f);
--    Query OK  (crea la factura FV-000202)
-- ✅ INSERT INTO payments (invoice_id, payment_method_id, amount, paid_at) VALUES (@f, 1, 1000.00, '2026-11-30 12:00:00');
--    Query OK  (T-4 la deja PARCIAL)
-- ❌ UPDATE invoices SET status = 'PAGADA' WHERE id = 3;
--    ERROR 1142 (42000): UPDATE command denied to user 'usr_facturacion'@'localhost' for table 'invoices'
-- ❌ SELECT * FROM prescriptions LIMIT 1;
--    ERROR 1142 (42000): SELECT command denied to user 'usr_facturacion'@'localhost' for table 'prescriptions'
-- ❌ DELETE FROM invoices WHERE id = 3;
--    ERROR 1142 (42000): DELETE command denied to user 'usr_facturacion'@'localhost' for table 'invoices'

-- ===== usr_auditor =====
-- ✅ SELECT id, first_name, last_name, birth_date FROM patients LIMIT 1;
--    1  Luis Alberto  Cárdenas Pinto  1955-03-14
-- ❌ SELECT document_number, email FROM patients LIMIT 1;
--    ERROR 1143 (42000): SELECT command denied to user 'usr_auditor'@'localhost' for column 'document_number' in table 'patients'
-- ❌ SELECT * FROM patient_phones LIMIT 1;
--    ERROR 1142 (42000): SELECT command denied to user 'usr_auditor'@'localhost' for table 'patient_phones'
-- ❌ UPDATE doctors SET is_active = FALSE WHERE id = 1;
--    ERROR 1142 (42000): UPDATE command denied to user 'usr_auditor'@'localhost' for table 'doctors'

-- ===== usr_admin_bd =====
-- ✅ CREATE TABLE medicita_ips.tmp_prueba_admin (id BIGINT AUTO_INCREMENT PRIMARY KEY);  DROP TABLE medicita_ips.tmp_prueba_admin;
--    Query OK
-- ❌ SELECT * FROM mysql.user LIMIT 1;
--    ERROR 1142 (42000): SELECT command denied to user 'usr_admin_bd'@'localhost' for table 'user'

-- =====================================================================
-- PRUEBAS QUE DEBEN FALLAR
-- Van todas al final para que Workbench cree primero todos los objetos.
-- Workbench se detiene en el primer error: ejecuta cada una con el
-- cursor encima y Cmd + Enter, o activa "continue on SQL script error".
-- El error que aparece ES el resultado correcto de la prueba.
-- =====================================================================

-- ⚠️ ESPERADO: ERROR 1644 (45000): La factura 99999 no existe
CALL sp_anular_factura(99999, '2026-11-30 11:00:00', 'No existe');

-- ⚠️ ESPERADO: ERROR 1644 (45000): La factura ya está anulada
CALL sp_anular_factura(70, '2026-11-30 11:00:00', 'Otra vez');

-- ⚠️ ESPERADO: ERROR 1644 (45000): El motivo de anulación es obligatorio
CALL sp_anular_factura(3, '2026-11-30 11:00:00', '   ');

-- ⚠️ ESPERADO: ERROR 1644 (45000): No se puede anular una factura que tiene abonos
CALL sp_anular_factura(3, '2026-11-30 11:00:00', 'Error de digitación');

-- ---------------------------------------------------------------------
-- Script de limpieza (descomentar para borrar usuarios y roles)
-- ---------------------------------------------------------------------
-- DROP USER IF EXISTS 'usr_recepcion'@'localhost', 'usr_medico'@'localhost',
--                     'usr_facturacion'@'localhost', 'usr_auditor'@'localhost',
--                     'usr_admin_bd'@'localhost';
-- DROP ROLE IF EXISTS rol_recepcion, rol_medico, rol_facturacion, rol_auditor, rol_admin_bd;
-- DROP PROCEDURE IF EXISTS sp_anular_factura;
