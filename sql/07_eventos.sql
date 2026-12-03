-- =====================================================================
-- MediCita IPS · 07_eventos.sql
-- Fase 5.4: 5 eventos + pruebas
-- Autor: Oscar Mora
--
-- Cómo se prueban sin esperar un día:
--   1. Cada evento se crea RECURRENTE (EVERY 1 DAY / EVERY 1 MONTH) pero
--      con STARTS CURRENT_TIMESTAMP + INTERVAL 2 SECOND: su primera
--      ejecución ocurre a los 2 segundos.
--   2. SELECT SLEEP(4) espera a que corra y luego se revisa el resultado.
--   3. Al final se reprograman a su hora real (madrugada / día 1 del mes)
--      y se apagan (DISABLE) para que no vuelvan a correr sobre los datos
--      de prueba. En producción bastaría con ALTER EVENT … ENABLE.
--
-- Dentro de los eventos se usa la FECHA DE CORTE (2026-11-30) y no
-- CURDATE(), porque los datos del proyecto están congelados a esa fecha.
-- En producción, v_corte sería CURDATE() - INTERVAL 1 DAY.
-- =====================================================================

USE medicita_ips;

-- El programador de eventos debe estar encendido.
SET GLOBAL event_scheduler = ON;
SHOW VARIABLES LIKE 'event_scheduler';

-- ---------------------------------------------------------------------
-- E-1 · evt_marcar_inasistencias_diario
-- Citas PROGRAMADA o CONFIRMADA que empezaron hasta el corte → NO_ASISTIO.
-- El historial lo escribe T-3 (el evento llena updated_by y la fecha).
-- ---------------------------------------------------------------------
DROP EVENT IF EXISTS evt_marcar_inasistencias_diario;

-- Antes: citas que quedaron abiertas en el pasado
SELECT id, start_at, status FROM appointments
WHERE status IN ('PROGRAMADA', 'CONFIRMADA') AND start_at < '2026-12-01';

DELIMITER $$
CREATE EVENT evt_marcar_inasistencias_diario
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP + INTERVAL 2 SECOND
ON COMPLETION PRESERVE
ENABLE
COMMENT 'E-1: marca NO_ASISTIO las citas abiertas que ya pasaron'
DO
BEGIN
    DECLARE v_corte DATE DEFAULT '2026-11-30';

    UPDATE appointments
    SET status            = 'NO_ASISTIO',
        updated_by        = 'evt_marcar_inasistencias_diario',
        status_changed_at = TIMESTAMP(v_corte, '23:59:00')
    WHERE status IN ('PROGRAMADA', 'CONFIRMADA')
      AND start_at < v_corte + INTERVAL 1 DAY;
END$$
DELIMITER ;

SELECT SLEEP(4);
-- Después: ya no hay citas abiertas en el pasado y el historial lo registra
SELECT id, start_at, status, updated_by FROM appointments
WHERE updated_by = 'evt_marcar_inasistencias_diario';
SELECT * FROM appointment_status_history
WHERE changed_by = 'evt_marcar_inasistencias_diario';

-- ---------------------------------------------------------------------
-- E-2 · evt_generar_recordatorios_diario
-- Un recordatorio PENDIENTE para cada cita del día siguiente al corte
-- (01/12) que todavía no tenga ninguno. Canal: CORREO si el paciente
-- tiene correo, si no SMS.
-- ---------------------------------------------------------------------
DROP EVENT IF EXISTS evt_generar_recordatorios_diario;

SELECT COUNT(*) AS citas_del_1_dic_sin_recordatorio
FROM appointments a
WHERE DATE(a.start_at) = '2026-12-01'
  AND a.status IN ('PROGRAMADA', 'CONFIRMADA')
  AND NOT EXISTS (SELECT 1 FROM reminders r WHERE r.appointment_id = a.id);

