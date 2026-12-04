-- ============================================================
-- EXAMEN #1 · PROGRAMA DE PACIENTES CRÓNICOS
-- Ejecutar después de 01 a 08
-- ============================================================

/* ===========================================================
   1. DDL
   =========================================================== */
USE medicita_ips;

DROP TABLE IF EXISTS program_alerts;
DROP TABLE IF EXISTS control_measurements;
DROP TABLE IF EXISTS program_controls;
DROP TABLE IF EXISTS program_enrollments;
DROP TABLE IF EXISTS program_goals;

-- Metas por programa e indicador (RC-06). NULL = sin límite.
CREATE TABLE program_goals (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  program ENUM('HIPERTENSION','DIABETES') NOT NULL,
  indicator ENUM('PRESION_SISTOLICA','PRESION_DIASTOLICA','GLUCOSA_AYUNAS','HBA1C','IMC','LDL') NOT NULL,
  min_value DECIMAL(8,2) NULL,
  max_value DECIMAL(8,2) NULL,
  unit VARCHAR(10) NOT NULL,
  UNIQUE (program, indicator),
  CHECK (min_value IS NOT NULL OR max_value IS NOT NULL),
  CHECK (min_value IS NULL OR max_value IS NULL OR max_value > min_value)
);

-- Inscripciones (RC-02 a RC-05). Nada se borra: se egresa.
CREATE TABLE program_enrollments (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  patient_id BIGINT NOT NULL,
  doctor_id BIGINT NOT NULL,
  program ENUM('HIPERTENSION','DIABETES') NOT NULL,
  enrolled_on DATE NOT NULL,
  interval_days INT NOT NULL CHECK (interval_days IN (30,60,90)),
  status ENUM('ACTIVA','EGRESADA') NOT NULL DEFAULT 'ACTIVA',
  discharged_on DATE NULL,
  discharge_reason VARCHAR(100) NULL,
  FOREIGN KEY (patient_id) REFERENCES patients(id),
  FOREIGN KEY (doctor_id) REFERENCES doctors(id),
  UNIQUE (patient_id, program),
  CHECK ((status = 'EGRESADA') = (discharged_on IS NOT NULL AND discharge_reason IS NOT NULL)),
  CHECK (status = 'EGRESADA' OR (discharged_on IS NULL AND discharge_reason IS NULL)),
  CHECK (discharged_on IS NULL OR discharged_on >= enrolled_on)
);

-- Controles (RC-07, RC-08). attendance_id opcional y único.
CREATE TABLE program_controls (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  enrollment_id BIGINT NOT NULL,
  attendance_id BIGINT NULL UNIQUE,
  scheduled_on DATE NOT NULL,
  control_type ENUM('ENFERMERIA','MEDICINA') NOT NULL,
  status ENUM('PROGRAMADO','REALIZADO','INCUMPLIDO','CANCELADO') NOT NULL DEFAULT 'PROGRAMADO',
  performed_at DATETIME NULL,
  notes VARCHAR(300) NULL,
  FOREIGN KEY (enrollment_id) REFERENCES program_enrollments(id),
  FOREIGN KEY (attendance_id) REFERENCES attendances(id),
  UNIQUE (enrollment_id, scheduled_on),
  CHECK ((status = 'REALIZADO') = (performed_at IS NOT NULL))
);

-- Mediciones (RC-09). "Control realizado" lo valida el trigger.
CREATE TABLE control_measurements (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  control_id BIGINT NOT NULL,
  indicator ENUM('PRESION_SISTOLICA','PRESION_DIASTOLICA','GLUCOSA_AYUNAS','HBA1C','IMC','LDL') NOT NULL,
  measured_value DECIMAL(8,2) NOT NULL CHECK (measured_value > 0),
  FOREIGN KEY (control_id) REFERENCES program_controls(id),
  UNIQUE (control_id, indicator)
);

-- Alertas (RC-10 a RC-12).
CREATE TABLE program_alerts (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  enrollment_id BIGINT NOT NULL,
  measurement_id BIGINT NULL,
  alert_type ENUM('FUERA_DE_META','SIN_CONTROL') NOT NULL,
  status ENUM('ABIERTA','GESTIONADA') NOT NULL DEFAULT 'ABIERTA',
  created_at DATETIME NOT NULL,
  managed_at DATETIME NULL,
  detail VARCHAR(300) NOT NULL,
  management_note VARCHAR(300) NULL,
  FOREIGN KEY (enrollment_id) REFERENCES program_enrollments(id),
  FOREIGN KEY (measurement_id) REFERENCES control_measurements(id),
  CHECK ((alert_type = 'FUERA_DE_META') = (measurement_id IS NOT NULL)),
  CHECK ((status = 'GESTIONADA') = (managed_at IS NOT NULL))
);
/* ===========================================================
   2. DML
   =========================================================== */
USE medicita_ips;

