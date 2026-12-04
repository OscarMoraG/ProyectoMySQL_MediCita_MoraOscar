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