DELIMITER $$
CREATE EVENT evt_generar_recordatorios_diario
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP + INTERVAL 2 SECOND
ON COMPLETION PRESERVE
ENABLE
COMMENT 'E-2: crea los recordatorios de las citas de mañana'
DO
BEGIN
    DECLARE v_corte DATE DEFAULT '2026-11-30';

    INSERT INTO reminders (appointment_id, channel, scheduled_for, status)
    SELECT a.id,
           IF(p.email IS NULL, 'SMS', 'CORREO'),
           v_corte,
           'PENDIENTE'
    FROM appointments a
    JOIN patients p ON p.id = a.patient_id
    WHERE DATE(a.start_at) = v_corte + INTERVAL 1 DAY
      AND a.status IN ('PROGRAMADA', 'CONFIRMADA')
      AND NOT EXISTS (SELECT 1 FROM reminders r WHERE r.appointment_id = a.id);
END$$
DELIMITER ;

SELECT SLEEP(4);
SELECT r.id, r.appointment_id, r.channel, r.scheduled_for, r.status
FROM reminders r
JOIN appointments a ON a.id = r.appointment_id
WHERE DATE(a.start_at) = '2026-12-01'
ORDER BY r.appointment_id;

-- ---------------------------------------------------------------------
-- E-3 · evt_vencer_afiliaciones_diario
-- Inactiva las afiliaciones cuya fecha de fin ya pasó al corte.
-- (Paciente 7: su afiliación terminó el 15/11 y seguía activa.)
-- ---------------------------------------------------------------------
DROP EVENT IF EXISTS evt_vencer_afiliaciones_diario;

SELECT id, patient_id, end_date, is_active FROM affiliations
WHERE is_active = TRUE AND end_date < '2026-11-30';

DELIMITER $$
CREATE EVENT evt_vencer_afiliaciones_diario
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP + INTERVAL 2 SECOND
ON COMPLETION PRESERVE
ENABLE
COMMENT 'E-3: inactiva afiliaciones vencidas'
DO
BEGIN
    DECLARE v_corte DATE DEFAULT '2026-11-30';

    UPDATE affiliations
    SET is_active = FALSE
    WHERE is_active = TRUE
      AND end_date IS NOT NULL
      AND end_date < v_corte;
END$$
DELIMITER ;

SELECT SLEEP(4);
SELECT id, patient_id, end_date, is_active FROM affiliations WHERE patient_id = 7;

-- ---------------------------------------------------------------------
-- E-4 · evt_marcar_facturas_vencidas_diario
-- PENDIENTE o PARCIAL emitidas hace más de 30 días al corte → VENCIDA.
-- ---------------------------------------------------------------------
DROP EVENT IF EXISTS evt_marcar_facturas_vencidas_diario;

SELECT id, invoice_number, issued_at, status, fn_saldo_factura(id) AS saldo
FROM invoices
WHERE status IN ('PENDIENTE', 'PARCIAL')
  AND DATEDIFF('2026-11-30', issued_at) > 30;

DELIMITER $$
CREATE EVENT evt_marcar_facturas_vencidas_diario
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP + INTERVAL 2 SECOND
ON COMPLETION PRESERVE
ENABLE
COMMENT 'E-4: marca VENCIDA la cartera de más de 30 días'
DO
BEGIN
    DECLARE v_corte DATE DEFAULT '2026-11-30';

    UPDATE invoices
    SET status = 'VENCIDA'
    WHERE status IN ('PENDIENTE', 'PARCIAL')
      AND DATEDIFF(v_corte, issued_at) > 30;
END$$
DELIMITER ;

SELECT SLEEP(4);
SELECT status, COUNT(*) AS facturas FROM invoices GROUP BY status;

-- ---------------------------------------------------------------------
-- E-5 · evt_resumen_produccion_mensual
-- El día 1 de cada mes guarda, por médico, las atenciones y el valor
-- facturado (sin anuladas) del mes anterior. Con corte 30/11, "hoy" es
-- 01/12 y el mes anterior es noviembre de 2026.
-- ON DUPLICATE KEY UPDATE: si se vuelve a correr, actualiza en vez de
-- fallar contra UNIQUE(period_year, period_month, doctor_id).
-- ---------------------------------------------------------------------
DROP EVENT IF EXISTS evt_resumen_produccion_mensual;