-- Metas aprobadas por el comité (las 10 de la entrevista 1)
INSERT INTO program_goals (program, indicator, min_value, max_value, unit) VALUES
('HIPERTENSION','PRESION_SISTOLICA',  NULL, 139,  'mmHg'),
('HIPERTENSION','PRESION_DIASTOLICA', NULL, 89,   'mmHg'),
('HIPERTENSION','IMC',                18.5, 24.9, 'kg/m²'),
('HIPERTENSION','LDL',                NULL, 129,  'mg/dL'),
('DIABETES','GLUCOSA_AYUNAS',         80,   130,  'mg/dL'),
('DIABETES','HBA1C',                  NULL, 6.9,  '%'),
('DIABETES','PRESION_SISTOLICA',      NULL, 139,  'mmHg'),
('DIABETES','PRESION_DIASTOLICA',     NULL, 89,   'mmHg'),
('DIABETES','IMC',                    18.5, 24.9, 'kg/m²'),
('DIABETES','LDL',                    NULL, 99,   'mg/dL');

-- Inscripciones. Pacientes 4, 12 y 14 están en los dos programas (RC-03).
-- La inscripción 5 está EGRESADA con fecha y motivo (RC-05).
-- Quedan sin inscribir: 23 y 26 (I10), 18 y 15 en diabetes (E11) -> consulta 4.
INSERT INTO program_enrollments (patient_id, doctor_id, program, enrolled_on, interval_days, status, discharged_on, discharge_reason) VALUES
(1,  1, 'HIPERTENSION', '2026-09-15', 30, 'ACTIVA',   NULL,         NULL),
(4,  2, 'HIPERTENSION', '2026-09-20', 60, 'ACTIVA',   NULL,         NULL),
(4,  2, 'DIABETES',     '2026-09-20', 60, 'ACTIVA',   NULL,         NULL),
(10, 3, 'HIPERTENSION', '2026-10-01', 30, 'ACTIVA',   NULL,         NULL),
(12, 4, 'HIPERTENSION', '2026-10-05', 90, 'EGRESADA', '2026-11-10', 'TRASLADO'),
(12, 4, 'DIABETES',     '2026-10-05', 30, 'ACTIVA',   NULL,         NULL),
(14, 5, 'HIPERTENSION', '2026-10-10', 60, 'ACTIVA',   NULL,         NULL),
(14, 5, 'DIABETES',     '2026-10-10', 30, 'ACTIVA',   NULL,         NULL),
(15, 6, 'HIPERTENSION', '2026-10-12', 30, 'ACTIVA',   NULL,         NULL),
(20, 7, 'HIPERTENSION', '2026-10-15', 30, 'ACTIVA',   NULL,         NULL);

-- Controles en los 4 estados. El control de MEDICINA (enrollment 3) se enlaza
-- con la atención más reciente de ese paciente (RC-08).
-- Control PROGRAMADO antes del corte: el de la inscripción 9 (evento).
-- Controles PROGRAMADO en diciembre: consulta 1.
INSERT INTO program_controls (enrollment_id, attendance_id, scheduled_on, control_type, status, performed_at, notes) VALUES
(1, NULL, '2026-10-15', 'ENFERMERIA', 'REALIZADO',  '2026-10-15 09:00:00', 'Primer control'),
(1, NULL, '2026-11-14', 'ENFERMERIA', 'INCUMPLIDO', NULL,                  'No asistió'),
(2, NULL, '2026-11-25', 'ENFERMERIA', 'REALIZADO',  '2026-11-25 08:30:00', NULL),
(2, NULL, '2026-12-10', 'ENFERMERIA', 'PROGRAMADO', NULL,                  NULL),
(3, (SELECT a.id FROM attendances a JOIN appointments ap ON ap.id = a.appointment_id
     WHERE ap.patient_id = 4 ORDER BY a.attended_at DESC LIMIT 1),
      '2026-11-19', 'MEDICINA',   'REALIZADO',  '2026-11-19 10:00:00', 'Hecho dentro de la consulta'),
(3, NULL, '2026-12-15', 'ENFERMERIA', 'PROGRAMADO', NULL,                  NULL),
(4, NULL, '2026-10-05', 'ENFERMERIA', 'REALIZADO',  '2026-10-05 07:45:00', NULL),
(4, NULL, '2026-11-04', 'ENFERMERIA', 'CANCELADO',  NULL,                  'Cancelado por el paciente'),
(6, NULL, '2026-11-12', 'ENFERMERIA', 'REALIZADO',  '2026-11-12 09:15:00', NULL),
(6, NULL, '2026-12-12', 'ENFERMERIA', 'PROGRAMADO', NULL,                  NULL),
(7, NULL, '2026-12-05', 'ENFERMERIA', 'PROGRAMADO', NULL,                  NULL),
(9, NULL, '2026-11-20', 'ENFERMERIA', 'PROGRAMADO', NULL,                  'Vencido: lo pasa el evento a INCUMPLIDO'),
(8, NULL, '2026-11-10', 'ENFERMERIA', 'REALIZADO',  '2026-11-10 08:00:00', NULL),
(10,NULL, '2026-12-08', 'ENFERMERIA', 'PROGRAMADO', NULL,                  NULL);

