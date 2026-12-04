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
UPDATE program_enrollments SET enrolled_on = '2026-09-28' WHERE id = 3;
UPDATE program_enrollments SET enrolled_on = '2026-10-19' WHERE id = 5;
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