DELIMITER $$
CREATE EVENT evt_resumen_produccion_mensual
ON SCHEDULE EVERY 1 MONTH
STARTS CURRENT_TIMESTAMP + INTERVAL 2 SECOND
ON COMPLETION PRESERVE
ENABLE
COMMENT 'E-5: resumen de producción del mes anterior'
DO
BEGIN
    DECLARE v_corte DATE DEFAULT '2026-11-30';
    DECLARE v_desde DATE;
    DECLARE v_hasta DATE;

    SET v_desde = DATE_FORMAT((v_corte + INTERVAL 1 DAY) - INTERVAL 1 MONTH, '%Y-%m-01');
    SET v_hasta = LAST_DAY(v_desde);

    INSERT INTO monthly_production_summary
          (period_year, period_month, doctor_id, attendances_count, billed_amount, generated_at)
    SELECT * FROM (
        SELECT YEAR(v_desde)  AS y,
               MONTH(v_desde) AS m,
               d.id           AS doc,
               COUNT(t.id)    AS atenciones,
               COALESCE(SUM(CASE WHEN f.status <> 'ANULADA' THEN f.total_amount END), 0) AS facturado,
               NOW()          AS generado
        FROM doctors d
        LEFT JOIN appointments a ON a.doctor_id = d.id
        LEFT JOIN attendances t  ON t.appointment_id = a.id
                                AND t.attended_at >= v_desde
                                AND t.attended_at <  v_hasta + INTERVAL 1 DAY
        LEFT JOIN invoices f     ON f.attendance_id = t.id
        GROUP BY d.id
    ) AS nuevo
    ON DUPLICATE KEY UPDATE attendances_count = nuevo.atenciones,
                            billed_amount     = nuevo.facturado,
                            generated_at      = nuevo.generado;
END$$
DELIMITER ;

SELECT SLEEP(4);
SELECT s.period_year, s.period_month, CONCAT(d.first_name, ' ', d.last_name) AS medico,
       s.attendances_count, s.billed_amount
FROM monthly_production_summary s
JOIN doctors d ON d.id = s.doctor_id
WHERE s.period_year = 2026 AND s.period_month = 11
ORDER BY s.billed_amount DESC;

-- ---------------------------------------------------------------------
-- Fin de las pruebas: los eventos quedan definidos y recurrentes, con su
-- hora real, pero APAGADOS para no volver a tocar los datos de prueba.
-- ---------------------------------------------------------------------
ALTER EVENT evt_marcar_inasistencias_diario
    ON SCHEDULE EVERY 1 DAY STARTS (CURRENT_DATE + INTERVAL 1 DAY + INTERVAL 30 MINUTE) DISABLE;
ALTER EVENT evt_generar_recordatorios_diario
    ON SCHEDULE EVERY 1 DAY STARTS (CURRENT_DATE + INTERVAL 1 DAY + INTERVAL 1 HOUR) DISABLE;
ALTER EVENT evt_vencer_afiliaciones_diario
    ON SCHEDULE EVERY 1 DAY STARTS (CURRENT_DATE + INTERVAL 1 DAY + INTERVAL 90 MINUTE) DISABLE;
ALTER EVENT evt_marcar_facturas_vencidas_diario
    ON SCHEDULE EVERY 1 DAY STARTS (CURRENT_DATE + INTERVAL 1 DAY + INTERVAL 2 HOUR) DISABLE;
ALTER EVENT evt_resumen_produccion_mensual
    ON SCHEDULE EVERY 1 MONTH STARTS (LAST_DAY(CURRENT_DATE) + INTERVAL 1 DAY + INTERVAL 3 HOUR) DISABLE;

SELECT event_name, interval_value, interval_field, starts, status, last_executed
FROM information_schema.events
WHERE event_schema = 'medicita_ips'
ORDER BY event_name;