-- Mediciones (solo en controles REALIZADO: ids 1, 3, 5, 7, 9, 13).
-- La glucosa 95 en un control de hipertensión no tiene meta: se guarda y no genera alerta.
INSERT INTO control_measurements (control_id, indicator, measured_value) VALUES
(1,  'PRESION_SISTOLICA',  132),
(1,  'IMC',                27.50),
(3,  'PRESION_SISTOLICA',  152),
(3,  'PRESION_DIASTOLICA', 94),
(3,  'LDL',                120),
(3,  'GLUCOSA_AYUNAS',     95),
(5,  'GLUCOSA_AYUNAS',     165),
(5,  'HBA1C',              7.80),
(7,  'PRESION_SISTOLICA',  138),
(9,  'GLUCOSA_AYUNAS',     110),
(9,  'HBA1C',              6.50),
(13, 'PRESION_SISTOLICA',  145),
(13, 'GLUCOSA_AYUNAS',     70);

-- Alertas coherentes: una FUERA_DE_META por cada medición fuera de meta
-- (mediciones 2, 3, 4, 7, 8, 12, 13), creadas a mano porque el trigger aún no existe,
-- más alertas SIN_CONTROL de inscripciones atrasadas.
INSERT INTO program_alerts (enrollment_id, measurement_id, alert_type, status, created_at, managed_at, detail, management_note) VALUES
(1, 2,    'FUERA_DE_META', 'GESTIONADA', '2026-10-15 09:00:00', '2026-10-20 10:00:00', 'IMC 27.50 fuera de meta (18.5 a 24.9)',        'Se llamó al paciente, inicia dieta'),
(2, 3,    'FUERA_DE_META', 'ABIERTA',    '2026-11-25 08:30:00', NULL,                  'PRESION_SISTOLICA 152 fuera de meta (máx 139)', NULL),
(2, 4,    'FUERA_DE_META', 'ABIERTA',    '2026-11-25 08:30:00', NULL,                  'PRESION_DIASTOLICA 94 fuera de meta (máx 89)',  NULL),
(3, 7,    'FUERA_DE_META', 'GESTIONADA', '2026-11-19 10:00:00', '2026-11-21 09:00:00', 'GLUCOSA_AYUNAS 165 fuera de meta (80 a 130)',  'Ajuste de dosis con el médico'),
(3, 8,    'FUERA_DE_META', 'ABIERTA',    '2026-11-19 10:00:00', NULL,                  'HBA1C 7.80 fuera de meta (máx 6.9)',            NULL),
(8, 12,   'FUERA_DE_META', 'ABIERTA',    '2026-11-10 08:00:00', NULL,                  'PRESION_SISTOLICA 145 fuera de meta (máx 139)', NULL),
(8, 13,   'FUERA_DE_META', 'ABIERTA',    '2026-11-10 08:00:00', NULL,                  'GLUCOSA_AYUNAS 70 fuera de meta (80 a 130)',    NULL),
(1, NULL, 'SIN_CONTROL',   'ABIERTA',    '2026-11-30 06:00:00', NULL,                  'Lleva 46 días sin control, intervalo 30',       NULL),
(4, NULL, 'SIN_CONTROL',   'ABIERTA',    '2026-11-30 06:00:00', NULL,                  'Lleva 56 días sin control, intervalo 30',       NULL),
(10,NULL, 'SIN_CONTROL',   'ABIERTA',    '2026-11-30 06:00:00', NULL,                  'Lleva 46 días sin control, intervalo 30',       NULL),
(9, NULL, 'SIN_CONTROL',   'ABIERTA',    '2026-11-30 06:00:00', NULL,                  'Lleva 49 días sin control, intervalo 30',       NULL);

-- UPDATE con su SELECT previo
SELECT id, status, notes FROM program_controls WHERE id = 4;
UPDATE program_controls SET notes = 'Paciente confirmó asistencia' WHERE id = 4;
SELECT id, status, notes FROM program_controls WHERE id = 4;
-- Ajuste: la inscripción debe ser igual o posterior al primer diagnóstico (RC-02)
SELECT id, patient_id, program, enrolled_on FROM program_enrollments WHERE id IN (3, 5);
UPDATE program_enrollments SET enrolled_on = '2026-09-29' WHERE id = 3;
UPDATE program_enrollments SET enrolled_on = '2026-10-20' WHERE id = 5;
SELECT id, patient_id, program, enrolled_on FROM program_enrollments WHERE id IN (3, 5);

-- Verificación RC-02: debe devolver 0 filas (toda inscripción tiene su diagnóstico a la fecha o antes)
SELECT pe.id FROM program_enrollments pe
WHERE NOT EXISTS (
  SELECT 1 FROM attendances a
  JOIN appointments ap ON ap.id = a.appointment_id
  JOIN attendance_diagnoses ad ON ad.attendance_id = a.id
  JOIN diagnoses d ON d.id = ad.diagnosis_id
  WHERE ap.patient_id = pe.patient_id
    AND d.code = IF(pe.program = 'HIPERTENSION', 'I10', 'E11')
    AND DATE(a.attended_at) <= pe.enrolled_on);

-- Errores provocados (córrelos al final, uno por uno)
-- ⚠️ ESPERADO: ERROR 1062 (inscripción duplicada: paciente 1 ya está en HIPERTENSION)
INSERT INTO program_enrollments (patient_id, doctor_id, program, enrolled_on, interval_days)
VALUES (1, 1, 'HIPERTENSION', '2026-11-01', 30);
-- ⚠️ ESPERADO: ERROR 3819 (meta con máximo menor que el mínimo)
INSERT INTO program_goals (program, indicator, min_value, max_value, unit)
VALUES ('DIABETES','IMC', 30, 20, 'kg/m²');
/* ===========================================================
   3. DQL
   Fecha de corte: 2026-11-30 (incluido)
   =========================================================== */
