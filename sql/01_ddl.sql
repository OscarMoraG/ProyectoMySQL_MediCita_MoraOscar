-- =====================================================================
-- MediCita IPS · 01_ddl.sql
-- Fase 2: definición de la base de datos (43 tablas)
-- Autor: Oscar Mora
--
-- Convenciones:
--   * tablas y columnas en inglés, snake_case
--   * id BIGINT AUTO_INCREMENT PRIMARY KEY en todas las tablas
--   * restricciones de una columna en línea; UNIQUE compuestos y FK al
--     final de la tabla, sin nombre (MySQL 8.0 ignora un REFERENCES
--     escrito en la misma línea de la columna, por eso la FK va abajo)
--   * ENUM en español y en MAYÚSCULAS para estados
--   * dinero en DECIMAL(12,2)
-- =====================================================================

DROP DATABASE IF EXISTS medicita_ips;
CREATE DATABASE medicita_ips;
USE medicita_ips;

-- ---------------------------------------------------------------------
-- BLOQUE 1 · Ubicación: ciudades, sedes y consultorios
-- ---------------------------------------------------------------------

-- Ciudad aparte (3FN): si la ciudad viviera dentro de pacientes y sedes,
-- el departamento dependería de la ciudad y no del paciente.
CREATE TABLE cities (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(80)  NOT NULL,
    department  VARCHAR(80)  NOT NULL,
    UNIQUE (name, department)
);

-- Las 4 sedes que fijó el negocio.
CREATE TABLE sites (
    id       BIGINT AUTO_INCREMENT PRIMARY KEY,
    name     VARCHAR(80)  NOT NULL UNIQUE,
    address  VARCHAR(150) NOT NULL,
    city_id  BIGINT       NOT NULL,
    FOREIGN KEY (city_id) REFERENCES cities(id)
);

-- Consultorio: el número se repite entre sedes, no dentro de la misma sede.
CREATE TABLE offices (
    id       BIGINT AUTO_INCREMENT PRIMARY KEY,
    site_id  BIGINT      NOT NULL,
    code     VARCHAR(10) NOT NULL,
    floor    TINYINT     NOT NULL DEFAULT 1 CHECK (floor BETWEEN 1 AND 10),
    UNIQUE (site_id, code),
    FOREIGN KEY (site_id) REFERENCES sites(id)
);

-- ---------------------------------------------------------------------
-- BLOQUE 2 · Médicos (RP-03 corregida y RP-04 → 4FN)
-- ---------------------------------------------------------------------