USE medicita_ips;

-- Consulta 1 · ¿A quién hay que llamar en diciembre?
-- Negocio: la jefe de enfermería prepara llamadas de confirmación.
-- Técnica: JOIN entre control, inscripción, paciente y médico, y LEFT JOIN
-- al teléfono principal para que el control salga aunque no tenga teléfono.
SELECT pc.scheduled_on AS fecha_control,
       CONCAT(p.first_name, ' ', p.last_name) AS paciente,
       ph.phone_number AS telefono_principal,
       pe.program AS programa,
       pc.control_type AS tipo_control,
       CONCAT(d.first_name, ' ', d.last_name) AS medico_tratante
FROM program_controls pc
JOIN program_enrollments pe ON pe.id = pc.enrollment_id
JOIN patients p ON p.id = pe.patient_id
JOIN doctors d ON d.id = pe.doctor_id
LEFT JOIN patient_phones ph ON ph.patient_id = p.id AND ph.is_main = TRUE
WHERE pc.status = 'PROGRAMADO'
  AND pc.scheduled_on >= '2026-12-01' AND pc.scheduled_on < '2027-01-01'
ORDER BY pc.scheduled_on, paciente;

-- Consulta 2 · ¿Qué mediciones de noviembre se salieron de la meta?
-- Negocio: revisión del comité. Técnica: JOIN con program_goals por programa e
-- indicador (si no hay meta, el JOIN descarta la fila) y comparación solo
-- contra los límites que no son NULL.
SELECT DATE(pc.performed_at) AS fecha,
       CONCAT(p.first_name, ' ', p.last_name) AS paciente,
       pe.program AS programa,
       cm.indicator AS indicador,
       cm.measured_value AS valor,
       g.min_value AS meta_minima,
       g.max_value AS meta_maxima
FROM control_measurements cm
JOIN program_controls pc ON pc.id = cm.control_id
JOIN program_enrollments pe ON pe.id = pc.enrollment_id
JOIN patients p ON p.id = pe.patient_id
JOIN program_goals g ON g.program = pe.program AND g.indicator = cm.indicator
WHERE pc.status = 'REALIZADO'
  AND pc.performed_at >= '2026-11-01' AND pc.performed_at < '2026-12-01'
  AND ((g.min_value IS NOT NULL AND cm.measured_value < g.min_value)
    OR (g.max_value IS NOT NULL AND cm.measured_value > g.max_value))
ORDER BY fecha, paciente, indicador;

-- Consulta 3 · Cumplimiento por médico tratante
-- Negocio: la Dra. Ortiz habla con los médicos. Técnica: GROUP BY con
-- agregados condicionales (SUM de una comparación). Se excluyen los
-- CANCELADO y los controles con fecha posterior al corte.
SELECT CONCAT(d.first_name, ' ', d.last_name) AS medico_tratante,
       COUNT(*) AS controles_debidos,
       SUM(pc.status = 'REALIZADO') AS realizados,
       SUM(pc.status <> 'REALIZADO') AS no_realizados,
       ROUND(100 * SUM(pc.status = 'REALIZADO') / COUNT(*), 2) AS porcentaje_cumplimiento
FROM program_controls pc
JOIN program_enrollments pe ON pe.id = pc.enrollment_id
JOIN doctors d ON d.id = pe.doctor_id
WHERE pc.scheduled_on <= '2026-11-30' AND pc.status <> 'CANCELADO'
GROUP BY d.id, d.first_name, d.last_name
ORDER BY porcentaje_cumplimiento ASC, medico_tratante;

-- Consulta 4 · ¿A quién falta inscribir?
-- Negocio: búsqueda activa. Técnica: NOT EXISTS (cuenta también la inscripción
-- egresada) y tabla derivada que traduce el código CIE-10 al programa.
SELECT p.document_number AS documento,
       CONCAT(p.first_name, ' ', p.last_name) AS paciente,
       prog.program AS programa_sugerido,
       MAX(DATE(a.attended_at)) AS ultimo_diagnostico
FROM patients p
JOIN appointments ap ON ap.patient_id = p.id
JOIN attendances a ON a.appointment_id = ap.id
JOIN attendance_diagnoses ad ON ad.attendance_id = a.id
JOIN diagnoses d ON d.id = ad.diagnosis_id
JOIN (SELECT 'I10' AS code, 'HIPERTENSION' AS program
      UNION ALL
      SELECT 'E11', 'DIABETES') prog ON prog.code = d.code
WHERE NOT EXISTS (SELECT 1 FROM program_enrollments pe
                  WHERE pe.patient_id = p.id AND pe.program = prog.program)
GROUP BY p.id, p.document_number, p.first_name, p.last_name, prog.program
ORDER BY paciente;

-- Consulta 5 · ¿Quién está atrasado?
-- Negocio: inscripciones activas con más días sin control que su intervalo.
-- Técnica: CTE (primero el último control realizado hasta el corte con
-- subconsulta correlacionada, luego los días); si nunca vino, se cuenta
-- desde la fecha de inscripción con COALESCE.
WITH ultimo AS (
  SELECT pe.id, pe.patient_id, pe.program, pe.interval_days, pe.enrolled_on,
         (SELECT MAX(DATE(pc.performed_at))
          FROM program_controls pc
          WHERE pc.enrollment_id = pe.id AND pc.status = 'REALIZADO'
            AND DATE(pc.performed_at) <= '2026-11-30') AS ultimo_control
  FROM program_enrollments pe
  WHERE pe.status = 'ACTIVA'
),
dias AS (
  SELECT u.*, DATEDIFF('2026-11-30', COALESCE(u.ultimo_control, u.enrolled_on)) AS dias_sin_control
  FROM ultimo u
)
SELECT CONCAT(p.first_name, ' ', p.last_name) AS paciente,
       x.program AS programa,
       x.interval_days AS intervalo_dias,
       x.ultimo_control,
       x.dias_sin_control,
       x.dias_sin_control - x.interval_days AS dias_de_atraso
FROM dias x
JOIN patients p ON p.id = x.patient_id
WHERE x.dias_sin_control > x.interval_days
ORDER BY dias_de_atraso DESC, paciente;

-- ⭐ Consulta 6 (bonificación) · Última presión de cada hipertenso
-- Negocio: una sola pantalla. Técnica: UNION ALL de las tomas del programa y
-- de los signos vitales, ROW_NUMBER() para quedarse con la más reciente por
-- paciente y comparación contra la meta máxima.
WITH tomas AS (
  SELECT pe.patient_id, pc.performed_at AS toma, 'PROGRAMA' AS origen, cm.measured_value AS sistolica
  FROM control_measurements cm
  JOIN program_controls pc ON pc.id = cm.control_id
  JOIN program_enrollments pe ON pe.id = pc.enrollment_id
  WHERE cm.indicator = 'PRESION_SISTOLICA' AND pc.performed_at < '2026-12-01'
  UNION ALL
  SELECT ap.patient_id, vs.measured_at, 'CONSULTA', vs.systolic_bp
  FROM vital_signs vs
  JOIN attendances a ON a.id = vs.attendance_id
  JOIN appointments ap ON ap.id = a.appointment_id
  WHERE vs.systolic_bp IS NOT NULL AND vs.measured_at < '2026-12-01'
),
ordenadas AS (
  SELECT t.*, ROW_NUMBER() OVER (PARTITION BY t.patient_id ORDER BY t.toma DESC) AS rn
  FROM tomas t
)
SELECT CONCAT(p.first_name, ' ', p.last_name) AS paciente,
       o.toma AS ultima_toma,
       o.origen,
       o.sistolica,
       g.max_value AS meta_maxima,
       IF(o.sistolica > g.max_value, 'FUERA_DE_META', 'EN_META') AS estado
FROM program_enrollments pe
JOIN patients p ON p.id = pe.patient_id
JOIN ordenadas o ON o.patient_id = pe.patient_id AND o.rn = 1
JOIN program_goals g ON g.program = 'HIPERTENSION' AND g.indicator = 'PRESION_SISTOLICA'
WHERE pe.program = 'HIPERTENSION' AND pe.status = 'ACTIVA'
ORDER BY (o.sistolica > g.max_value) DESC, o.sistolica DESC, paciente;
/* ===========================================================
   4. DQL avanzado
   =========================================================== */
USE medicita_ips;

-- ---------- 4.1 Función ----------
DROP FUNCTION IF EXISTS fn_dias_sin_control;
DELIMITER $$
CREATE FUNCTION fn_dias_sin_control(p_inscripcion BIGINT, p_fecha DATE)
RETURNS INT
READS SQL DATA
BEGIN
  DECLARE v_inscrita DATE;
  DECLARE v_ultimo DATE;

  SELECT enrolled_on INTO v_inscrita
  FROM program_enrollments WHERE id = p_inscripcion;

  IF v_inscrita IS NULL THEN
    RETURN NULL;
  END IF;

  SELECT MAX(DATE(performed_at)) INTO v_ultimo
  FROM program_controls
  WHERE enrollment_id = p_inscripcion
    AND status = 'REALIZADO'
    AND DATE(performed_at) <= p_fecha;

  RETURN DATEDIFF(p_fecha, COALESCE(v_ultimo, v_inscrita));
END$$
DELIMITER ;

-- Pruebas de la función
SELECT fn_dias_sin_control(1, '2026-11-30') AS atrasado;            -- esperado: 46
SELECT fn_dias_sin_control(10, '2026-11-30') AS nunca_ha_venido;    -- esperado: 46 (desde la inscripción)
SELECT fn_dias_sin_control(2, '2026-11-30') AS al_dia;              -- esperado: 5
SELECT fn_dias_sin_control(2, '2026-11-01') AS fecha_anterior;      -- esperado: 42 (el control del 25-nov no cuenta)
SELECT fn_dias_sin_control(9999, '2026-11-30') AS no_existe;        -- esperado: NULL