CREATE TABLE specialties (
    id    BIGINT AUTO_INCREMENT PRIMARY KEY,
    name  VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE doctors (
    id               BIGINT AUTO_INCREMENT PRIMARY KEY,
    first_name       VARCHAR(60)  NOT NULL,
    last_name        VARCHAR(60)  NOT NULL,
    medical_license  VARCHAR(20)  NOT NULL UNIQUE,   -- registro médico
    email            VARCHAR(120) NOT NULL UNIQUE,   -- correo institucional
    is_active        BOOLEAN      NOT NULL DEFAULT TRUE
);

-- Médico ↔ especialidad (N:M). Un médico puede tener varias especialidades.
CREATE TABLE doctor_specialties (
    id            BIGINT AUTO_INCREMENT PRIMARY KEY,
    doctor_id     BIGINT NOT NULL,
    specialty_id  BIGINT NOT NULL,
    UNIQUE (doctor_id, specialty_id),
    FOREIGN KEY (doctor_id)    REFERENCES doctors(id),
    FOREIGN KEY (specialty_id) REFERENCES specialties(id)
);

-- Médico ↔ sede (N:M). Hecho independiente de la especialidad (4FN).
CREATE TABLE doctor_sites (
    id         BIGINT AUTO_INCREMENT PRIMARY KEY,
    doctor_id  BIGINT NOT NULL,
    site_id    BIGINT NOT NULL,
    UNIQUE (doctor_id, site_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(id),
    FOREIGN KEY (site_id)   REFERENCES sites(id)
);

-- Horario semanal: día (1 = lunes … 7 = domingo), franja y consultorio.
CREATE TABLE doctor_schedules (
    id           BIGINT AUTO_INCREMENT PRIMARY KEY,
    doctor_id    BIGINT  NOT NULL,
    office_id    BIGINT  NOT NULL,
    day_of_week  TINYINT NOT NULL CHECK (day_of_week BETWEEN 1 AND 7),
    start_time   TIME    NOT NULL,
    end_time     TIME    NOT NULL,
    CHECK (end_time > start_time),
    UNIQUE (doctor_id, day_of_week, start_time),
    FOREIGN KEY (doctor_id) REFERENCES doctors(id),
    FOREIGN KEY (office_id) REFERENCES offices(id)
);

-- Novedades: vacaciones, incapacidades y capacitaciones.
CREATE TABLE doctor_absences (
    id            BIGINT AUTO_INCREMENT PRIMARY KEY,
    doctor_id     BIGINT NOT NULL,
    absence_type  ENUM('VACACIONES','INCAPACIDAD','CAPACITACION') NOT NULL,
    start_date    DATE   NOT NULL,
    end_date      DATE   NOT NULL,
    notes         VARCHAR(200),
    CHECK (end_date >= start_date),
    FOREIGN KEY (doctor_id) REFERENCES doctors(id)
);

-- ---------------------------------------------------------------------
-- BLOQUE 3 · Pacientes (RP-01 y RP-02 corregida)
-- ---------------------------------------------------------------------

CREATE TABLE document_types (
    id    BIGINT AUTO_INCREMENT PRIMARY KEY,
    code  VARCHAR(5)  NOT NULL UNIQUE,
    name  VARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE patients (
    id                BIGINT AUTO_INCREMENT PRIMARY KEY,
    document_type_id  BIGINT       NOT NULL,
    document_number   VARCHAR(20)  NOT NULL,
    first_name        VARCHAR(60)  NOT NULL,
    last_name         VARCHAR(60)  NOT NULL,
    birth_date        DATE         NOT NULL,
    sex               ENUM('FEMENINO','MASCULINO','INDETERMINADO') NOT NULL,
    address           VARCHAR(150),
    city_id           BIGINT       NOT NULL,
    email             VARCHAR(120),                 -- opcional: no todos tienen
    created_at        DATETIME     NOT NULL,
    UNIQUE (document_type_id, document_number),     -- RP-01: único por tipo
    FOREIGN KEY (document_type_id) REFERENCES document_types(id),
    FOREIGN KEY (city_id)          REFERENCES cities(id)
);

-- Varios teléfonos por paciente (1FN). Un solo principal:
-- main_flag vale 1 cuando is_main es verdadero y NULL cuando es falso.
-- UNIQUE(patient_id, main_flag) permite muchos NULL pero un solo 1.
CREATE TABLE patient_phones (
    id            BIGINT AUTO_INCREMENT PRIMARY KEY,
    patient_id    BIGINT      NOT NULL,
    phone_number  VARCHAR(20) NOT NULL,
    phone_type    ENUM('CELULAR','FIJO','TRABAJO') NOT NULL,
    is_main       BOOLEAN     NOT NULL DEFAULT FALSE,
    main_flag     TINYINT GENERATED ALWAYS AS (IF(is_main, 1, NULL)) STORED,
    UNIQUE (patient_id, phone_number),
    UNIQUE (patient_id, main_flag),
    FOREIGN KEY (patient_id) REFERENCES patients(id)
);

CREATE TABLE emergency_contacts (
    id            BIGINT AUTO_INCREMENT PRIMARY KEY,
    patient_id    BIGINT      NOT NULL,
    full_name     VARCHAR(120) NOT NULL,
    relationship  VARCHAR(40)  NOT NULL,
    phone_number  VARCHAR(20)  NOT NULL,
    FOREIGN KEY (patient_id) REFERENCES patients(id)
);

-- ---------------------------------------------------------------------
-- BLOQUE 4 · Aseguramiento (RP-10 corregida)
-- ---------------------------------------------------------------------

CREATE TABLE insurers (
    id            BIGINT AUTO_INCREMENT PRIMARY KEY,
    nit           VARCHAR(15)  NOT NULL UNIQUE,
    name          VARCHAR(100) NOT NULL UNIQUE,
    insurer_type  ENUM('EPS','PREPAGADA') NOT NULL
);

-- Los 4 planes del negocio con su porcentaje de copago.
CREATE TABLE plans (
    id                  BIGINT AUTO_INCREMENT PRIMARY KEY,
    name                ENUM('CONTRIBUTIVO','SUBSIDIADO','PREPAGADA','PARTICULAR') NOT NULL UNIQUE,
    copay_percentage    DECIMAL(5,2) NOT NULL CHECK (copay_percentage BETWEEN 0 AND 100)
);

-- Historial de afiliaciones. Solo una activa por paciente: misma técnica
-- del teléfono principal (active_flag = 1 o NULL + UNIQUE).
CREATE TABLE affiliations (
    id           BIGINT AUTO_INCREMENT PRIMARY KEY,
    patient_id   BIGINT  NOT NULL,
    insurer_id   BIGINT  NOT NULL,
    plan_id      BIGINT  NOT NULL,
    start_date   DATE    NOT NULL,
    end_date     DATE,                               -- NULL = sin fecha de fin
    is_active    BOOLEAN NOT NULL DEFAULT TRUE,
    active_flag  TINYINT GENERATED ALWAYS AS (IF(is_active, 1, NULL)) STORED,
    CHECK (end_date IS NULL OR end_date > start_date),
    UNIQUE (patient_id, active_flag),
    FOREIGN KEY (patient_id) REFERENCES patients(id),
    FOREIGN KEY (insurer_id) REFERENCES insurers(id),
    FOREIGN KEY (plan_id)    REFERENCES plans(id)
);

-- ---------------------------------------------------------------------
-- BLOQUE 5 · Agenda (RP-05 a RP-09)
-- ---------------------------------------------------------------------

-- El tipo de cita define la duración (RP-05).
CREATE TABLE appointment_types (
    id            BIGINT AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(60) NOT NULL UNIQUE,
    duration_min  SMALLINT    NOT NULL CHECK (duration_min IN (20, 30, 40))
);

CREATE TABLE cancellation_reasons (
    id    BIGINT AUTO_INCREMENT PRIMARY KEY,
    name  VARCHAR(60) NOT NULL UNIQUE
);

-- La hora de fin NO se guarda: depende del tipo de cita (3FN).
-- Se calcula como start_at + duration_min del tipo.
-- La sede tampoco se guarda: sale del consultorio.
CREATE TABLE appointments (
    id                      BIGINT AUTO_INCREMENT PRIMARY KEY,
    patient_id              BIGINT   NOT NULL,
    doctor_id               BIGINT   NOT NULL,
    specialty_id            BIGINT   NOT NULL,
    office_id               BIGINT   NOT NULL,
    appointment_type_id     BIGINT   NOT NULL,
    start_at                DATETIME NOT NULL,
    status                  ENUM('PROGRAMADA','CONFIRMADA','ATENDIDA','CANCELADA','NO_ASISTIO')
                            NOT NULL DEFAULT 'PROGRAMADA',
    cancellation_reason_id  BIGINT,
    created_at              DATETIME NOT NULL,
    created_by              VARCHAR(60) NOT NULL,
    status_changed_at       DATETIME,       -- cuándo fue el último cambio de estado (lo lee T-3)
    updated_by              VARCHAR(60),    -- quién hizo el último cambio (lo lee T-3)
    -- RP-08 corregida: si está CANCELADA tiene que tener motivo.
    CHECK (status <> 'CANCELADA' OR cancellation_reason_id IS NOT NULL),
    FOREIGN KEY (patient_id)             REFERENCES patients(id),
    FOREIGN KEY (doctor_id)              REFERENCES doctors(id),
    FOREIGN KEY (specialty_id)           REFERENCES specialties(id),
    FOREIGN KEY (office_id)              REFERENCES offices(id),
    FOREIGN KEY (appointment_type_id)    REFERENCES appointment_types(id),
    FOREIGN KEY (cancellation_reason_id) REFERENCES cancellation_reasons(id)
);

-- Historial de estados (RP-09): de cuál a cuál, cuándo y quién.
CREATE TABLE appointment_status_history (
    id              BIGINT AUTO_INCREMENT PRIMARY KEY,
    appointment_id  BIGINT   NOT NULL,
    old_status      ENUM('PROGRAMADA','CONFIRMADA','ATENDIDA','CANCELADA','NO_ASISTIO'),  -- NULL al crear
    new_status      ENUM('PROGRAMADA','CONFIRMADA','ATENDIDA','CANCELADA','NO_ASISTIO') NOT NULL,
    changed_at      DATETIME    NOT NULL,
    changed_by      VARCHAR(60) NOT NULL,
    FOREIGN KEY (appointment_id) REFERENCES appointments(id)
);

-- Recordatorio del día anterior. Un recordatorio por cita y canal.
CREATE TABLE reminders (
    id              BIGINT AUTO_INCREMENT PRIMARY KEY,
    appointment_id  BIGINT NOT NULL,
    channel         ENUM('SMS','CORREO','WHATSAPP') NOT NULL,
    scheduled_for   DATE   NOT NULL,
    status          ENUM('PENDIENTE','ENVIADO','FALLIDO') NOT NULL DEFAULT 'PENDIENTE',
    sent_at         DATETIME,
    UNIQUE (appointment_id, channel),
    FOREIGN KEY (appointment_id) REFERENCES appointments(id)
);

-- ---------------------------------------------------------------------
-- BLOQUE 6 · Atención clínica (RP-11)
-- ---------------------------------------------------------------------

-- Una atención por cita (UNIQUE). El médico, el paciente y la sede se
-- obtienen de la cita: no se repiten aquí (3FN).
CREATE TABLE attendances (
    id                   BIGINT AUTO_INCREMENT PRIMARY KEY,
    appointment_id       BIGINT       NOT NULL UNIQUE,
    attended_at          DATETIME     NOT NULL,
    consultation_reason  VARCHAR(255) NOT NULL,
    notes                TEXT,
    FOREIGN KEY (appointment_id) REFERENCES appointments(id)
);

-- Una encuesta por cita: se cuelga de la atención (UNIQUE), y como solo
-- las citas ATENDIDAS tienen atención, nunca se encuesta una cita que no
-- se atendió. Calificación de 1 a 5 con CHECK.
CREATE TABLE satisfaction_surveys (
    id             BIGINT AUTO_INCREMENT PRIMARY KEY,
    attendance_id  BIGINT   NOT NULL UNIQUE,
    score          TINYINT  NOT NULL CHECK (score BETWEEN 1 AND 5),
    comment        VARCHAR(300),
    answered_at    DATETIME NOT NULL,
    FOREIGN KEY (attendance_id) REFERENCES attendances(id)
);

-- Signos vitales con los rangos posibles (CHECK = primera barrera;
-- el trigger T-1 da el mensaje en español).
CREATE TABLE vital_signs (
    id                BIGINT AUTO_INCREMENT PRIMARY KEY,
    attendance_id     BIGINT       NOT NULL,
    measured_at       DATETIME     NOT NULL,
    systolic_bp       SMALLINT     NOT NULL CHECK (systolic_bp BETWEEN 60 AND 260),
    diastolic_bp      SMALLINT     NOT NULL CHECK (diastolic_bp BETWEEN 30 AND 160),
    heart_rate        SMALLINT     NOT NULL CHECK (heart_rate BETWEEN 20 AND 250),
    temperature_c     DECIMAL(4,1) NOT NULL CHECK (temperature_c BETWEEN 30 AND 45),
    weight_kg         DECIMAL(5,2) NOT NULL CHECK (weight_kg BETWEEN 0.5 AND 400),
    height_cm         DECIMAL(5,1) NOT NULL CHECK (height_cm BETWEEN 30 AND 250),
    CHECK (diastolic_bp < systolic_bp),
    FOREIGN KEY (attendance_id) REFERENCES attendances(id)
);

-- Catálogo CIE-10.
CREATE TABLE diagnoses (
    id    BIGINT AUTO_INCREMENT PRIMARY KEY,
    code  VARCHAR(6)   NOT NULL UNIQUE,
    name  VARCHAR(150) NOT NULL
);

-- Diagnósticos de una atención. Sin repetir el mismo diagnóstico y con
-- un solo principal (main_flag = 1 o NULL + UNIQUE).
CREATE TABLE attendance_diagnoses (
    id             BIGINT AUTO_INCREMENT PRIMARY KEY,
    attendance_id  BIGINT  NOT NULL,
    diagnosis_id   BIGINT  NOT NULL,
    is_main        BOOLEAN NOT NULL DEFAULT FALSE,
    main_flag      TINYINT GENERATED ALWAYS AS (IF(is_main, 1, NULL)) STORED,
    UNIQUE (attendance_id, diagnosis_id),
    UNIQUE (attendance_id, main_flag),
    FOREIGN KEY (attendance_id) REFERENCES attendances(id),
    FOREIGN KEY (diagnosis_id)  REFERENCES diagnoses(id)
);

-- Catálogo CUPS: los procedimientos que hace el médico son los mismos
-- servicios que se facturan.
CREATE TABLE services (
    id         BIGINT AUTO_INCREMENT PRIMARY KEY,
    cups_code  VARCHAR(10)  NOT NULL UNIQUE,
    name       VARCHAR(150) NOT NULL
);

-- Procedimientos/servicios prestados en la atención (lo que se factura).
CREATE TABLE attendance_procedures (
    id             BIGINT AUTO_INCREMENT PRIMARY KEY,
    attendance_id  BIGINT   NOT NULL,
    service_id     BIGINT   NOT NULL,
    quantity       SMALLINT NOT NULL DEFAULT 1 CHECK (quantity > 0),
    UNIQUE (attendance_id, service_id),
    FOREIGN KEY (attendance_id) REFERENCES attendances(id),
    FOREIGN KEY (service_id)    REFERENCES services(id)
);

-- ---------------------------------------------------------------------
-- BLOQUE 7 · Fórmulas y alergias (RP-12)
-- ---------------------------------------------------------------------

CREATE TABLE active_ingredients (
    id    BIGINT AUTO_INCREMENT PRIMARY KEY,
    name  VARCHAR(80) NOT NULL UNIQUE
);

-- La marca (nombre comercial) apunta a su principio activo.
CREATE TABLE medications (
    id                    BIGINT AUTO_INCREMENT PRIMARY KEY,
    commercial_name       VARCHAR(100) NOT NULL,
    presentation          VARCHAR(80)  NOT NULL,
    active_ingredient_id  BIGINT       NOT NULL,
    UNIQUE (commercial_name, presentation),
    FOREIGN KEY (active_ingredient_id) REFERENCES active_ingredients(id)
);

-- Alergias contra el principio activo, no contra la marca.
CREATE TABLE patient_allergies (
    id                    BIGINT AUTO_INCREMENT PRIMARY KEY,
    patient_id            BIGINT NOT NULL,
    active_ingredient_id  BIGINT NOT NULL,
    severity              ENUM('LEVE','MODERADA','SEVERA') NOT NULL,
    recorded_at           DATE   NOT NULL,
    UNIQUE (patient_id, active_ingredient_id),
    FOREIGN KEY (patient_id)           REFERENCES patients(id),
    FOREIGN KEY (active_ingredient_id) REFERENCES active_ingredients(id)
);

CREATE TABLE prescriptions (
    id             BIGINT AUTO_INCREMENT PRIMARY KEY,
    attendance_id  BIGINT   NOT NULL,
    issued_at      DATETIME NOT NULL,
    notes          VARCHAR(255),
    FOREIGN KEY (attendance_id) REFERENCES attendances(id)
);

CREATE TABLE prescription_items (
    id               BIGINT AUTO_INCREMENT PRIMARY KEY,
    prescription_id  BIGINT      NOT NULL,
    medication_id    BIGINT      NOT NULL,
    dose             VARCHAR(40) NOT NULL,      -- ej. 500 mg
    frequency        VARCHAR(40) NOT NULL,      -- ej. cada 8 horas
    duration_days    SMALLINT    NOT NULL CHECK (duration_days BETWEEN 1 AND 365),
    UNIQUE (prescription_id, medication_id),
    FOREIGN KEY (prescription_id) REFERENCES prescriptions(id),
    FOREIGN KEY (medication_id)   REFERENCES medications(id)
);

-- ---------------------------------------------------------------------
-- BLOQUE 8 · Laboratorio
-- ---------------------------------------------------------------------

CREATE TABLE lab_tests (
    id         BIGINT AUTO_INCREMENT PRIMARY KEY,
    code       VARCHAR(10)   NOT NULL UNIQUE,
    name       VARCHAR(100)  NOT NULL,
    unit       VARCHAR(20)   NOT NULL,
    ref_min    DECIMAL(10,2) NOT NULL,
    ref_max    DECIMAL(10,2) NOT NULL,
    CHECK (ref_max > ref_min)
);

CREATE TABLE lab_orders (
    id             BIGINT AUTO_INCREMENT PRIMARY KEY,
    attendance_id  BIGINT   NOT NULL,
    ordered_at     DATETIME NOT NULL,
    FOREIGN KEY (attendance_id) REFERENCES attendances(id)
);

CREATE TABLE lab_order_items (
    id            BIGINT AUTO_INCREMENT PRIMARY KEY,
    lab_order_id  BIGINT NOT NULL,
    lab_test_id   BIGINT NOT NULL,
    UNIQUE (lab_order_id, lab_test_id),
    FOREIGN KEY (lab_order_id) REFERENCES lab_orders(id),
    FOREIGN KEY (lab_test_id)  REFERENCES lab_tests(id)
);

-- Un resultado por examen ordenado. "Fuera de rango" se calcula
-- comparando con ref_min/ref_max del examen (no se guarda: sería derivado).
CREATE TABLE lab_results (
    id                 BIGINT AUTO_INCREMENT PRIMARY KEY,
    lab_order_item_id  BIGINT        NOT NULL UNIQUE,
    result_value       DECIMAL(10,2) NOT NULL,
    resulted_at        DATETIME      NOT NULL,
    FOREIGN KEY (lab_order_item_id) REFERENCES lab_order_items(id)
);

-- ---------------------------------------------------------------------
-- BLOQUE 9 · Tarifas, facturación y cartera (RP-13 a RP-15)
-- ---------------------------------------------------------------------

-- Precio por servicio, por plan y por vigencia.
CREATE TABLE tariffs (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    service_id  BIGINT        NOT NULL,
    plan_id     BIGINT        NOT NULL,
    price       DECIMAL(12,2) NOT NULL CHECK (price > 0),
    valid_from  DATE          NOT NULL,
    valid_to    DATE          NOT NULL,
    CHECK (valid_to > valid_from),
    UNIQUE (service_id, plan_id, valid_from),
    FOREIGN KEY (service_id) REFERENCES services(id),
    FOREIGN KEY (plan_id)    REFERENCES plans(id)
);

CREATE TABLE payment_methods (
    id    BIGINT AUTO_INCREMENT PRIMARY KEY,
    name  VARCHAR(40) NOT NULL UNIQUE
);

-- Una factura por atención (UNIQUE). Las facturas no se borran: se anulan
-- (voided_at + void_reason). insurer_id, plan_id y copay_percentage son
-- una COPIA del momento de facturar: si el paciente cambia de EPS mañana,
-- la factura vieja no cambia (igual que el precio de los renglones).
CREATE TABLE invoices (
    id                BIGINT AUTO_INCREMENT PRIMARY KEY,
    invoice_number    VARCHAR(20)   NOT NULL UNIQUE,
    attendance_id     BIGINT        NOT NULL UNIQUE,
    insurer_id        BIGINT,                       -- NULL = particular
    plan_id           BIGINT        NOT NULL,
    copay_percentage  DECIMAL(5,2)  NOT NULL CHECK (copay_percentage BETWEEN 0 AND 100),
    issued_at         DATE          NOT NULL,
    total_amount      DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (total_amount >= 0),
    patient_amount    DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (patient_amount >= 0),
    insurer_amount    DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (insurer_amount >= 0),
    status            ENUM('PENDIENTE','PARCIAL','PAGADA','VENCIDA','ANULADA')
                      NOT NULL DEFAULT 'PENDIENTE',
    voided_at         DATETIME,
    void_reason       VARCHAR(255),
    CHECK (patient_amount + insurer_amount = total_amount),
    CHECK (status <> 'ANULADA' OR (voided_at IS NOT NULL AND void_reason IS NOT NULL)),
    FOREIGN KEY (attendance_id) REFERENCES attendances(id),
    FOREIGN KEY (insurer_id)    REFERENCES insurers(id),
    FOREIGN KEY (plan_id)       REFERENCES plans(id)
);

-- Un renglón por servicio. unit_price es el precio COPIADO del día.
CREATE TABLE invoice_items (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    invoice_id  BIGINT        NOT NULL,
    service_id  BIGINT        NOT NULL,
    quantity    SMALLINT      NOT NULL CHECK (quantity > 0),
    unit_price  DECIMAL(12,2) NOT NULL CHECK (unit_price > 0),
    line_total  DECIMAL(12,2) GENERATED ALWAYS AS (quantity * unit_price) STORED,
    UNIQUE (invoice_id, service_id),
    FOREIGN KEY (invoice_id) REFERENCES invoices(id),
    FOREIGN KEY (service_id) REFERENCES services(id)
);

-- Abonos: varios por factura, siempre mayores que 0.
CREATE TABLE payments (
    id                 BIGINT AUTO_INCREMENT PRIMARY KEY,
    invoice_id         BIGINT        NOT NULL,
    payment_method_id  BIGINT        NOT NULL,
    amount             DECIMAL(12,2) NOT NULL CHECK (amount > 0),
    paid_at            DATETIME      NOT NULL,
    reference          VARCHAR(40),
    FOREIGN KEY (invoice_id)        REFERENCES invoices(id),
    FOREIGN KEY (payment_method_id) REFERENCES payment_methods(id)
);

-- Resumen mensual de producción (lo llena el evento E-5).
CREATE TABLE monthly_production_summary (
    id                 BIGINT AUTO_INCREMENT PRIMARY KEY,
    period_year        SMALLINT      NOT NULL,
    period_month       TINYINT       NOT NULL CHECK (period_month BETWEEN 1 AND 12),
    doctor_id          BIGINT        NOT NULL,
    attendances_count  INT           NOT NULL CHECK (attendances_count >= 0),
    billed_amount      DECIMAL(12,2) NOT NULL CHECK (billed_amount >= 0),
    generated_at       DATETIME      NOT NULL,
    UNIQUE (period_year, period_month, doctor_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(id)
);

-- Verificación: deben salir 43 tablas.
SELECT COUNT(*) AS total_tablas
FROM information_schema.tables
WHERE table_schema = 'medicita_ips';