-- ---------- 4.2 Procedimiento ----------
-- Decisión de diseño: "paciente activo" = existe y no tiene una inscripción
-- egresada por FALLECIMIENTO (patients no tiene columna de activo).
DROP PROCEDURE IF EXISTS sp_inscribir_paciente_cronico;
DELIMITER $$
CREATE PROCEDURE sp_inscribir_paciente_cronico(
  IN p_paciente BIGINT,
  IN p_programa VARCHAR(20),
  IN p_medico BIGINT,
  IN p_fecha DATE,
  IN p_intervalo_dias INT,
  OUT p_inscripcion_id BIGINT)
BEGIN
  DECLARE v_codigo VARCHAR(10);
  DECLARE v_n INT;
  DECLARE v_activo TINYINT;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  -- 1. programa válido
  IF p_programa NOT IN ('HIPERTENSION', 'DIABETES') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El programa no existe: use HIPERTENSION o DIABETES';
  END IF;
  SET v_codigo = IF(p_programa = 'HIPERTENSION', 'I10', 'E11');

  -- 2. intervalo válido
  IF p_intervalo_dias NOT IN (30, 60, 90) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El intervalo debe ser 30, 60 o 90 días';
  END IF;

  -- 3. paciente existe y está activo
  SELECT COUNT(*) INTO v_n FROM patients WHERE id = p_paciente;
  IF v_n = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El paciente no existe';
  END IF;
  SELECT COUNT(*) INTO v_n FROM program_enrollments
  WHERE patient_id = p_paciente AND discharge_reason = 'FALLECIMIENTO';
  IF v_n > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El paciente no está activo (egresado por fallecimiento)';
  END IF;

  -- 4. médico existe y está activo
  SELECT COUNT(*) INTO v_n FROM doctors WHERE id = p_medico AND is_active = TRUE;
  IF v_n = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El médico tratante no existe o está inactivo';
  END IF;

  -- 5. diagnóstico del programa confirmado en una atención de esa fecha o anterior
  SELECT COUNT(*) INTO v_n
  FROM attendances a
  JOIN appointments ap ON ap.id = a.appointment_id
  JOIN attendance_diagnoses ad ON ad.attendance_id = a.id
  JOIN diagnoses d ON d.id = ad.diagnosis_id
  WHERE ap.patient_id = p_paciente AND d.code = v_codigo AND DATE(a.attended_at) <= p_fecha;
  IF v_n = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El paciente no tiene el diagnóstico del programa confirmado a esa fecha';
  END IF;

  -- 6. no está inscrito en ese programa
  SELECT COUNT(*) INTO v_n FROM program_enrollments
  WHERE patient_id = p_paciente AND program = p_programa;
  IF v_n > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El paciente ya está inscrito en ese programa';
  END IF;

  -- inscripción y primer control: todo o nada
  START TRANSACTION;
    INSERT INTO program_enrollments (patient_id, doctor_id, program, enrolled_on, interval_days)
    VALUES (p_paciente, p_medico, p_programa, p_fecha, p_intervalo_dias);
    SET p_inscripcion_id = LAST_INSERT_ID();

    INSERT INTO program_controls (enrollment_id, scheduled_on, control_type)
    VALUES (p_inscripcion_id, DATE_ADD(p_fecha, INTERVAL p_intervalo_dias DAY), 'ENFERMERIA');
  COMMIT;
END$$
DELIMITER ;

-- Prueba que funciona: el paciente 23 (I10, sin inscribir)
CALL sp_inscribir_paciente_cronico(23, 'HIPERTENSION', 1, '2026-11-30', 30, @ins);
SELECT * FROM program_enrollments WHERE id = @ins;       -- esperado: inscripción ACTIVA, fecha 2026-11-30
SELECT * FROM program_controls WHERE enrollment_id = @ins; -- esperado: 1 control PROGRAMADO el 2026-12-30

-- ---------- 4.3 Trigger ----------
-- Escribe en program_alerts (otra tabla), así no hay error 1442.
DROP TRIGGER IF EXISTS trg_control_measurements_after_insert;
DELIMITER $$
CREATE TRIGGER trg_control_measurements_after_insert
AFTER INSERT ON control_measurements
FOR EACH ROW
BEGIN
  DECLARE v_estado VARCHAR(12);
  DECLARE v_inscripcion BIGINT;
  DECLARE v_realizado DATETIME;
  DECLARE v_programa VARCHAR(20);
  DECLARE v_min DECIMAL(8,2);
  DECLARE v_max DECIMAL(8,2);

  SELECT pc.status, pc.enrollment_id, pc.performed_at, pe.program
  INTO v_estado, v_inscripcion, v_realizado, v_programa
  FROM program_controls pc
  JOIN program_enrollments pe ON pe.id = pc.enrollment_id
  WHERE pc.id = NEW.control_id;

  IF v_estado <> 'REALIZADO' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se pueden registrar mediciones en un control que no está realizado';
  END IF;

  SELECT min_value, max_value INTO v_min, v_max
  FROM program_goals
  WHERE program = v_programa AND indicator = NEW.indicator;
  -- si el indicador no tiene meta en ese programa, v_min y v_max quedan NULL

  IF (v_min IS NOT NULL AND NEW.measured_value < v_min)
     OR (v_max IS NOT NULL AND NEW.measured_value > v_max) THEN
    INSERT INTO program_alerts (enrollment_id, measurement_id, alert_type, status, created_at, detail)
    VALUES (v_inscripcion, NEW.id, 'FUERA_DE_META', 'ABIERTA', v_realizado,
            CONCAT(NEW.indicator, ' ', NEW.measured_value, ' fuera de meta (',
                   IFNULL(v_min, 'sin mínimo'), ' a ', IFNULL(v_max, 'sin máximo'), ')'));
  END IF;
END$$
DELIMITER ;

-- Pruebas del trigger: control nuevo del paciente 14 (hipertensión)
INSERT INTO program_controls (enrollment_id, scheduled_on, control_type)
VALUES (7, '2026-11-28', 'ENFERMERIA');
SET @ctrl = LAST_INSERT_ID();
UPDATE program_controls SET status = 'REALIZADO', performed_at = '2026-11-28 08:00:00' WHERE id = @ctrl;

INSERT INTO control_measurements (control_id, indicator, measured_value) VALUES (@ctrl, 'LDL', 140);                -- fuera de meta (máx 129): genera alerta
INSERT INTO control_measurements (control_id, indicator, measured_value) VALUES (@ctrl, 'PRESION_DIASTOLICA', 80);  -- en meta: no genera
INSERT INTO control_measurements (control_id, indicator, measured_value) VALUES (@ctrl, 'GLUCOSA_AYUNAS', 100);     -- sin meta en hipertensión: no genera

SELECT a.id, a.alert_type, a.status, a.created_at, a.detail
FROM program_alerts a JOIN control_measurements m ON m.id = a.measurement_id
WHERE m.control_id = @ctrl;                              -- esperado: 1 sola alerta (la del LDL)

-- ---------- 4.4 Evento ----------
DROP EVENT IF EXISTS evt_alertar_sin_control_diario;
DELIMITER $$
CREATE EVENT evt_alertar_sin_control_diario
ON SCHEDULE EVERY 1 DAY STARTS CURRENT_TIMESTAMP + INTERVAL 2 SECOND
ON COMPLETION PRESERVE
DO
BEGIN
  -- 1. controles programados vencidos pasan a incumplidos (corte 2026-11-30)
  UPDATE program_controls
  SET status = 'INCUMPLIDO'
  WHERE status = 'PROGRAMADO' AND scheduled_on < '2026-11-30';

  -- 2. alerta SIN_CONTROL para inscripciones activas atrasadas, sin repetir
  INSERT INTO program_alerts (enrollment_id, measurement_id, alert_type, status, created_at, detail)
  SELECT pe.id, NULL, 'SIN_CONTROL', 'ABIERTA', '2026-11-30 06:00:00',
         CONCAT('Lleva ', fn_dias_sin_control(pe.id, '2026-11-30'),
                ' días sin control, intervalo ', pe.interval_days)
  FROM program_enrollments pe
  WHERE pe.status = 'ACTIVA'
    AND fn_dias_sin_control(pe.id, '2026-11-30') > pe.interval_days
    AND NOT EXISTS (SELECT 1 FROM program_alerts a
                    WHERE a.enrollment_id = pe.id AND a.alert_type = 'SIN_CONTROL' AND a.status = 'ABIERTA');
END$$
DELIMITER ;

-- Pruebas del evento. Primero se gestiona la alerta SIN_CONTROL de la inscripción 9,
-- para que el evento tenga una alerta nueva que crear.
UPDATE program_alerts SET status = 'GESTIONADA', managed_at = '2026-11-30 07:00:00', management_note = 'Se llamó al paciente'
WHERE enrollment_id = 9 AND alert_type = 'SIN_CONTROL';
SELECT COUNT(*) AS alertas_sin_control_antes FROM program_alerts WHERE alert_type = 'SIN_CONTROL';
SELECT id, status FROM program_controls WHERE id = 12;   -- esperado: PROGRAMADO

SELECT SLEEP(4);
SELECT COUNT(*) AS alertas_sin_control_despues FROM program_alerts WHERE alert_type = 'SIN_CONTROL'; -- esperado: una más
SELECT id, status FROM program_controls WHERE id = 12;   -- esperado: INCUMPLIDO

-- Se dispara otra vez: no debe duplicar
ALTER EVENT evt_alertar_sin_control_diario ON SCHEDULE EVERY 1 DAY STARTS CURRENT_TIMESTAMP + INTERVAL 2 SECOND;
SELECT SLEEP(4);
SELECT COUNT(*) AS alertas_sin_control_sin_duplicar FROM program_alerts WHERE alert_type = 'SIN_CONTROL'; -- esperado: igual al anterior

ALTER EVENT evt_alertar_sin_control_diario DISABLE;

-- ---------- Errores provocados de la parte 4 (uno por uno) ----------
-- ⚠️ ESPERADO: ERROR 1644 (programa inexistente)
CALL sp_inscribir_paciente_cronico(26, 'ASMA', 1, '2026-11-30', 30, @x);
-- ⚠️ ESPERADO: ERROR 1644 (intervalo inválido)
CALL sp_inscribir_paciente_cronico(26, 'HIPERTENSION', 1, '2026-11-30', 45, @x);
-- ⚠️ ESPERADO: ERROR 1644 (paciente inexistente)
CALL sp_inscribir_paciente_cronico(9999, 'HIPERTENSION', 1, '2026-11-30', 30, @x);
-- ⚠️ ESPERADO: ERROR 1644 (médico inactivo: el 12)
CALL sp_inscribir_paciente_cronico(26, 'HIPERTENSION', 12, '2026-11-30', 30, @x);
-- ⚠️ ESPERADO: ERROR 1644 (diagnóstico posterior a la fecha de inscripción)
CALL sp_inscribir_paciente_cronico(26, 'HIPERTENSION', 1, '2026-08-01', 30, @x);
-- ⚠️ ESPERADO: ERROR 1644 (ya inscrito: el paciente 1 en hipertensión)
CALL sp_inscribir_paciente_cronico(1, 'HIPERTENSION', 1, '2026-11-30', 30, @x);
-- ⚠️ ESPERADO: ERROR 1644 (medición en un control PROGRAMADO: el control 4)
INSERT INTO control_measurements (control_id, indicator, measured_value) VALUES (4, 'IMC', 22);
/* ===========================================================
   5. DCL
   =========================================================== */
USE medicita_ips;

DROP USER IF EXISTS 'enfermera_medicita'@'localhost';
DROP ROLE IF EXISTS rol_enfermeria_cronicos;

CREATE ROLE rol_enfermeria_cronicos;

-- Consultar las 5 tablas del programa
GRANT SELECT ON medicita_ips.program_goals TO rol_enfermeria_cronicos;
GRANT SELECT ON medicita_ips.program_enrollments TO rol_enfermeria_cronicos;
GRANT SELECT ON medicita_ips.program_controls TO rol_enfermeria_cronicos;
GRANT SELECT ON medicita_ips.control_measurements TO rol_enfermeria_cronicos;
GRANT SELECT ON medicita_ips.program_alerts TO rol_enfermeria_cronicos;

-- Programar controles y actualizar solo estado, fecha de realización y nota
GRANT INSERT ON medicita_ips.program_controls TO rol_enfermeria_cronicos;
GRANT UPDATE (status, performed_at, notes) ON medicita_ips.program_controls TO rol_enfermeria_cronicos;

-- Registrar mediciones
GRANT INSERT ON medicita_ips.control_measurements TO rol_enfermeria_cronicos;

-- Gestionar alertas: solo estado, fecha de gestión y nota
GRANT UPDATE (status, managed_at, management_note) ON medicita_ips.program_alerts TO rol_enfermeria_cronicos;

-- Inscribir solo con el procedimiento; usar la función
GRANT EXECUTE ON PROCEDURE medicita_ips.sp_inscribir_paciente_cronico TO rol_enfermeria_cronicos;
GRANT EXECUTE ON FUNCTION medicita_ips.fn_dias_sin_control TO rol_enfermeria_cronicos;

-- Nombres de pacientes y médicos, y teléfonos (sin documento, dirección ni correo)
GRANT SELECT (id, first_name, last_name) ON medicita_ips.patients TO rol_enfermeria_cronicos;
GRANT SELECT (id, first_name, last_name) ON medicita_ips.doctors TO rol_enfermeria_cronicos;
GRANT SELECT (patient_id, phone_number, phone_type, is_main) ON medicita_ips.patient_phones TO rol_enfermeria_cronicos;

CREATE USER 'enfermera_medicita'@'localhost' IDENTIFIED BY 'Practica2026!';
GRANT rol_enfermeria_cronicos TO 'enfermera_medicita'@'localhost';
SET DEFAULT ROLE rol_enfermeria_cronicos TO 'enfermera_medicita'@'localhost';

SHOW GRANTS FOR 'enfermera_medicita'@'localhost' USING rol_enfermeria_cronicos;
-- Evidencia: pruebas iniciando sesión como enfermera_medicita (mysql -u enfermera_medicita)
-- Permitido: SELECT first_name, last_name FROM patients LIMIT 3;   -> devuelve 3 nombres
-- Permitido: CALL sp_inscribir_paciente_cronico(26,'HIPERTENSION',1,'2026-11-30',30,@i);  -> inscribe (id 13)
-- ⚠️ ESPERADO: ERROR 1143 (42000): SELECT command denied to user 'enfermera_medicita'@'localhost' for column 'email' in table 'patients'
--    (SELECT email FROM patients LIMIT 1;)
-- ⚠️ ESPERADO: ERROR 1142 (42000): DELETE command denied to user 'enfermera_medicita'@'localhost' for table 'program_alerts'
--    (DELETE FROM program_alerts WHERE id = 1;)
-- ⚠️ ESPERADO: ERROR 1142 (42000): UPDATE command denied to user 'enfermera_medicita'@'localhost' for table 'program_goals'
--    (UPDATE program_goals SET max_value = 150 WHERE id = 1;)
-- ⚠️ ESPERADO: ERROR 1142 (42000): INSERT command denied to user 'enfermera_medicita'@'localhost' for table 'program_enrollments'
--    (INSERT directo de una inscripción: solo se puede con el procedimiento)

-- Limpieza
DROP USER IF EXISTS 'enfermera_medicita'@'localhost';
DROP ROLE IF EXISTS rol_enfermeria_cronicos;