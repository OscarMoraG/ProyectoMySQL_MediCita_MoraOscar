-- =====================================================================
-- MediCita IPS · 02_dml.sql
-- Fase 3: datos de prueba (septiembre a diciembre de 2026, corte 2026-11-30)
-- Autor: Oscar Mora
--
-- * INSERT con lista de columnas y sin escribir el id: los id se asignan
--   en el orden de inserción (1, 2, 3…), por eso las FK usan esos números.
-- * Fechas siempre explícitas (nunca NOW() ni CURDATE()).
-- * Al final: 3 UPDATE, 2 DELETE (cada uno con su SELECT previo) y 4 errores
--   provocados (UNIQUE, FK, CHECK y ENUM).
-- =====================================================================

USE medicita_ips;

-- ---------------------------------------------------------------------
-- Ciudades (10)
-- ---------------------------------------------------------------------
INSERT INTO cities (name, department) VALUES
    ('Bucaramanga', 'Santander'),  -- id 1
    ('Floridablanca', 'Santander'),  -- id 2
    ('Girón', 'Santander'),  -- id 3
    ('Piedecuesta', 'Santander'),  -- id 4
    ('Lebrija', 'Santander'),  -- id 5
    ('San Gil', 'Santander'),  -- id 6
    ('Barrancabermeja', 'Santander'),  -- id 7
    ('Socorro', 'Santander'),  -- id 8
    ('Cúcuta', 'Norte de Santander'),  -- id 9
    ('Bogotá', 'Cundinamarca');  -- id 10

-- ---------------------------------------------------------------------
-- Sedes: las 4 que fijó el negocio
-- ---------------------------------------------------------------------
INSERT INTO sites (name, address, city_id) VALUES
    ('Cabecera', 'Carrera 35 # 48-20, Cabecera del Llano', 1),  -- id 1
    ('Cañaveral', 'Calle 30 # 25-71, Cañaveral', 2),  -- id 2
    ('Girón Centro', 'Carrera 25 # 30-15, Centro', 3),  -- id 3
    ('Piedecuesta', 'Calle 9 # 6-40, Centro', 4);  -- id 4

-- ---------------------------------------------------------------------
-- Consultorios: 3 por sede. El 303 (id 9) y el 403 (id 12) nunca se usan (anti-join)
-- ---------------------------------------------------------------------
INSERT INTO offices (site_id, code, floor) VALUES
    (1, '101', 1),  -- id 1
    (1, '102', 1),  -- id 2
    (1, '103', 2),  -- id 3
    (2, '201', 1),  -- id 4
    (2, '202', 1),  -- id 5
    (2, '203', 2),  -- id 6
    (3, '301', 1),  -- id 7
    (3, '302', 1),  -- id 8
    (3, '303', 2),  -- id 9
    (4, '401', 1),  -- id 10
    (4, '402', 1),  -- id 11
    (4, '403', 2);  -- id 12

-- ---------------------------------------------------------------------
-- Especialidades
-- ---------------------------------------------------------------------
INSERT INTO specialties (name) VALUES
    ('MEDICINA GENERAL'),  -- id 1
    ('MEDICINA INTERNA'),  -- id 2
    ('PEDIATRIA'),  -- id 3
    ('GINECOLOGIA'),  -- id 4
    ('DERMATOLOGIA'),  -- id 5
    ('CARDIOLOGIA'),  -- id 6
    ('PSICOLOGIA'),  -- id 7
    ('ENDOCRINOLOGIA'),  -- id 8
    ('NUTRICION'),  -- id 9
    ('ORTOPEDIA');  -- id 10

-- ---------------------------------------------------------------------
-- Médicos. Salazar (1) y Pabón (2) tienen dos especialidades y dos sedes (caso 4FN). Serrano (12) está inactiva
-- ---------------------------------------------------------------------
INSERT INTO doctors (first_name, last_name, medical_license, email, is_active) VALUES
    ('Ana Lucía', 'Salazar Ríos', 'RM-68-10234', 'asalazar@medicita.com.co', TRUE),  -- id 1
    ('Jorge Iván', 'Pabón Castro', 'RM-68-11872', 'jpabon@medicita.com.co', TRUE),  -- id 2
    ('Carlos Andrés', 'Rincón Peña', 'RM-68-12550', 'crincon@medicita.com.co', TRUE),  -- id 3
    ('Diana Marcela', 'Quintero Silva', 'RM-68-13011', 'dquintero@medicita.com.co', TRUE),  -- id 4
    ('Felipe', 'Ardila Mantilla', 'RM-68-13490', 'fardila@medicita.com.co', TRUE),  -- id 5
    ('Paula Andrea', 'Méndez Rojas', 'RM-68-14027', 'pmendez@medicita.com.co', TRUE),  -- id 6
    ('Sergio', 'Villamizar Durán', 'RM-68-14388', 'svillamizar@medicita.com.co', TRUE),  -- id 7
    ('Laura Cristina', 'Gómez Prada', 'RM-68-15102', 'lgomez@medicita.com.co', TRUE),  -- id 8
    ('Andrés Felipe', 'Castillo Niño', 'RM-68-15769', 'acastillo@medicita.com.co', TRUE),  -- id 9
    ('Natalia', 'Ortega Vargas', 'RM-68-16203', 'nortega@medicita.com.co', TRUE),  -- id 10
    ('Ricardo', 'Duarte León', 'RM-68-16841', 'rduarte@medicita.com.co', TRUE),  -- id 11
    ('Mónica', 'Serrano Ruiz', 'RM-68-09011', 'mserrano@medicita.com.co', FALSE);  -- id 12

-- ---------------------------------------------------------------------
-- Médico ↔ especialidad
-- ---------------------------------------------------------------------
INSERT INTO doctor_specialties (doctor_id, specialty_id) VALUES
    (1, 2),  -- Salazar · MEDICINA INTERNA
    (1, 6),  -- Salazar · CARDIOLOGIA
    (2, 3),  -- Pabón · PEDIATRIA
    (2, 5),  -- Pabón · DERMATOLOGIA
    (3, 1),  -- Rincón · MEDICINA GENERAL
    (4, 1),  -- Quintero · MEDICINA GENERAL
    (5, 1),  -- Ardila · MEDICINA GENERAL
    (6, 4),  -- Méndez · GINECOLOGIA
    (7, 7),  -- Villamizar · PSICOLOGIA
    (8, 1),  -- Gómez · MEDICINA GENERAL
    (9, 5),  -- Castillo · DERMATOLOGIA
    (10, 8),  -- Ortega · ENDOCRINOLOGIA
    (10, 9),  -- Ortega · NUTRICION
    (11, 6),  -- Duarte · CARDIOLOGIA
    (12, 10);  -- Serrano · ORTOPEDIA

-- ---------------------------------------------------------------------
-- Médico ↔ sede (independiente de la especialidad)
-- ---------------------------------------------------------------------
INSERT INTO doctor_sites (doctor_id, site_id) VALUES
    (1, 1),  -- Salazar · Cabecera
    (1, 2),  -- Salazar · Cañaveral
    (2, 1),  -- Pabón · Cabecera
    (2, 3),  -- Pabón · Girón Centro
    (3, 1),  -- Rincón · Cabecera
    (4, 2),  -- Quintero · Cañaveral
    (4, 4),  -- Quintero · Piedecuesta
    (5, 3),  -- Ardila · Girón Centro
    (5, 4),  -- Ardila · Piedecuesta
    (6, 2),  -- Méndez · Cañaveral
    (7, 1),  -- Villamizar · Cabecera
    (7, 4),  -- Villamizar · Piedecuesta
    (8, 1),  -- Gómez · Cabecera
    (9, 2),  -- Castillo · Cañaveral
    (10, 2),  -- Ortega · Cañaveral
    (11, 1),  -- Duarte · Cabecera
    (12, 3);  -- Serrano · Girón Centro

-- ---------------------------------------------------------------------
-- Horarios semanales (1 = lunes … 5 = viernes)
-- ---------------------------------------------------------------------
INSERT INTO doctor_schedules (doctor_id, office_id, day_of_week, start_time, end_time) VALUES
    (1, 2, 1, '07:00:00', '12:00:00'),  -- Salazar · consultorio 102
    (1, 5, 2, '07:00:00', '12:00:00'),  -- Salazar · consultorio 202
    (1, 2, 3, '07:00:00', '12:00:00'),  -- Salazar · consultorio 102
    (1, 5, 4, '07:00:00', '12:00:00'),  -- Salazar · consultorio 202
    (2, 2, 1, '13:00:00', '18:00:00'),  -- Pabón · consultorio 102
    (2, 8, 2, '07:00:00', '12:00:00'),  -- Pabón · consultorio 302
    (2, 2, 3, '13:00:00', '18:00:00'),  -- Pabón · consultorio 102
    (2, 8, 4, '07:00:00', '12:00:00'),  -- Pabón · consultorio 302
    (3, 1, 1, '07:00:00', '12:00:00'),  -- Rincón · consultorio 101
    (3, 1, 2, '07:00:00', '12:00:00'),  -- Rincón · consultorio 101
    (3, 1, 3, '07:00:00', '12:00:00'),  -- Rincón · consultorio 101
    (3, 1, 4, '07:00:00', '12:00:00'),  -- Rincón · consultorio 101
    (3, 1, 5, '07:00:00', '12:00:00'),  -- Rincón · consultorio 101
    (4, 4, 1, '07:00:00', '12:00:00'),  -- Quintero · consultorio 201
    (4, 10, 2, '07:00:00', '12:00:00'),  -- Quintero · consultorio 401
    (4, 4, 3, '07:00:00', '12:00:00'),  -- Quintero · consultorio 201
    (4, 10, 4, '07:00:00', '12:00:00'),  -- Quintero · consultorio 401
    (4, 4, 5, '07:00:00', '12:00:00'),  -- Quintero · consultorio 201
    (5, 7, 1, '07:00:00', '12:00:00'),  -- Ardila · consultorio 301
    (5, 10, 2, '13:00:00', '18:00:00'),  -- Ardila · consultorio 401
    (5, 7, 3, '07:00:00', '12:00:00'),  -- Ardila · consultorio 301
    (5, 10, 4, '13:00:00', '18:00:00'),  -- Ardila · consultorio 401
    (5, 7, 5, '07:00:00', '12:00:00'),  -- Ardila · consultorio 301
    (6, 5, 1, '13:00:00', '18:00:00'),  -- Méndez · consultorio 202
    (6, 5, 2, '13:00:00', '18:00:00'),  -- Méndez · consultorio 202
    (6, 5, 3, '13:00:00', '18:00:00'),  -- Méndez · consultorio 202
    (6, 5, 4, '13:00:00', '18:00:00'),  -- Méndez · consultorio 202
    (6, 5, 5, '13:00:00', '18:00:00'),  -- Méndez · consultorio 202
    (7, 11, 1, '07:00:00', '12:00:00'),  -- Villamizar · consultorio 402
    (7, 3, 2, '13:00:00', '18:00:00'),  -- Villamizar · consultorio 103
    (7, 11, 3, '07:00:00', '12:00:00'),  -- Villamizar · consultorio 402
    (7, 3, 4, '13:00:00', '18:00:00'),  -- Villamizar · consultorio 103
    (7, 11, 5, '07:00:00', '12:00:00'),  -- Villamizar · consultorio 402
    (8, 1, 1, '13:00:00', '18:00:00'),  -- Gómez · consultorio 101
    (8, 1, 2, '13:00:00', '18:00:00'),  -- Gómez · consultorio 101
    (8, 1, 3, '13:00:00', '18:00:00'),  -- Gómez · consultorio 101
    (8, 1, 4, '13:00:00', '18:00:00'),  -- Gómez · consultorio 101
    (8, 1, 5, '13:00:00', '18:00:00'),  -- Gómez · consultorio 101
    (9, 6, 1, '07:00:00', '12:00:00'),  -- Castillo · consultorio 203
    (9, 6, 2, '07:00:00', '12:00:00');  -- Castillo · consultorio 203

INSERT INTO doctor_schedules (doctor_id, office_id, day_of_week, start_time, end_time) VALUES
    (9, 6, 3, '07:00:00', '12:00:00'),  -- Castillo · consultorio 203
    (9, 6, 4, '07:00:00', '12:00:00'),  -- Castillo · consultorio 203
    (9, 6, 5, '07:00:00', '12:00:00'),  -- Castillo · consultorio 203
    (10, 6, 1, '13:00:00', '18:00:00'),  -- Ortega · consultorio 203
    (10, 6, 3, '13:00:00', '18:00:00'),  -- Ortega · consultorio 203
    (10, 6, 5, '13:00:00', '18:00:00'),  -- Ortega · consultorio 203
    (11, 2, 2, '07:00:00', '12:00:00'),  -- Duarte · consultorio 102
    (11, 2, 4, '07:00:00', '12:00:00'),  -- Duarte · consultorio 102
    (12, 8, 1, '07:00:00', '12:00:00');  -- Serrano · consultorio 302

-- ---------------------------------------------------------------------
-- Novedades. Gómez (8) está de vacaciones del 1 al 15 de diciembre: no tiene citas en diciembre
-- ---------------------------------------------------------------------
INSERT INTO doctor_absences (doctor_id, absence_type, start_date, end_date, notes) VALUES
    (8, 'VACACIONES', '2026-12-01', '2026-12-15', 'Vacaciones de fin de año'),
    (3, 'CAPACITACION', '2026-10-15', '2026-10-16', 'Congreso de medicina familiar'),
    (5, 'INCAPACIDAD', '2026-09-21', '2026-09-23', 'Incapacidad por gripe'),
    (6, 'VACACIONES', '2026-09-28', '2026-10-02', 'Vacaciones'),
    (11, 'INCAPACIDAD', '2026-12-10', '2026-12-11', 'Cirugía menor programada'),
    (9, 'CAPACITACION', '2026-11-05', '2026-11-06', 'Curso de dermatoscopia'),
    (4, 'VACACIONES', '2026-07-01', '2026-07-15', 'Vacaciones de mitad de año'),
    (2, 'CAPACITACION', '2026-10-29', '2026-10-30', 'Actualización en pediatría'),
    (7, 'INCAPACIDAD', '2026-11-17', '2026-11-18', 'Incapacidad médica'),
    (10, 'VACACIONES', '2026-12-14', '2026-12-15', 'Permiso compensatorio'),
    (1, 'CAPACITACION', '2026-09-10', '2026-09-11', 'Simposio de cardiología');

-- ---------------------------------------------------------------------
-- Tipos de documento
-- ---------------------------------------------------------------------
INSERT INTO document_types (code, name) VALUES
    ('CC', 'Cédula de ciudadanía'),
    ('TI', 'Tarjeta de identidad'),
    ('CE', 'Cédula de extranjería'),
    ('PA', 'Pasaporte'),
    ('PPT', 'Permiso por protección temporal'),
    ('RC', 'Registro civil'),
    ('CD', 'Carné diplomático'),
    ('SC', 'Salvoconducto'),
    ('PE', 'Permiso especial de permanencia'),
    ('CN', 'Certificado de nacido vivo'),
    ('AS', 'Adulto sin identificación'),
    ('MS', 'Menor sin identificación');

-- ---------------------------------------------------------------------
-- Pacientes. #3 (CC) y #6 (TI) comparten número con distinto tipo (RP-01). Varios sin correo
-- ---------------------------------------------------------------------
INSERT INTO patients (document_type_id, document_number, first_name, last_name, birth_date, sex, address, city_id, email, created_at) VALUES
    (1, '91234567', 'Luis Alberto', 'Cárdenas Pinto', '1955-03-14', 'MASCULINO', 'Calle 45 # 30-12', 1, 'lcardenas@gmail.com', '2024-01-01 09:00:00'),  -- id 1 · hipertenso, el paciente con más atenciones
    (1, '63345123', 'María Fernanda', 'Rueda Gómez', '1978-07-02', 'FEMENINO', 'Carrera 27 # 36-08', 1, 'mfrueda@hotmail.com', '2024-02-02 09:00:00'),  -- id 2 · alérgica a penicilina y amoxicilina
    (1, '1098765432', 'Juan Pablo', 'Ortiz Mejía', '1990-11-23', 'MASCULINO', 'Calle 105 # 22-40', 2, 'jportiz@gmail.com', '2024-03-03 09:00:00'),  -- id 3 · cambió de EPS en octubre
    (1, '37890123', 'Gloria Inés', 'Martínez Duarte', '1952-01-30', 'FEMENINO', 'Carrera 9 # 12-33', 3, NULL, '2024-04-04 09:00:00'),  -- id 4 · hipertensa y diabética, nacida antes de 1960
    (1, '1095432198', 'Camilo', 'Herrera Sanabria', '1995-05-17', 'MASCULINO', 'Calle 8 # 4-21', 4, 'camiloh95@gmail.com', '2024-05-05 09:00:00'),  -- id 5 · dos inasistencias
    (2, '1098765432', 'Valentina', 'Ortiz Rueda', '2012-04-09', 'FEMENINO', 'Calle 105 # 22-40', 2, NULL, '2024-06-06 09:00:00'),  -- id 6 · mismo número que el #3 con TI; asmática; alérgica al ibuprofeno
    (1, '13789456', 'Pedro Antonio', 'Jaimes Rojas', '1968-09-05', 'MASCULINO', 'Carrera 33 # 52-10', 1, NULL, '2024-07-07 09:00:00'),  -- id 7 · su afiliación venció el 15/11
    (1, '1102345678', 'Sandra Milena', 'Pérez Arenas', '1985-12-12', 'FEMENINO', 'Calle 56 # 17-30', 1, 'sandrap@yahoo.com', '2024-08-08 09:00:00'),  -- id 8
    (3, 'E8456123', 'Carlos Eduardo', 'Mendoza Linares', '1983-06-21', 'MASCULINO', 'Carrera 21 # 45-60', 1, 'cmendoza@outlook.com', '2024-09-09 09:00:00'),  -- id 9
    (1, '5567890', 'Rafael', 'Quiroga Becerra', '1949-10-03', 'MASCULINO', 'Calle 20 # 6-15', 3, NULL, '2024-10-10 09:00:00'),  -- id 10 · hipertenso
    (1, '1005678234', 'Daniela', 'Suárez Torres', '1998-02-14', 'FEMENINO', 'Carrera 15 # 9-30', 4, 'dsuarez@gmail.com', '2024-11-11 09:00:00'),  -- id 11
    (1, '28123456', 'Esperanza', 'Vargas León', '1958-08-19', 'FEMENINO', 'Calle 31 # 28-05', 2, 'esperanzav@gmail.com', '2024-12-12 09:00:00'),  -- id 12 · diabética
    (6, '1097001122', 'Santiago', 'Pérez Arenas', '2020-03-28', 'MASCULINO', 'Calle 56 # 17-30', 1, NULL, '2024-01-13 09:00:00'),  -- id 13
    (1, '91456789', 'Hernando', 'Blanco Serrano', '1960-12-01', 'MASCULINO', 'Carrera 8 # 3-44', 5, NULL, '2024-02-14 09:00:00'),  -- id 14
    (1, '63567890', 'Rosa Elena', 'Delgado Patiño', '1957-04-25', 'FEMENINO', 'Calle 48 # 35-19', 1, 'rosaelena57@gmail.com', '2024-03-15 09:00:00'),  -- id 15 · hipertensa
    (4, 'AV1234567', 'Mariana', 'López Fernández', '1991-08-08', 'FEMENINO', 'Carrera 36 # 42-11', 1, 'mlopezf@gmail.com', '2024-04-16 09:00:00'),  -- id 16
    (5, '5023456', 'José Gregorio', 'Rivas Medina', '1987-01-19', 'MASCULINO', 'Calle 11 # 26-70', 3, NULL, '2024-05-17 09:00:00'),  -- id 17
    (1, '1098123987', 'Andrea Carolina', 'Mantilla Ruiz', '1993-09-30', 'FEMENINO', 'Calle 200 # 13-50', 2, 'andream@gmail.com', '2024-06-18 09:00:00'),  -- id 18
    (1, '1100987654', 'Kevin', 'Gutiérrez Ardila', '2001-07-07', 'MASCULINO', 'Carrera 5 # 10-08', 4, 'kevin.ga@gmail.com', '2024-07-19 09:00:00'),  -- id 19
    (1, '27987654', 'Ligia', 'Ramírez Castro', '1945-05-05', 'FEMENINO', 'Calle 35 # 19-41', 1, NULL, '2024-08-20 09:00:00'),  -- id 20 · hipertensa
    (2, '1097345678', 'Samuel', 'Castro Ramírez', '2010-10-10', 'MASCULINO', 'Calle 35 # 19-41', 1, 'samuelc@gmail.com', '2024-09-21 09:00:00'),  -- id 21
    (1, '1096123456', 'Natalia', 'Bautista Gélvez', '1996-03-03', 'FEMENINO', 'Carrera 12 # 20-31', 6, 'nbautista@gmail.com', '2024-10-22 09:00:00'),  -- id 22 · embarazada
    (1, '1101234567', 'Óscar', 'Galvis Plata', '1979-11-11', 'MASCULINO', 'Calle 70 # 44-10', 7, 'ogalvis@gmail.com', '2024-11-23 09:00:00'),  -- id 23
    (1, '1095111222', 'Claudia', 'Moreno Hernández', '1988-06-16', 'FEMENINO', 'Carrera 22 # 14-09', 2, 'claudiamh@gmail.com', '2024-12-24 09:00:00'),  -- id 24
    (2, '1097888999', 'Isabella', 'Moreno Hernández', '2014-12-20', 'FEMENINO', 'Carrera 22 # 14-09', 2, NULL, '2024-01-25 09:00:00'),  -- id 25
    (1, '91000111', 'Álvaro', 'Sierra Rangel', '1956-02-02', 'MASCULINO', 'Calle 2 # 3-04', 4, 'asierra@gmail.com', '2024-02-26 09:00:00'),  -- id 26
    (1, '1093777666', 'Paola', 'Jiménez Uribe', '1990-04-04', 'FEMENINO', 'Carrera 40 # 50-60', 9, 'pjimenez@gmail.com', '2024-03-27 09:00:00'),  -- id 27
    (1, '1094555444', 'Diego', 'Acevedo Lizarazo', '1985-10-31', 'MASCULINO', 'Calle 9 # 9-99', 8, NULL, '2024-04-01 09:00:00'),  -- id 28
    (1, '1102999888', 'Lorena', 'Pinzón Ariza', '1999-01-15', 'FEMENINO', 'Carrera 30 # 33-33', 1, 'lorenapz@gmail.com', '2024-05-02 09:00:00'),  -- id 29 · particular
    (3, 'E9123456', 'Gabriel', 'Fuentes Mora', '1975-05-25', 'MASCULINO', 'Calle 52 # 31-15', 10, 'gfuentes@gmail.com', '2024-06-03 09:00:00');  -- id 30 · particular

-- ---------------------------------------------------------------------
-- Teléfonos: varios por paciente y uno solo principal
-- ---------------------------------------------------------------------
INSERT INTO patient_phones (patient_id, phone_number, phone_type, is_main) VALUES
    (1, '3000007919', 'CELULAR', TRUE),
    (1, '3000112648', 'TRABAJO', FALSE),
    (2, '3000015838', 'CELULAR', TRUE),
    (2, '3000120567', 'TRABAJO', FALSE),
    (2, '6060006602', 'FIJO', FALSE),
    (3, '3000023757', 'CELULAR', TRUE),
    (4, '3000031676', 'CELULAR', TRUE),
    (4, '3000136405', 'TRABAJO', FALSE),
    (5, '3000039595', 'CELULAR', TRUE),
    (5, '3000144324', 'TRABAJO', FALSE),
    (5, '6070016505', 'FIJO', FALSE),
    (6, '3000047514', 'CELULAR', TRUE),
    (7, '3000055433', 'CELULAR', TRUE),
    (7, '3000160162', 'TRABAJO', FALSE),
    (8, '3000063352', 'CELULAR', TRUE),
    (8, '3000168081', 'TRABAJO', FALSE),
    (8, '6060026408', 'FIJO', FALSE),
    (9, '3000071271', 'CELULAR', TRUE),
    (10, '3000079190', 'CELULAR', TRUE),
    (10, '3000183919', 'TRABAJO', FALSE),
    (11, '3000087109', 'CELULAR', TRUE),
    (11, '3000191838', 'TRABAJO', FALSE),
    (11, '6070036311', 'FIJO', FALSE),
    (12, '3000095028', 'CELULAR', TRUE),
    (13, '3000102947', 'CELULAR', TRUE),
    (13, '3000207676', 'TRABAJO', FALSE),
    (14, '3000110866', 'CELULAR', TRUE),
    (14, '3000215595', 'TRABAJO', FALSE),
    (14, '6060046214', 'FIJO', FALSE),
    (15, '3000118785', 'CELULAR', TRUE),
    (16, '3000126704', 'CELULAR', TRUE),
    (16, '3000231433', 'TRABAJO', FALSE),
    (17, '3000134623', 'CELULAR', TRUE),
    (17, '3000239352', 'TRABAJO', FALSE),
    (17, '6070056117', 'FIJO', FALSE),
    (18, '3000142542', 'CELULAR', TRUE),
    (19, '3000150461', 'CELULAR', TRUE),
    (19, '3000255190', 'TRABAJO', FALSE),
    (20, '3000158380', 'CELULAR', TRUE),
    (20, '3000263109', 'TRABAJO', FALSE);

INSERT INTO patient_phones (patient_id, phone_number, phone_type, is_main) VALUES
    (20, '6060066020', 'FIJO', FALSE),
    (21, '3000166299', 'CELULAR', TRUE),
    (22, '3000174218', 'CELULAR', TRUE),
    (22, '3000278947', 'TRABAJO', FALSE),
    (23, '3000182137', 'CELULAR', TRUE),
    (23, '3000286866', 'TRABAJO', FALSE),
    (23, '6070075923', 'FIJO', FALSE),
    (24, '3000190056', 'CELULAR', TRUE),
    (25, '3000197975', 'CELULAR', TRUE),
    (25, '3000302704', 'TRABAJO', FALSE),
    (26, '3000205894', 'CELULAR', TRUE),
    (26, '3000310623', 'TRABAJO', FALSE),
    (26, '6060085826', 'FIJO', FALSE),
    (27, '3000213813', 'CELULAR', TRUE),
    (28, '3000221732', 'CELULAR', TRUE),
    (28, '3000326461', 'TRABAJO', FALSE),
    (29, '3000229651', 'CELULAR', TRUE),
    (29, '3000334380', 'TRABAJO', FALSE),
    (29, '6070095729', 'FIJO', FALSE),
    (30, '3000237570', 'CELULAR', TRUE);

-- ---------------------------------------------------------------------
-- Contactos de emergencia (uno o más por paciente). El último se borra en la sección de DELETE
-- ---------------------------------------------------------------------
INSERT INTO emergency_contacts (patient_id, full_name, relationship, phone_number) VALUES
    (1, 'Fernando Cárdenas', 'Hermana', '3100008123'),
    (2, 'Patricia Rueda', 'Padre', '3100016246'),
    (3, 'Julián Ortiz', 'Padre', '3100024369'),
    (4, 'Jorge Martínez', 'Hijo', '3100032492'),
    (5, 'Carolina Herrera', 'Hermano', '3100040615'),
    (6, 'Carolina Ortiz', 'Hermana', '3100048738'),
    (7, 'Andrés Jaimes', 'Padre', '3100056861'),
    (8, 'Carolina Pérez', 'Padre', '3100064984'),
    (9, 'Patricia Mendoza', 'Madre', '3100073107'),
    (10, 'Martha Quiroga', 'Esposa', '3100081230'),
    (11, 'Carolina Suárez', 'Esposo', '3100089353'),
    (12, 'Julián Vargas', 'Esposa', '3100097476'),
    (13, 'Carolina Pérez', 'Hijo', '3100105599'),
    (14, 'Fernando Blanco', 'Hija', '3100113722'),
    (15, 'Patricia Delgado', 'Hermana', '3100121845'),
    (16, 'Lucía López', 'Esposo', '3100129968'),
    (17, 'Julián Rivas', 'Padre', '3100138091'),
    (18, 'Carolina Mantilla', 'Hija', '3100146214'),
    (19, 'Lucía Gutiérrez', 'Esposa', '3100154337'),
    (20, 'Andrés Ramírez', 'Padre', '3100162460'),
    (21, 'Andrés Castro', 'Hermana', '3100170583'),
    (22, 'Carolina Bautista', 'Padre', '3100178706'),
    (23, 'Patricia Galvis', 'Esposo', '3100186829'),
    (24, 'Carolina Moreno', 'Padre', '3100194952'),
    (25, 'Lucía Moreno', 'Hija', '3100203075'),
    (26, 'Patricia Sierra', 'Padre', '3100211198'),
    (27, 'Martha Jiménez', 'Esposo', '3100219321'),
    (28, 'Julián Acevedo', 'Padre', '3100227444'),
    (29, 'Carolina Pinzón', 'Madre', '3100235567'),
    (30, 'Lucía Fuentes', 'Madre', '3100243690'),
    (1, 'Beatriz Cárdenas', 'Hermana', '3157778899'),
    (6, 'Juan Pablo Ortiz Mejía', 'Padre', '3001234567'),
    (13, 'Sandra Milena Pérez Arenas', 'Madre', '3209876543'),
    (5, 'Contacto duplicado por error', 'Amigo', '3000000000');

-- ---------------------------------------------------------------------
-- Aseguradoras
-- ---------------------------------------------------------------------
INSERT INTO insurers (nit, name, insurer_type) VALUES
    ('900156264-2', 'NUEVA EPS', 'EPS'),  -- id 1
    ('800251440-6', 'EPS SANITAS', 'EPS'),  -- id 2
    ('800088702-2', 'EPS SURA', 'EPS'),  -- id 3
    ('800130907-4', 'SALUD TOTAL EPS', 'EPS'),  -- id 4
    ('900226715-3', 'COOSALUD EPS', 'EPS'),  -- id 5
    ('830003564-7', 'FAMISANAR EPS', 'EPS'),  -- id 6
    ('860066942-7', 'COMPENSAR EPS', 'EPS'),  -- id 7
    ('800149453-1', 'COLSANITAS MEDICINA PREPAGADA', 'PREPAGADA'),  -- id 8
    ('800170494-5', 'SURA MEDICINA PREPAGADA', 'PREPAGADA'),  -- id 9
    ('805009741-0', 'COOMEVA MEDICINA PREPAGADA', 'PREPAGADA');  -- id 10

-- ---------------------------------------------------------------------
-- Planes del negocio con su copago (son 4 por definición del negocio, como las sedes)
-- ---------------------------------------------------------------------
INSERT INTO plans (name, copay_percentage) VALUES
    ('CONTRIBUTIVO', 15.00),  -- id 1
    ('SUBSIDIADO', 5.00),  -- id 2
    ('PREPAGADA', 20.00),  -- id 3
    ('PARTICULAR', 100.00);  -- id 4

-- ---------------------------------------------------------------------
-- Afiliaciones. #3 tiene una vencida y una vigente; #29 y #30 no tienen (particulares); #7 vence el 15/11
-- ---------------------------------------------------------------------
INSERT INTO affiliations (patient_id, insurer_id, plan_id, start_date, end_date, is_active) VALUES
    (1, 1, 1, '2024-02-01', NULL, TRUE),
    (2, 8, 3, '2024-03-01', NULL, TRUE),
    (3, 5, 2, '2025-02-01', '2026-09-30', FALSE),
    (3, 1, 1, '2026-10-01', NULL, TRUE),
    (4, 5, 2, '2024-05-01', NULL, TRUE),
    (5, 3, 1, '2024-06-01', NULL, TRUE),
    (6, 1, 1, '2025-07-01', NULL, TRUE),
    (7, 4, 1, '2025-11-16', '2026-11-15', TRUE),
    (8, 2, 1, '2024-09-01', NULL, TRUE),
    (9, 9, 3, '2025-10-01', NULL, TRUE),
    (10, 5, 2, '2024-11-01', NULL, TRUE),
    (11, 4, 1, '2024-12-01', NULL, TRUE),
    (12, 6, 1, '2025-01-01', NULL, TRUE),
    (13, 2, 1, '2024-02-01', NULL, TRUE),
    (14, 5, 2, '2024-03-01', NULL, TRUE),
    (15, 10, 3, '2025-04-01', NULL, TRUE),
    (16, 8, 3, '2024-05-01', NULL, TRUE),
    (17, 1, 2, '2024-06-01', NULL, TRUE),
    (18, 3, 1, '2025-07-01', NULL, TRUE),
    (19, 3, 1, '2022-01-01', '2023-12-31', FALSE),
    (19, 7, 1, '2024-08-01', NULL, TRUE),
    (20, 1, 2, '2024-09-01', NULL, TRUE),
    (21, 7, 1, '2025-10-01', NULL, TRUE),
    (22, 3, 1, '2024-11-01', NULL, TRUE),
    (23, 9, 3, '2024-12-01', NULL, TRUE),
    (24, 2, 1, '2025-01-01', NULL, TRUE),
    (25, 2, 1, '2024-02-01', NULL, TRUE),
    (26, 6, 1, '2021-05-01', '2023-06-30', FALSE),
    (26, 4, 2, '2024-03-01', NULL, TRUE),
    (27, 6, 1, '2025-04-01', NULL, TRUE),
    (28, 5, 2, '2024-05-01', NULL, TRUE);

-- ---------------------------------------------------------------------
-- Tipos de cita: la duración depende del tipo
-- ---------------------------------------------------------------------
INSERT INTO appointment_types (name, duration_min) VALUES
    ('PRIMERA VEZ', 30),  -- id 1
    ('CONTROL', 20),  -- id 2
    ('PROCEDIMIENTO MENOR', 40),  -- id 3
    ('TOMA DE MUESTRAS', 20),  -- id 4
    ('LECTURA DE RESULTADOS', 20),  -- id 5
    ('CONTROL PRENATAL', 30),  -- id 6
    ('VALORACION PREQUIRURGICA', 40),  -- id 7
    ('CURACION', 30),  -- id 8
    ('ELECTROCARDIOGRAMA', 20),  -- id 9
    ('PSICOTERAPIA', 40);  -- id 10

-- ---------------------------------------------------------------------
-- Motivos de cancelación
-- ---------------------------------------------------------------------
INSERT INTO cancellation_reasons (name) VALUES
    ('ENFERMEDAD'),  -- id 1
    ('VIAJE'),  -- id 2
    ('OLVIDO'),  -- id 3
    ('CAMBIO DE EPS'),  -- id 4
    ('SOLICITUD DEL MEDICO'),  -- id 5
    ('CALAMIDAD DOMESTICA'),  -- id 6
    ('MOTIVOS LABORALES'),  -- id 7
    ('PROBLEMAS DE TRANSPORTE'),  -- id 8
    ('CITA DUPLICADA'),  -- id 9
    ('DIFICULTAD ECONOMICA');  -- id 10

-- ---------------------------------------------------------------------
-- Tarifas: dos vigencias por servicio y plan (antigua hasta 31/10, actual desde 01/11)
-- ---------------------------------------------------------------------
INSERT INTO services (cups_code, name) VALUES
    ('890201', 'Consulta de primera vez por medicina general'),  -- id 1
    ('890301', 'Consulta de control por medicina general'),  -- id 2
    ('890202', 'Consulta de primera vez por medicina especializada'),  -- id 3
    ('890302', 'Consulta de control por medicina especializada'),  -- id 4
    ('890208', 'Consulta de primera vez por psicología'),  -- id 5
    ('943102', 'Psicoterapia individual'),  -- id 6
    ('895100', 'Electrocardiograma de ritmo o de superficie'),  -- id 7
    ('903841', 'Glucometría'),  -- id 8
    ('869501', 'Curación de herida'),  -- id 9
    ('906901', 'Toma de muestra de sangre venosa'),  -- id 10
    ('861411', 'Procedimiento menor: retiro de lesión cutánea'),  -- id 11
    ('939403', 'Nebulización');  -- id 12

INSERT INTO tariffs (service_id, plan_id, price, valid_from, valid_to) VALUES
    (1, 1, 45400.00, '2026-01-01', '2026-10-31'),
    (1, 1, 48800.00, '2026-11-01', '2026-12-31'),
    (1, 2, 36300.00, '2026-01-01', '2026-10-31'),
    (1, 2, 39000.00, '2026-11-01', '2026-12-31'),
    (1, 3, 69600.00, '2026-01-01', '2026-10-31'),
    (1, 3, 74800.00, '2026-11-01', '2026-12-31'),
    (1, 4, 60500.00, '2026-01-01', '2026-10-31'),
    (1, 4, 65000.00, '2026-11-01', '2026-12-31'),
    (2, 1, 38400.00, '2026-01-01', '2026-10-31'),
    (2, 1, 41300.00, '2026-11-01', '2026-12-31'),
    (2, 2, 30700.00, '2026-01-01', '2026-10-31'),
    (2, 2, 33000.00, '2026-11-01', '2026-12-31'),
    (2, 3, 58800.00, '2026-01-01', '2026-10-31'),
    (2, 3, 63200.00, '2026-11-01', '2026-12-31'),
    (2, 4, 51200.00, '2026-01-01', '2026-10-31'),
    (2, 4, 55000.00, '2026-11-01', '2026-12-31'),
    (3, 1, 94200.00, '2026-01-01', '2026-10-31'),
    (3, 1, 101300.00, '2026-11-01', '2026-12-31'),
    (3, 2, 75300.00, '2026-01-01', '2026-10-31'),
    (3, 2, 81000.00, '2026-11-01', '2026-12-31'),
    (3, 3, 144400.00, '2026-01-01', '2026-10-31'),
    (3, 3, 155300.00, '2026-11-01', '2026-12-31'),
    (3, 4, 125600.00, '2026-01-01', '2026-10-31'),
    (3, 4, 135000.00, '2026-11-01', '2026-12-31'),
    (4, 1, 76700.00, '2026-01-01', '2026-10-31'),
    (4, 1, 82500.00, '2026-11-01', '2026-12-31'),
    (4, 2, 61400.00, '2026-01-01', '2026-10-31'),
    (4, 2, 66000.00, '2026-11-01', '2026-12-31'),
    (4, 3, 117600.00, '2026-01-01', '2026-10-31'),
    (4, 3, 126500.00, '2026-11-01', '2026-12-31'),
    (4, 4, 102300.00, '2026-01-01', '2026-10-31'),
    (4, 4, 110000.00, '2026-11-01', '2026-12-31'),
    (5, 1, 62800.00, '2026-01-01', '2026-10-31'),
    (5, 1, 67500.00, '2026-11-01', '2026-12-31'),
    (5, 2, 50200.00, '2026-01-01', '2026-10-31'),
    (5, 2, 54000.00, '2026-11-01', '2026-12-31'),
    (5, 3, 96300.00, '2026-01-01', '2026-10-31'),
    (5, 3, 103500.00, '2026-11-01', '2026-12-31'),
    (5, 4, 83700.00, '2026-01-01', '2026-10-31'),
    (5, 4, 90000.00, '2026-11-01', '2026-12-31'),
    (6, 1, 83700.00, '2026-01-01', '2026-10-31'),
    (6, 1, 90000.00, '2026-11-01', '2026-12-31'),
    (6, 2, 67000.00, '2026-01-01', '2026-10-31'),
    (6, 2, 72000.00, '2026-11-01', '2026-12-31'),
    (6, 3, 128300.00, '2026-01-01', '2026-10-31'),
    (6, 3, 138000.00, '2026-11-01', '2026-12-31'),
    (6, 4, 111600.00, '2026-01-01', '2026-10-31'),
    (6, 4, 120000.00, '2026-11-01', '2026-12-31');

INSERT INTO tariffs (service_id, plan_id, price, valid_from, valid_to) VALUES
    (7, 1, 59300.00, '2026-01-01', '2026-10-31'),
    (7, 1, 63800.00, '2026-11-01', '2026-12-31'),
    (7, 2, 47400.00, '2026-01-01', '2026-10-31'),
    (7, 2, 51000.00, '2026-11-01', '2026-12-31'),
    (7, 3, 90900.00, '2026-01-01', '2026-10-31'),
    (7, 3, 97700.00, '2026-11-01', '2026-12-31'),
    (7, 4, 79100.00, '2026-01-01', '2026-10-31'),
    (7, 4, 85000.00, '2026-11-01', '2026-12-31'),
    (8, 1, 12600.00, '2026-01-01', '2026-10-31'),
    (8, 1, 13500.00, '2026-11-01', '2026-12-31'),
    (8, 2, 10000.00, '2026-01-01', '2026-10-31'),
    (8, 2, 10800.00, '2026-11-01', '2026-12-31'),
    (8, 3, 19300.00, '2026-01-01', '2026-10-31'),
    (8, 3, 20700.00, '2026-11-01', '2026-12-31'),
    (8, 4, 16700.00, '2026-01-01', '2026-10-31'),
    (8, 4, 18000.00, '2026-11-01', '2026-12-31'),
    (9, 1, 31400.00, '2026-01-01', '2026-10-31'),
    (9, 1, 33800.00, '2026-11-01', '2026-12-31'),
    (9, 2, 25100.00, '2026-01-01', '2026-10-31'),
    (9, 2, 27000.00, '2026-11-01', '2026-12-31'),
    (9, 3, 48100.00, '2026-01-01', '2026-10-31'),
    (9, 3, 51700.00, '2026-11-01', '2026-12-31'),
    (9, 4, 41900.00, '2026-01-01', '2026-10-31'),
    (9, 4, 45000.00, '2026-11-01', '2026-12-31'),
    (10, 1, 15300.00, '2026-01-01', '2026-10-31'),
    (10, 1, 16500.00, '2026-11-01', '2026-12-31'),
    (10, 2, 12300.00, '2026-01-01', '2026-10-31'),
    (10, 2, 13200.00, '2026-11-01', '2026-12-31'),
    (10, 3, 23500.00, '2026-01-01', '2026-10-31'),
    (10, 3, 25300.00, '2026-11-01', '2026-12-31'),
    (10, 4, 20500.00, '2026-01-01', '2026-10-31'),
    (10, 4, 22000.00, '2026-11-01', '2026-12-31'),
    (11, 1, 104600.00, '2026-01-01', '2026-10-31'),
    (11, 1, 112500.00, '2026-11-01', '2026-12-31'),
    (11, 2, 83700.00, '2026-01-01', '2026-10-31'),
    (11, 2, 90000.00, '2026-11-01', '2026-12-31'),
    (11, 3, 160400.00, '2026-01-01', '2026-10-31'),
    (11, 3, 172500.00, '2026-11-01', '2026-12-31'),
    (11, 4, 139500.00, '2026-01-01', '2026-10-31'),
    (11, 4, 150000.00, '2026-11-01', '2026-12-31'),
    (12, 1, 20900.00, '2026-01-01', '2026-10-31'),
    (12, 1, 22500.00, '2026-11-01', '2026-12-31'),
    (12, 2, 16700.00, '2026-01-01', '2026-10-31'),
    (12, 2, 18000.00, '2026-11-01', '2026-12-31'),
    (12, 3, 32100.00, '2026-01-01', '2026-10-31'),
    (12, 3, 34500.00, '2026-11-01', '2026-12-31'),
    (12, 4, 27900.00, '2026-01-01', '2026-10-31'),
    (12, 4, 30000.00, '2026-11-01', '2026-12-31');

-- ---------------------------------------------------------------------
-- Métodos de pago
-- ---------------------------------------------------------------------
INSERT INTO payment_methods (name) VALUES
    ('EFECTIVO'),
    ('TARJETA DEBITO'),
    ('TARJETA CREDITO'),
    ('TRANSFERENCIA'),
    ('PSE'),
    ('NEQUI'),
    ('DAVIPLATA'),
    ('CHEQUE'),
    ('CONSIGNACION'),
    ('BONO DE REGALO');

-- ---------------------------------------------------------------------
-- Catálogo CIE-10
-- ---------------------------------------------------------------------
INSERT INTO diagnoses (code, name) VALUES
    ('I10', 'Hipertensión esencial (primaria)'),  -- id 1
    ('E11', 'Diabetes mellitus tipo 2'),  -- id 2
    ('J06', 'Infección aguda de las vías respiratorias superiores'),  -- id 3
    ('K29', 'Gastritis y duodenitis'),  -- id 4
    ('M54', 'Dorsalgia'),  -- id 5
    ('F41', 'Trastorno de ansiedad'),  -- id 6
    ('N39', 'Infección de vías urinarias'),  -- id 7
    ('J45', 'Asma'),  -- id 8
    ('E66', 'Obesidad'),  -- id 9
    ('L20', 'Dermatitis atópica'),  -- id 10
    ('Z00', 'Examen general sin quejas'),  -- id 11
    ('Z34', 'Supervisión de embarazo normal'),  -- id 12
    ('L70', 'Acné'),  -- id 13
    ('F32', 'Episodio depresivo'),  -- id 14
    ('E78', 'Hiperlipidemia'),  -- id 15
    ('R51', 'Cefalea');  -- id 16

-- ---------------------------------------------------------------------
-- Principios activos y medicamentos (Advil y Motrin son marcas del mismo principio: ibuprofeno)
-- ---------------------------------------------------------------------
INSERT INTO active_ingredients (name) VALUES
    ('PENICILINA'),  -- id 1
    ('AMOXICILINA'),  -- id 2
    ('IBUPROFENO'),  -- id 3
    ('ACETAMINOFEN'),  -- id 4
    ('LOSARTAN'),  -- id 5
    ('METFORMINA'),  -- id 6
    ('OMEPRAZOL'),  -- id 7
    ('SALBUTAMOL'),  -- id 8
    ('SERTRALINA'),  -- id 9
    ('CETIRIZINA'),  -- id 10
    ('NAPROXENO'),  -- id 11
    ('TRIMETOPRIMA/SULFAMETOXAZOL'),  -- id 12
    ('HIDROCORTISONA'),  -- id 13
    ('ATORVASTATINA'),  -- id 14
    ('NITROFURANTOINA'),  -- id 15
    ('ACIDO FOLICO');  -- id 16

INSERT INTO medications (commercial_name, presentation, active_ingredient_id) VALUES
    ('Penicilina G Benzatínica', 'Ampolla 1.200.000 UI', 1),  -- id 1
    ('Amoxal', 'Cápsula 500 mg', 2),  -- id 2
    ('Advil', 'Tableta 400 mg', 3),  -- id 3
    ('Motrin', 'Suspensión 100 mg/5 mL', 3),  -- id 4
    ('Dolex', 'Tableta 500 mg', 4),  -- id 5
    ('Cozaar', 'Tableta 50 mg', 5),  -- id 6
    ('Glucophage', 'Tableta 850 mg', 6),  -- id 7
    ('Omeprazol MK', 'Cápsula 20 mg', 7),  -- id 8
    ('Ventolin', 'Inhalador 100 mcg/dosis', 8),  -- id 9
    ('Zoloft', 'Tableta 50 mg', 9),  -- id 10
    ('Zyrtec', 'Tableta 10 mg', 10),  -- id 11
    ('Naproxeno MK', 'Tableta 250 mg', 11),  -- id 12
    ('Bactrim Forte', 'Tableta 800/160 mg', 12),  -- id 13
    ('Hidrocortisona Genfar', 'Crema 1 %', 13),  -- id 14
    ('Lipitor', 'Tableta 20 mg', 14),  -- id 15
    ('Macrodantina', 'Cápsula 100 mg', 15),  -- id 16
    ('Ácido Fólico MK', 'Tableta 1 mg', 16);  -- id 17

-- ---------------------------------------------------------------------
-- Alergias del paciente (contra el principio activo)
-- ---------------------------------------------------------------------
INSERT INTO patient_allergies (patient_id, active_ingredient_id, severity, recorded_at) VALUES
    (2, 1, 'SEVERA', '2019-05-10'),
    (2, 2, 'MODERADA', '2019-05-10'),
    (6, 3, 'MODERADA', '2021-08-03'),
    (9, 12, 'SEVERA', '2020-02-14'),
    (11, 11, 'LEVE', '2023-03-22'),
    (14, 1, 'SEVERA', '2015-09-01'),
    (17, 4, 'LEVE', '2022-06-30'),
    (19, 10, 'LEVE', '2024-01-09'),
    (22, 3, 'MODERADA', '2018-11-05'),
    (27, 2, 'MODERADA', '2021-04-18'),
    (1, 11, 'MODERADA', '2020-07-07');

-- ---------------------------------------------------------------------
-- Exámenes de laboratorio con unidad y rango de referencia
-- ---------------------------------------------------------------------
INSERT INTO lab_tests (code, name, unit, ref_min, ref_max) VALUES
    ('GLU', 'Glucosa en ayunas', 'mg/dL', 70.00, 100.00),
    ('HBA1C', 'Hemoglobina glicosilada', '%', 4.00, 5.60),
    ('COLT', 'Colesterol total', 'mg/dL', 120.00, 200.00),
    ('HDL', 'Colesterol HDL', 'mg/dL', 40.00, 60.00),
    ('LDL', 'Colesterol LDL', 'mg/dL', 50.00, 130.00),
    ('TRIG', 'Triglicéridos', 'mg/dL', 50.00, 150.00),
    ('CREA', 'Creatinina', 'mg/dL', 0.60, 1.20),
    ('BUN', 'Nitrógeno ureico', 'mg/dL', 7.00, 20.00),
    ('HGB', 'Hemoglobina', 'g/dL', 12.00, 17.00),
    ('TSH', 'Hormona estimulante de tiroides', 'mUI/L', 0.40, 4.00),
    ('PLT', 'Plaquetas', 'x10^3/uL', 150.00, 450.00),
    ('LEU', 'Leucocitos', 'x10^3/uL', 4.50, 11.00);

-- ---------------------------------------------------------------------
-- Citas (296). Todas caen dentro del horario del médico, sin cruces de médico ni de consultorio
-- ---------------------------------------------------------------------
-- status_changed_at y updated_by guardan el último cambio de estado.
INSERT INTO appointments (patient_id, doctor_id, specialty_id, office_id, appointment_type_id, start_at, status, cancellation_reason_id, created_at, created_by, status_changed_at, updated_by) VALUES
    (10, 9, 5, 6, 1, '2026-09-01 07:00:00', 'ATENDIDA', NULL, '2026-08-15 03:05:00', 'recepcion.canaveral', '2026-09-01 07:30:00', 'acastillo'),  -- id 1
    (14, 4, 1, 10, 8, '2026-09-01 07:20:00', 'CANCELADA', 5, '2026-08-28 02:05:00', 'recepcion.piedecuesta', '2026-08-29 15:57:00', 'recepcion.piedecuesta'),  -- id 2
    (30, 2, 5, 8, 2, '2026-09-01 07:40:00', 'ATENDIDA', NULL, '2026-08-23 01:15:00', 'recepcion.giron', '2026-09-01 08:00:00', 'jpabon'),  -- id 3
    (1, 4, 1, 10, 8, '2026-09-01 07:50:00', 'ATENDIDA', NULL, '2026-08-21 02:40:00', 'recepcion.piedecuesta', '2026-09-01 08:20:00', 'dquintero'),  -- id 4
    (5, 9, 5, 6, 3, '2026-09-01 07:50:00', 'NO_ASISTIO', NULL, '2026-08-27 05:25:00', 'recepcion.canaveral', '2026-09-01 08:20:00', 'recepcion.canaveral'),  -- id 5
    (10, 9, 5, 6, 2, '2026-09-01 08:30:00', 'ATENDIDA', NULL, '2026-08-25 06:25:00', 'recepcion.canaveral', '2026-09-01 08:50:00', 'acastillo'),  -- id 6
    (10, 5, 1, 7, 2, '2026-09-02 08:00:00', 'ATENDIDA', NULL, '2026-08-30 06:05:00', 'recepcion.giron', '2026-09-02 08:20:00', 'fardila'),  -- id 7
    (8, 8, 1, 1, 5, '2026-09-02 13:20:00', 'ATENDIDA', NULL, '2026-08-16 10:15:00', 'recepcion.cabecera', '2026-09-02 13:40:00', 'lgomez'),  -- id 8
    (1, 2, 5, 2, 1, '2026-09-02 13:40:00', 'ATENDIDA', NULL, '2026-08-22 08:25:00', 'recepcion.cabecera', '2026-09-02 14:10:00', 'jpabon'),  -- id 9
    (12, 8, 1, 1, 2, '2026-09-02 14:00:00', 'ATENDIDA', NULL, '2026-08-13 12:05:00', 'recepcion.cabecera', '2026-09-02 14:20:00', 'lgomez'),  -- id 10
    (1, 2, 5, 2, 2, '2026-09-02 14:20:00', 'NO_ASISTIO', NULL, '2026-08-18 08:25:00', 'recepcion.cabecera', '2026-09-02 14:50:00', 'recepcion.cabecera'),  -- id 11
    (6, 2, 3, 2, 1, '2026-09-02 15:20:00', 'ATENDIDA', NULL, '2026-08-27 10:15:00', 'recepcion.cabecera', '2026-09-02 15:50:00', 'jpabon'),  -- id 12
    (20, 1, 2, 5, 5, '2026-09-03 07:20:00', 'ATENDIDA', NULL, '2026-08-14 05:40:00', 'recepcion.canaveral', '2026-09-03 07:40:00', 'asalazar'),  -- id 13
    (1, 1, 6, 5, 1, '2026-09-03 07:40:00', 'ATENDIDA', NULL, '2026-08-29 07:05:00', 'recepcion.canaveral', '2026-09-03 08:10:00', 'asalazar'),  -- id 14
    (4, 12, 10, 8, 1, '2026-09-07 07:00:00', 'ATENDIDA', NULL, '2026-08-25 03:40:00', 'recepcion.giron', '2026-09-07 07:30:00', 'mserrano'),  -- id 15
    (10, 3, 1, 1, 1, '2026-09-07 07:40:00', 'ATENDIDA', NULL, '2026-08-20 01:50:00', 'recepcion.cabecera', '2026-09-07 08:10:00', 'crincon'),  -- id 16
    (13, 3, 1, 1, 1, '2026-09-07 08:50:00', 'NO_ASISTIO', NULL, '2026-09-02 08:15:00', 'recepcion.cabecera', '2026-09-07 09:20:00', 'recepcion.cabecera'),  -- id 17
    (10, 9, 5, 6, 1, '2026-09-08 07:40:00', 'ATENDIDA', NULL, '2026-08-30 03:50:00', 'recepcion.canaveral', '2026-09-08 08:10:00', 'acastillo'),  -- id 18
    (15, 3, 1, 1, 8, '2026-09-10 07:20:00', 'ATENDIDA', NULL, '2026-09-06 01:50:00', 'recepcion.cabecera', '2026-09-10 07:50:00', 'crincon'),  -- id 19
    (17, 3, 1, 1, 1, '2026-09-10 08:30:00', 'ATENDIDA', NULL, '2026-09-03 06:50:00', 'recepcion.cabecera', '2026-09-10 09:00:00', 'crincon'),  -- id 20
    (16, 3, 1, 1, 2, '2026-09-11 07:00:00', 'ATENDIDA', NULL, '2026-09-08 03:50:00', 'recepcion.cabecera', '2026-09-11 07:20:00', 'crincon'),  -- id 21
    (19, 3, 1, 1, 5, '2026-09-11 07:30:00', 'NO_ASISTIO', NULL, '2026-08-27 02:50:00', 'recepcion.cabecera', '2026-09-11 08:00:00', 'recepcion.cabecera'),  -- id 22
    (15, 3, 1, 1, 5, '2026-09-11 08:10:00', 'ATENDIDA', NULL, '2026-08-26 04:15:00', 'recepcion.cabecera', '2026-09-11 08:30:00', 'crincon'),  -- id 23
    (3, 1, 2, 2, 5, '2026-09-14 07:00:00', 'NO_ASISTIO', NULL, '2026-09-04 04:40:00', 'recepcion.cabecera', '2026-09-14 07:30:00', 'recepcion.cabecera'),  -- id 24
    (5, 5, 1, 7, 5, '2026-09-14 08:00:00', 'NO_ASISTIO', NULL, '2026-08-25 03:50:00', 'recepcion.giron', '2026-09-14 08:30:00', 'recepcion.giron'),  -- id 25
    (8, 5, 1, 7, 2, '2026-09-14 08:20:00', 'ATENDIDA', NULL, '2026-08-26 04:05:00', 'recepcion.giron', '2026-09-14 08:40:00', 'fardila'),  -- id 26
    (12, 10, 8, 6, 1, '2026-09-14 13:00:00', 'ATENDIDA', NULL, '2026-08-27 10:05:00', 'recepcion.canaveral', '2026-09-14 13:30:00', 'nortega'),  -- id 27
    (1, 10, 9, 6, 1, '2026-09-14 13:30:00', 'ATENDIDA', NULL, '2026-08-26 08:50:00', 'recepcion.canaveral', '2026-09-14 14:00:00', 'nortega'),  -- id 28
    (23, 1, 6, 2, 7, '2026-09-16 07:40:00', 'ATENDIDA', NULL, '2026-09-04 06:40:00', 'recepcion.cabecera', '2026-09-16 08:20:00', 'asalazar'),  -- id 29
    (18, 3, 1, 1, 5, '2026-09-16 08:00:00', 'ATENDIDA', NULL, '2026-09-02 08:50:00', 'recepcion.cabecera', '2026-09-16 08:20:00', 'crincon'),  -- id 30
    (12, 1, 2, 2, 2, '2026-09-16 09:00:00', 'ATENDIDA', NULL, '2026-09-07 07:15:00', 'recepcion.cabecera', '2026-09-16 09:20:00', 'asalazar'),  -- id 31
    (2, 6, 4, 5, 2, '2026-09-17 13:20:00', 'ATENDIDA', NULL, '2026-08-30 07:40:00', 'recepcion.canaveral', '2026-09-17 13:40:00', 'pmendez'),  -- id 32
    (22, 6, 4, 5, 6, '2026-09-17 13:40:00', 'ATENDIDA', NULL, '2026-09-10 11:40:00', 'recepcion.canaveral', '2026-09-17 14:10:00', 'pmendez'),  -- id 33
    (4, 8, 1, 1, 2, '2026-09-21 13:40:00', 'ATENDIDA', NULL, '2026-09-06 08:05:00', 'recepcion.cabecera', '2026-09-21 14:00:00', 'lgomez'),  -- id 34
    (11, 8, 1, 1, 4, '2026-09-21 14:40:00', 'ATENDIDA', NULL, '2026-09-04 10:40:00', 'recepcion.cabecera', '2026-09-21 15:00:00', 'lgomez'),  -- id 35
    (12, 2, 5, 8, 3, '2026-09-22 07:20:00', 'ATENDIDA', NULL, '2026-09-05 02:25:00', 'recepcion.giron', '2026-09-22 08:00:00', 'jpabon'),  -- id 36
    (10, 11, 6, 2, 7, '2026-09-22 08:00:00', 'ATENDIDA', NULL, '2026-09-18 06:50:00', 'recepcion.cabecera', '2026-09-22 08:40:00', 'rduarte'),  -- id 37
    (20, 11, 6, 2, 1, '2026-09-22 09:00:00', 'NO_ASISTIO', NULL, '2026-09-18 04:50:00', 'recepcion.cabecera', '2026-09-22 09:30:00', 'recepcion.cabecera'),  -- id 38
    (22, 6, 4, 5, 6, '2026-09-23 13:00:00', 'ATENDIDA', NULL, '2026-09-13 08:25:00', 'recepcion.canaveral', '2026-09-23 13:30:00', 'pmendez'),  -- id 39
    (18, 10, 8, 6, 2, '2026-09-23 13:20:00', 'NO_ASISTIO', NULL, '2026-09-09 10:15:00', 'recepcion.canaveral', '2026-09-23 13:50:00', 'recepcion.canaveral');  -- id 40

INSERT INTO appointments (patient_id, doctor_id, specialty_id, office_id, appointment_type_id, start_at, status, cancellation_reason_id, created_at, created_by, status_changed_at, updated_by) VALUES
    (1, 8, 1, 1, 8, '2026-09-23 13:40:00', 'ATENDIDA', NULL, '2026-09-15 13:40:00', 'recepcion.cabecera', '2026-09-23 14:10:00', 'lgomez'),  -- id 41
    (4, 6, 4, 5, 2, '2026-09-23 13:50:00', 'ATENDIDA', NULL, '2026-09-03 11:05:00', 'recepcion.canaveral', '2026-09-23 14:10:00', 'pmendez'),  -- id 42
    (22, 6, 4, 5, 6, '2026-09-23 14:10:00', 'ATENDIDA', NULL, '2026-09-18 12:40:00', 'recepcion.canaveral', '2026-09-23 14:40:00', 'pmendez'),  -- id 43
    (5, 9, 5, 6, 3, '2026-09-24 07:20:00', 'ATENDIDA', NULL, '2026-09-07 01:05:00', 'recepcion.canaveral', '2026-09-24 08:00:00', 'acastillo'),  -- id 44
    (1, 1, 6, 5, 7, '2026-09-24 07:40:00', 'ATENDIDA', NULL, '2026-09-20 04:50:00', 'recepcion.canaveral', '2026-09-24 08:20:00', 'asalazar'),  -- id 45
    (4, 11, 6, 2, 1, '2026-09-24 07:40:00', 'ATENDIDA', NULL, '2026-09-04 07:05:00', 'recepcion.cabecera', '2026-09-24 08:10:00', 'rduarte'),  -- id 46
    (1, 11, 6, 2, 7, '2026-09-24 08:20:00', 'ATENDIDA', NULL, '2026-09-06 04:25:00', 'recepcion.cabecera', '2026-09-24 09:00:00', 'rduarte'),  -- id 47
    (10, 1, 6, 5, 2, '2026-09-24 08:30:00', 'ATENDIDA', NULL, '2026-09-17 02:25:00', 'recepcion.canaveral', '2026-09-24 08:50:00', 'asalazar'),  -- id 48
    (3, 9, 5, 6, 3, '2026-09-24 08:40:00', 'ATENDIDA', NULL, '2026-09-13 03:50:00', 'recepcion.canaveral', '2026-09-24 09:20:00', 'acastillo'),  -- id 49
    (14, 1, 2, 5, 1, '2026-09-24 08:50:00', 'ATENDIDA', NULL, '2026-09-11 08:50:00', 'recepcion.canaveral', '2026-09-24 09:20:00', 'asalazar'),  -- id 50
    (22, 6, 4, 5, 1, '2026-09-24 13:00:00', 'ATENDIDA', NULL, '2026-09-04 10:05:00', 'recepcion.canaveral', '2026-09-24 13:30:00', 'pmendez'),  -- id 51
    (16, 7, 7, 3, 1, '2026-09-24 13:40:00', 'NO_ASISTIO', NULL, '2026-09-18 09:25:00', 'recepcion.cabecera', '2026-09-24 14:10:00', 'recepcion.cabecera'),  -- id 52
    (22, 6, 4, 5, 6, '2026-09-24 14:10:00', 'ATENDIDA', NULL, '2026-09-15 09:50:00', 'recepcion.canaveral', '2026-09-24 14:40:00', 'pmendez'),  -- id 53
    (3, 5, 1, 7, 2, '2026-09-25 07:20:00', 'ATENDIDA', NULL, '2026-09-09 05:15:00', 'recepcion.giron', '2026-09-25 07:40:00', 'fardila'),  -- id 54
    (5, 2, 5, 2, 1, '2026-09-28 13:40:00', 'ATENDIDA', NULL, '2026-09-20 10:15:00', 'recepcion.cabecera', '2026-09-28 14:10:00', 'jpabon'),  -- id 55
    (12, 8, 1, 1, 8, '2026-09-29 13:20:00', 'NO_ASISTIO', NULL, '2026-09-21 08:50:00', 'recepcion.cabecera', '2026-09-29 13:50:00', 'recepcion.cabecera'),  -- id 56
    (5, 8, 1, 1, 1, '2026-09-29 13:50:00', 'ATENDIDA', NULL, '2026-09-17 09:25:00', 'recepcion.cabecera', '2026-09-29 14:20:00', 'lgomez'),  -- id 57
    (4, 8, 1, 1, 1, '2026-09-29 15:00:00', 'ATENDIDA', NULL, '2026-09-14 10:15:00', 'recepcion.cabecera', '2026-09-29 15:30:00', 'lgomez'),  -- id 58
    (27, 7, 7, 11, 10, '2026-09-30 07:20:00', 'CANCELADA', 1, '2026-09-20 03:40:00', 'recepcion.piedecuesta', '2026-09-29 13:32:00', 'recepcion.piedecuesta'),  -- id 59
    (6, 2, 3, 2, 2, '2026-09-30 13:20:00', 'ATENDIDA', NULL, '2026-09-23 10:50:00', 'recepcion.cabecera', '2026-09-30 13:40:00', 'jpabon'),  -- id 60
    (4, 2, 5, 8, 1, '2026-10-01 07:00:00', 'ATENDIDA', NULL, '2026-09-27 04:50:00', 'recepcion.giron', '2026-10-01 07:30:00', 'jpabon'),  -- id 61
    (14, 9, 5, 6, 3, '2026-10-01 07:00:00', 'ATENDIDA', NULL, '2026-09-26 01:25:00', 'recepcion.canaveral', '2026-10-01 07:40:00', 'acastillo'),  -- id 62
    (10, 11, 6, 2, 9, '2026-10-01 07:00:00', 'NO_ASISTIO', NULL, '2026-09-18 01:40:00', 'recepcion.cabecera', '2026-10-01 07:30:00', 'recepcion.cabecera'),  -- id 63
    (13, 2, 3, 8, 2, '2026-10-01 07:30:00', 'ATENDIDA', NULL, '2026-09-25 03:50:00', 'recepcion.giron', '2026-10-01 07:50:00', 'jpabon'),  -- id 64
    (15, 11, 6, 2, 9, '2026-10-01 08:00:00', 'ATENDIDA', NULL, '2026-09-17 03:50:00', 'recepcion.cabecera', '2026-10-01 08:20:00', 'rduarte'),  -- id 65
    (4, 10, 9, 6, 2, '2026-10-02 13:40:00', 'ATENDIDA', NULL, '2026-09-17 11:40:00', 'recepcion.canaveral', '2026-10-02 14:00:00', 'nortega'),  -- id 66
    (15, 10, 9, 6, 1, '2026-10-02 14:20:00', 'ATENDIDA', NULL, '2026-09-19 13:15:00', 'recepcion.canaveral', '2026-10-02 14:50:00', 'nortega'),  -- id 67
    (14, 10, 9, 6, 2, '2026-10-02 14:50:00', 'ATENDIDA', NULL, '2026-09-14 08:25:00', 'recepcion.canaveral', '2026-10-02 15:10:00', 'nortega'),  -- id 68
    (5, 9, 5, 6, 2, '2026-10-05 07:00:00', 'ATENDIDA', NULL, '2026-09-25 04:50:00', 'recepcion.canaveral', '2026-10-05 07:20:00', 'acastillo'),  -- id 69
    (1, 9, 5, 6, 1, '2026-10-05 07:20:00', 'ATENDIDA', NULL, '2026-09-21 05:15:00', 'recepcion.canaveral', '2026-10-05 07:50:00', 'acastillo'),  -- id 70
    (1, 1, 6, 2, 7, '2026-10-05 08:00:00', 'ATENDIDA', NULL, '2026-09-27 03:25:00', 'recepcion.cabecera', '2026-10-05 08:40:00', 'asalazar'),  -- id 71
    (14, 11, 6, 2, 9, '2026-10-06 07:00:00', 'ATENDIDA', NULL, '2026-09-23 05:15:00', 'recepcion.cabecera', '2026-10-06 07:20:00', 'rduarte'),  -- id 72
    (4, 11, 6, 2, 9, '2026-10-06 07:20:00', 'ATENDIDA', NULL, '2026-10-02 06:05:00', 'recepcion.cabecera', '2026-10-06 07:40:00', 'rduarte'),  -- id 73
    (12, 8, 1, 1, 8, '2026-10-06 13:40:00', 'ATENDIDA', NULL, '2026-09-26 07:40:00', 'recepcion.cabecera', '2026-10-06 14:10:00', 'lgomez'),  -- id 74
    (11, 7, 7, 11, 1, '2026-10-07 07:00:00', 'ATENDIDA', NULL, '2026-09-19 07:25:00', 'recepcion.piedecuesta', '2026-10-07 07:30:00', 'svillamizar'),  -- id 75
    (1, 3, 1, 1, 8, '2026-10-07 07:20:00', 'CANCELADA', 5, '2026-09-26 02:40:00', 'recepcion.cabecera', '2026-10-06 08:54:00', 'recepcion.cabecera'),  -- id 76
    (1, 3, 1, 1, 2, '2026-10-07 08:30:00', 'ATENDIDA', NULL, '2026-09-28 02:25:00', 'recepcion.cabecera', '2026-10-07 08:50:00', 'crincon'),  -- id 77
    (26, 11, 6, 2, 9, '2026-10-08 07:20:00', 'ATENDIDA', NULL, '2026-09-30 03:15:00', 'recepcion.cabecera', '2026-10-08 07:40:00', 'rduarte'),  -- id 78
    (18, 9, 5, 6, 2, '2026-10-08 08:00:00', 'ATENDIDA', NULL, '2026-10-04 02:25:00', 'recepcion.canaveral', '2026-10-08 08:20:00', 'acastillo'),  -- id 79
    (28, 8, 1, 1, 8, '2026-10-08 14:00:00', 'ATENDIDA', NULL, '2026-09-19 13:40:00', 'recepcion.cabecera', '2026-10-08 14:30:00', 'lgomez');  -- id 80

INSERT INTO appointments (patient_id, doctor_id, specialty_id, office_id, appointment_type_id, start_at, status, cancellation_reason_id, created_at, created_by, status_changed_at, updated_by) VALUES
    (5, 7, 7, 11, 1, '2026-10-09 07:20:00', 'ATENDIDA', NULL, '2026-10-05 04:25:00', 'recepcion.piedecuesta', '2026-10-09 07:50:00', 'svillamizar'),  -- id 81
    (11, 7, 7, 11, 1, '2026-10-09 08:00:00', 'CANCELADA', 2, '2026-10-01 08:50:00', 'recepcion.piedecuesta', '2026-10-06 11:52:00', 'recepcion.piedecuesta'),  -- id 82
    (19, 4, 1, 4, 5, '2026-10-12 07:00:00', 'ATENDIDA', NULL, '2026-10-01 03:50:00', 'recepcion.canaveral', '2026-10-12 07:20:00', 'dquintero'),  -- id 83
    (22, 6, 4, 5, 6, '2026-10-13 13:20:00', 'ATENDIDA', NULL, '2026-09-28 09:25:00', 'recepcion.canaveral', '2026-10-13 13:50:00', 'pmendez'),  -- id 84
    (12, 6, 4, 5, 1, '2026-10-13 14:00:00', 'ATENDIDA', NULL, '2026-10-01 12:50:00', 'recepcion.canaveral', '2026-10-13 14:30:00', 'pmendez'),  -- id 85
    (5, 7, 7, 3, 10, '2026-10-13 14:00:00', 'ATENDIDA', NULL, '2026-09-30 13:40:00', 'recepcion.cabecera', '2026-10-13 14:40:00', 'svillamizar'),  -- id 86
    (22, 6, 4, 5, 6, '2026-10-13 14:50:00', 'ATENDIDA', NULL, '2026-10-07 14:05:00', 'recepcion.canaveral', '2026-10-13 15:20:00', 'pmendez'),  -- id 87
    (20, 3, 1, 1, 2, '2026-10-14 07:00:00', 'ATENDIDA', NULL, '2026-10-07 07:05:00', 'recepcion.cabecera', '2026-10-14 07:20:00', 'crincon'),  -- id 88
    (1, 3, 1, 1, 4, '2026-10-14 07:40:00', 'ATENDIDA', NULL, '2026-09-29 07:40:00', 'recepcion.cabecera', '2026-10-14 08:00:00', 'crincon'),  -- id 89
    (29, 9, 5, 6, 1, '2026-10-14 08:00:00', 'NO_ASISTIO', NULL, '2026-09-25 06:15:00', 'recepcion.canaveral', '2026-10-14 08:30:00', 'recepcion.canaveral'),  -- id 90
    (1, 9, 5, 6, 2, '2026-10-15 07:00:00', 'ATENDIDA', NULL, '2026-10-07 02:25:00', 'recepcion.canaveral', '2026-10-15 07:20:00', 'acastillo'),  -- id 91
    (18, 9, 5, 6, 1, '2026-10-15 07:30:00', 'ATENDIDA', NULL, '2026-09-25 05:05:00', 'recepcion.canaveral', '2026-10-15 08:00:00', 'acastillo'),  -- id 92
    (9, 8, 1, 1, 1, '2026-10-15 13:00:00', 'ATENDIDA', NULL, '2026-10-10 13:40:00', 'recepcion.cabecera', '2026-10-15 13:30:00', 'lgomez'),  -- id 93
    (12, 8, 1, 1, 1, '2026-10-15 13:50:00', 'ATENDIDA', NULL, '2026-10-01 12:40:00', 'recepcion.cabecera', '2026-10-15 14:20:00', 'lgomez'),  -- id 94
    (29, 9, 5, 6, 1, '2026-10-16 07:20:00', 'ATENDIDA', NULL, '2026-10-02 07:50:00', 'recepcion.canaveral', '2026-10-16 07:50:00', 'acastillo'),  -- id 95
    (3, 8, 1, 1, 2, '2026-10-16 13:20:00', 'ATENDIDA', NULL, '2026-09-30 13:05:00', 'recepcion.cabecera', '2026-10-16 13:40:00', 'lgomez'),  -- id 96
    (1, 1, 2, 2, 1, '2026-10-19 07:20:00', 'CANCELADA', 2, '2026-10-15 02:05:00', 'recepcion.cabecera', '2026-10-18 11:20:00', 'recepcion.cabecera'),  -- id 97
    (8, 8, 1, 1, 2, '2026-10-19 13:00:00', 'CANCELADA', 7, '2026-09-29 09:15:00', 'recepcion.cabecera', '2026-10-16 15:07:00', 'recepcion.cabecera'),  -- id 98
    (10, 8, 1, 1, 8, '2026-10-19 13:40:00', 'ATENDIDA', NULL, '2026-10-10 07:50:00', 'recepcion.cabecera', '2026-10-19 14:10:00', 'lgomez'),  -- id 99
    (20, 9, 5, 6, 2, '2026-10-20 07:00:00', 'ATENDIDA', NULL, '2026-10-14 04:50:00', 'recepcion.canaveral', '2026-10-20 07:20:00', 'acastillo'),  -- id 100
    (10, 4, 1, 10, 4, '2026-10-20 07:20:00', 'ATENDIDA', NULL, '2026-10-08 07:15:00', 'recepcion.piedecuesta', '2026-10-20 07:40:00', 'dquintero'),  -- id 101
    (26, 9, 5, 6, 3, '2026-10-20 07:30:00', 'CANCELADA', 7, '2026-10-09 01:50:00', 'recepcion.canaveral', '2026-10-19 10:41:00', 'recepcion.canaveral'),  -- id 102
    (23, 1, 6, 5, 7, '2026-10-20 07:40:00', 'ATENDIDA', NULL, '2026-10-07 07:15:00', 'recepcion.canaveral', '2026-10-20 08:20:00', 'asalazar'),  -- id 103
    (1, 4, 1, 10, 1, '2026-10-20 07:40:00', 'ATENDIDA', NULL, '2026-10-08 05:15:00', 'recepcion.piedecuesta', '2026-10-20 08:10:00', 'dquintero'),  -- id 104
    (20, 9, 5, 6, 2, '2026-10-20 08:10:00', 'ATENDIDA', NULL, '2026-10-08 07:50:00', 'recepcion.canaveral', '2026-10-20 08:30:00', 'acastillo'),  -- id 105
    (12, 1, 6, 5, 9, '2026-10-20 08:40:00', 'ATENDIDA', NULL, '2026-10-14 05:25:00', 'recepcion.canaveral', '2026-10-20 09:00:00', 'asalazar'),  -- id 106
    (2, 5, 1, 10, 4, '2026-10-20 13:00:00', 'ATENDIDA', NULL, '2026-10-11 09:40:00', 'recepcion.piedecuesta', '2026-10-20 13:20:00', 'fardila'),  -- id 107
    (15, 5, 1, 10, 8, '2026-10-20 13:30:00', 'ATENDIDA', NULL, '2026-10-11 11:15:00', 'recepcion.piedecuesta', '2026-10-20 14:00:00', 'fardila'),  -- id 108
    (1, 5, 1, 10, 5, '2026-10-20 14:00:00', 'ATENDIDA', NULL, '2026-10-03 10:40:00', 'recepcion.piedecuesta', '2026-10-20 14:20:00', 'fardila'),  -- id 109
    (16, 9, 5, 6, 1, '2026-10-21 07:20:00', 'CANCELADA', 1, '2026-10-12 07:40:00', 'recepcion.canaveral', '2026-10-20 12:56:00', 'recepcion.canaveral'),  -- id 110
    (4, 5, 1, 7, 8, '2026-10-21 08:00:00', 'ATENDIDA', NULL, '2026-10-14 06:40:00', 'recepcion.giron', '2026-10-21 08:30:00', 'fardila'),  -- id 111
    (29, 5, 1, 7, 5, '2026-10-21 08:50:00', 'ATENDIDA', NULL, '2026-10-12 06:25:00', 'recepcion.giron', '2026-10-21 09:10:00', 'fardila'),  -- id 112
    (23, 5, 1, 7, 5, '2026-10-21 09:10:00', 'ATENDIDA', NULL, '2026-10-10 03:25:00', 'recepcion.giron', '2026-10-21 09:30:00', 'fardila'),  -- id 113
    (9, 8, 1, 1, 1, '2026-10-21 14:00:00', 'ATENDIDA', NULL, '2026-10-17 12:50:00', 'recepcion.cabecera', '2026-10-21 14:30:00', 'lgomez'),  -- id 114
    (10, 8, 1, 1, 4, '2026-10-21 14:40:00', 'ATENDIDA', NULL, '2026-10-14 09:50:00', 'recepcion.cabecera', '2026-10-21 15:00:00', 'lgomez'),  -- id 115
    (25, 8, 1, 1, 8, '2026-10-21 15:40:00', 'ATENDIDA', NULL, '2026-10-10 10:05:00', 'recepcion.cabecera', '2026-10-21 16:10:00', 'lgomez'),  -- id 116
    (14, 5, 1, 10, 2, '2026-10-22 13:00:00', 'ATENDIDA', NULL, '2026-10-18 08:05:00', 'recepcion.piedecuesta', '2026-10-22 13:20:00', 'fardila'),  -- id 117
    (19, 5, 1, 10, 5, '2026-10-22 13:20:00', 'ATENDIDA', NULL, '2026-10-11 10:40:00', 'recepcion.piedecuesta', '2026-10-22 13:40:00', 'fardila'),  -- id 118
    (19, 5, 1, 10, 8, '2026-10-22 13:40:00', 'ATENDIDA', NULL, '2026-10-08 11:25:00', 'recepcion.piedecuesta', '2026-10-22 14:10:00', 'fardila'),  -- id 119
    (28, 9, 5, 6, 1, '2026-10-23 07:20:00', 'ATENDIDA', NULL, '2026-10-06 01:25:00', 'recepcion.canaveral', '2026-10-23 07:50:00', 'acastillo');  -- id 120

INSERT INTO appointments (patient_id, doctor_id, specialty_id, office_id, appointment_type_id, start_at, status, cancellation_reason_id, created_at, created_by, status_changed_at, updated_by) VALUES
    (27, 4, 1, 4, 2, '2026-10-23 07:40:00', 'ATENDIDA', NULL, '2026-10-04 06:25:00', 'recepcion.canaveral', '2026-10-23 08:00:00', 'dquintero'),  -- id 121
    (28, 9, 5, 6, 1, '2026-10-23 08:00:00', 'NO_ASISTIO', NULL, '2026-10-18 06:40:00', 'recepcion.canaveral', '2026-10-23 08:30:00', 'recepcion.canaveral'),  -- id 122
    (12, 4, 1, 4, 2, '2026-10-23 08:10:00', 'ATENDIDA', NULL, '2026-10-08 02:25:00', 'recepcion.canaveral', '2026-10-23 08:30:00', 'dquintero'),  -- id 123
    (20, 4, 1, 4, 1, '2026-10-23 09:10:00', 'ATENDIDA', NULL, '2026-10-05 08:05:00', 'recepcion.canaveral', '2026-10-23 09:40:00', 'dquintero'),  -- id 124
    (17, 10, 9, 6, 2, '2026-10-23 14:00:00', 'ATENDIDA', NULL, '2026-10-08 11:50:00', 'recepcion.canaveral', '2026-10-23 14:20:00', 'nortega'),  -- id 125
    (1, 10, 8, 6, 2, '2026-10-23 14:20:00', 'ATENDIDA', NULL, '2026-10-14 10:50:00', 'recepcion.canaveral', '2026-10-23 14:40:00', 'nortega'),  -- id 126
    (15, 5, 1, 7, 4, '2026-10-26 07:00:00', 'ATENDIDA', NULL, '2026-10-06 07:40:00', 'recepcion.giron', '2026-10-26 07:20:00', 'fardila'),  -- id 127
    (13, 8, 1, 1, 2, '2026-10-26 13:20:00', 'ATENDIDA', NULL, '2026-10-12 09:25:00', 'recepcion.cabecera', '2026-10-26 13:40:00', 'lgomez'),  -- id 128
    (16, 8, 1, 1, 2, '2026-10-26 14:20:00', 'NO_ASISTIO', NULL, '2026-10-13 10:05:00', 'recepcion.cabecera', '2026-10-26 14:50:00', 'recepcion.cabecera'),  -- id 129
    (11, 9, 5, 6, 1, '2026-10-27 07:20:00', 'ATENDIDA', NULL, '2026-10-21 01:15:00', 'recepcion.canaveral', '2026-10-27 07:50:00', 'acastillo'),  -- id 130
    (29, 4, 1, 10, 4, '2026-10-27 07:40:00', 'NO_ASISTIO', NULL, '2026-10-13 07:05:00', 'recepcion.piedecuesta', '2026-10-27 08:10:00', 'recepcion.piedecuesta'),  -- id 131
    (10, 4, 1, 10, 1, '2026-10-27 08:00:00', 'ATENDIDA', NULL, '2026-10-22 05:40:00', 'recepcion.piedecuesta', '2026-10-27 08:30:00', 'dquintero'),  -- id 132
    (7, 11, 6, 2, 9, '2026-10-27 08:00:00', 'ATENDIDA', NULL, '2026-10-10 05:25:00', 'recepcion.cabecera', '2026-10-27 08:20:00', 'rduarte'),  -- id 133
    (26, 5, 1, 10, 8, '2026-10-27 14:00:00', 'ATENDIDA', NULL, '2026-10-16 08:15:00', 'recepcion.piedecuesta', '2026-10-27 14:30:00', 'fardila'),  -- id 134
    (15, 5, 1, 10, 8, '2026-10-27 14:30:00', 'ATENDIDA', NULL, '2026-10-09 13:05:00', 'recepcion.piedecuesta', '2026-10-27 15:00:00', 'fardila'),  -- id 135
    (8, 5, 1, 10, 2, '2026-10-27 15:00:00', 'ATENDIDA', NULL, '2026-10-15 14:25:00', 'recepcion.piedecuesta', '2026-10-27 15:20:00', 'fardila'),  -- id 136
    (5, 8, 1, 1, 1, '2026-10-28 14:00:00', 'ATENDIDA', NULL, '2026-10-18 12:40:00', 'recepcion.cabecera', '2026-10-28 14:30:00', 'lgomez'),  -- id 137
    (18, 8, 1, 1, 8, '2026-10-28 14:30:00', 'ATENDIDA', NULL, '2026-10-21 13:50:00', 'recepcion.cabecera', '2026-10-28 15:00:00', 'lgomez'),  -- id 138
    (19, 5, 1, 10, 5, '2026-10-29 13:00:00', 'ATENDIDA', NULL, '2026-10-20 07:50:00', 'recepcion.piedecuesta', '2026-10-29 13:20:00', 'fardila'),  -- id 139
    (12, 8, 1, 1, 8, '2026-10-29 13:20:00', 'CANCELADA', 9, '2026-10-17 12:05:00', 'recepcion.cabecera', '2026-10-28 09:10:00', 'recepcion.cabecera'),  -- id 140
    (15, 8, 1, 1, 2, '2026-10-29 14:30:00', 'NO_ASISTIO', NULL, '2026-10-25 14:40:00', 'recepcion.cabecera', '2026-10-29 15:00:00', 'recepcion.cabecera'),  -- id 141
    (20, 8, 1, 1, 4, '2026-10-29 15:30:00', 'ATENDIDA', NULL, '2026-10-14 09:50:00', 'recepcion.cabecera', '2026-10-29 15:50:00', 'lgomez'),  -- id 142
    (25, 5, 1, 7, 2, '2026-10-30 07:40:00', 'ATENDIDA', NULL, '2026-10-25 05:05:00', 'recepcion.giron', '2026-10-30 08:00:00', 'fardila'),  -- id 143
    (1, 5, 1, 7, 4, '2026-10-30 08:20:00', 'ATENDIDA', NULL, '2026-10-10 08:50:00', 'recepcion.giron', '2026-10-30 08:40:00', 'fardila'),  -- id 144
    (5, 3, 1, 1, 8, '2026-11-02 07:00:00', 'ATENDIDA', NULL, '2026-10-21 03:50:00', 'recepcion.cabecera', '2026-11-02 07:30:00', 'crincon'),  -- id 145
    (18, 9, 5, 6, 1, '2026-11-02 07:20:00', 'ATENDIDA', NULL, '2026-10-29 03:15:00', 'recepcion.canaveral', '2026-11-02 07:50:00', 'acastillo'),  -- id 146
    (26, 3, 1, 1, 2, '2026-11-02 07:40:00', 'ATENDIDA', NULL, '2026-10-28 07:40:00', 'recepcion.cabecera', '2026-11-02 08:00:00', 'crincon'),  -- id 147
    (2, 4, 1, 4, 2, '2026-11-02 07:40:00', 'ATENDIDA', NULL, '2026-10-24 07:15:00', 'recepcion.canaveral', '2026-11-02 08:00:00', 'dquintero'),  -- id 148
    (3, 5, 1, 7, 5, '2026-11-02 07:40:00', 'ATENDIDA', NULL, '2026-10-16 01:25:00', 'recepcion.giron', '2026-11-02 08:00:00', 'fardila'),  -- id 149
    (7, 9, 5, 6, 3, '2026-11-02 07:50:00', 'ATENDIDA', NULL, '2026-10-29 07:05:00', 'recepcion.canaveral', '2026-11-02 08:30:00', 'acastillo'),  -- id 150
    (29, 3, 1, 1, 8, '2026-11-02 08:00:00', 'ATENDIDA', NULL, '2026-10-14 05:50:00', 'recepcion.cabecera', '2026-11-02 08:30:00', 'crincon'),  -- id 151
    (27, 7, 7, 11, 1, '2026-11-02 08:00:00', 'ATENDIDA', NULL, '2026-10-29 06:40:00', 'recepcion.piedecuesta', '2026-11-02 08:30:00', 'svillamizar'),  -- id 152
    (11, 7, 7, 11, 10, '2026-11-02 09:10:00', 'ATENDIDA', NULL, '2026-10-14 04:40:00', 'recepcion.piedecuesta', '2026-11-02 09:50:00', 'svillamizar'),  -- id 153
    (12, 10, 9, 6, 2, '2026-11-02 13:00:00', 'ATENDIDA', NULL, '2026-10-30 07:15:00', 'recepcion.canaveral', '2026-11-02 13:20:00', 'nortega'),  -- id 154
    (17, 10, 9, 6, 2, '2026-11-02 13:40:00', 'ATENDIDA', NULL, '2026-10-25 10:05:00', 'recepcion.canaveral', '2026-11-02 14:00:00', 'nortega'),  -- id 155
    (22, 6, 4, 5, 6, '2026-11-02 14:00:00', 'ATENDIDA', NULL, '2026-10-24 11:25:00', 'recepcion.canaveral', '2026-11-02 14:30:00', 'pmendez'),  -- id 156
    (1, 11, 6, 2, 7, '2026-11-03 07:00:00', 'NO_ASISTIO', NULL, '2026-10-27 01:40:00', 'recepcion.cabecera', '2026-11-03 07:30:00', 'recepcion.cabecera'),  -- id 157
    (14, 11, 6, 2, 7, '2026-11-03 08:00:00', 'ATENDIDA', NULL, '2026-10-27 06:15:00', 'recepcion.cabecera', '2026-11-03 08:40:00', 'rduarte'),  -- id 158
    (14, 11, 6, 2, 7, '2026-11-03 08:40:00', 'ATENDIDA', NULL, '2026-10-26 03:05:00', 'recepcion.cabecera', '2026-11-03 09:20:00', 'rduarte'),  -- id 159
    (12, 8, 1, 1, 5, '2026-11-03 13:00:00', 'NO_ASISTIO', NULL, '2026-10-27 13:50:00', 'recepcion.cabecera', '2026-11-03 13:30:00', 'recepcion.cabecera');  -- id 160

INSERT INTO appointments (patient_id, doctor_id, specialty_id, office_id, appointment_type_id, start_at, status, cancellation_reason_id, created_at, created_by, status_changed_at, updated_by) VALUES
    (21, 5, 1, 7, 5, '2026-11-04 07:20:00', 'ATENDIDA', NULL, '2026-10-31 03:15:00', 'recepcion.giron', '2026-11-04 07:40:00', 'fardila'),  -- id 161
    (28, 5, 1, 7, 4, '2026-11-04 07:40:00', 'NO_ASISTIO', NULL, '2026-10-23 04:40:00', 'recepcion.giron', '2026-11-04 08:10:00', 'recepcion.giron'),  -- id 162
    (22, 6, 4, 5, 6, '2026-11-04 13:00:00', 'ATENDIDA', NULL, '2026-10-26 07:40:00', 'recepcion.canaveral', '2026-11-04 13:30:00', 'pmendez'),  -- id 163
    (11, 8, 1, 1, 2, '2026-11-04 13:40:00', 'ATENDIDA', NULL, '2026-10-26 13:40:00', 'recepcion.cabecera', '2026-11-04 14:00:00', 'lgomez'),  -- id 164
    (28, 8, 1, 1, 5, '2026-11-04 14:10:00', 'ATENDIDA', NULL, '2026-10-24 09:15:00', 'recepcion.cabecera', '2026-11-04 14:30:00', 'lgomez'),  -- id 165
    (27, 8, 1, 1, 2, '2026-11-04 14:30:00', 'ATENDIDA', NULL, '2026-10-17 08:50:00', 'recepcion.cabecera', '2026-11-04 14:50:00', 'lgomez'),  -- id 166
    (17, 3, 1, 1, 8, '2026-11-05 07:20:00', 'CANCELADA', 4, '2026-10-19 05:50:00', 'recepcion.cabecera', '2026-11-02 12:40:00', 'recepcion.cabecera'),  -- id 167
    (1, 2, 5, 8, 2, '2026-11-05 07:40:00', 'ATENDIDA', NULL, '2026-11-02 02:25:00', 'recepcion.giron', '2026-11-05 08:00:00', 'jpabon'),  -- id 168
    (2, 3, 1, 1, 4, '2026-11-05 07:50:00', 'NO_ASISTIO', NULL, '2026-10-19 04:15:00', 'recepcion.cabecera', '2026-11-05 08:20:00', 'recepcion.cabecera'),  -- id 169
    (21, 2, 3, 8, 2, '2026-11-05 08:00:00', 'ATENDIDA', NULL, '2026-11-02 04:15:00', 'recepcion.giron', '2026-11-05 08:20:00', 'jpabon'),  -- id 170
    (20, 4, 1, 10, 4, '2026-11-05 08:00:00', 'NO_ASISTIO', NULL, '2026-10-30 08:25:00', 'recepcion.piedecuesta', '2026-11-05 08:30:00', 'recepcion.piedecuesta'),  -- id 171
    (17, 4, 1, 10, 4, '2026-11-05 08:30:00', 'ATENDIDA', NULL, '2026-10-26 02:50:00', 'recepcion.piedecuesta', '2026-11-05 08:50:00', 'dquintero'),  -- id 172
    (29, 3, 1, 1, 8, '2026-11-06 07:00:00', 'CANCELADA', 3, '2026-10-30 01:50:00', 'recepcion.cabecera', '2026-11-04 13:51:00', 'recepcion.cabecera'),  -- id 173
    (1, 8, 1, 1, 5, '2026-11-06 13:00:00', 'CANCELADA', 8, '2026-10-17 08:15:00', 'recepcion.cabecera', '2026-11-03 12:27:00', 'recepcion.cabecera'),  -- id 174
    (6, 8, 1, 1, 1, '2026-11-06 13:20:00', 'ATENDIDA', NULL, '2026-11-01 08:25:00', 'recepcion.cabecera', '2026-11-06 13:50:00', 'lgomez'),  -- id 175
    (30, 8, 1, 1, 5, '2026-11-06 13:50:00', 'ATENDIDA', NULL, '2026-10-23 10:50:00', 'recepcion.cabecera', '2026-11-06 14:10:00', 'lgomez'),  -- id 176
    (1, 1, 2, 2, 2, '2026-11-09 07:20:00', 'NO_ASISTIO', NULL, '2026-10-26 06:40:00', 'recepcion.cabecera', '2026-11-09 07:50:00', 'recepcion.cabecera'),  -- id 177
    (19, 7, 7, 11, 10, '2026-11-09 07:20:00', 'ATENDIDA', NULL, '2026-10-31 02:50:00', 'recepcion.piedecuesta', '2026-11-09 08:00:00', 'svillamizar'),  -- id 178
    (23, 1, 6, 2, 2, '2026-11-09 07:40:00', 'ATENDIDA', NULL, '2026-10-31 05:25:00', 'recepcion.cabecera', '2026-11-09 08:00:00', 'asalazar'),  -- id 179
    (3, 3, 1, 1, 2, '2026-11-09 07:40:00', 'ATENDIDA', NULL, '2026-11-05 03:40:00', 'recepcion.cabecera', '2026-11-09 08:00:00', 'crincon'),  -- id 180
    (15, 4, 1, 4, 2, '2026-11-09 07:40:00', 'ATENDIDA', NULL, '2026-11-04 07:05:00', 'recepcion.canaveral', '2026-11-09 08:00:00', 'dquintero'),  -- id 181
    (14, 1, 6, 2, 1, '2026-11-09 08:00:00', 'ATENDIDA', NULL, '2026-10-28 06:15:00', 'recepcion.cabecera', '2026-11-09 08:30:00', 'asalazar'),  -- id 182
    (3, 3, 1, 1, 4, '2026-11-09 08:40:00', 'ATENDIDA', NULL, '2026-11-06 07:15:00', 'recepcion.cabecera', '2026-11-09 09:00:00', 'crincon'),  -- id 183
    (5, 4, 1, 4, 2, '2026-11-09 08:40:00', 'ATENDIDA', NULL, '2026-11-03 03:15:00', 'recepcion.canaveral', '2026-11-09 09:00:00', 'dquintero'),  -- id 184
    (26, 4, 1, 4, 2, '2026-11-09 09:00:00', 'CANCELADA', 7, '2026-10-21 03:05:00', 'recepcion.canaveral', '2026-11-06 15:16:00', 'recepcion.canaveral'),  -- id 185
    (10, 3, 1, 1, 5, '2026-11-09 09:20:00', 'ATENDIDA', NULL, '2026-10-29 08:15:00', 'recepcion.cabecera', '2026-11-09 09:40:00', 'crincon'),  -- id 186
    (15, 8, 1, 1, 5, '2026-11-09 13:40:00', 'NO_ASISTIO', NULL, '2026-10-25 11:50:00', 'recepcion.cabecera', '2026-11-09 14:10:00', 'recepcion.cabecera'),  -- id 187
    (10, 2, 5, 8, 1, '2026-11-10 07:40:00', 'ATENDIDA', NULL, '2026-10-28 03:05:00', 'recepcion.giron', '2026-11-10 08:10:00', 'jpabon'),  -- id 188
    (4, 3, 1, 1, 2, '2026-11-10 07:40:00', 'ATENDIDA', NULL, '2026-10-23 04:40:00', 'recepcion.cabecera', '2026-11-10 08:00:00', 'crincon'),  -- id 189
    (16, 3, 1, 1, 4, '2026-11-10 08:10:00', 'ATENDIDA', NULL, '2026-10-26 04:15:00', 'recepcion.cabecera', '2026-11-10 08:30:00', 'crincon'),  -- id 190
    (15, 3, 1, 1, 5, '2026-11-10 08:40:00', 'ATENDIDA', NULL, '2026-10-30 07:25:00', 'recepcion.cabecera', '2026-11-10 09:00:00', 'crincon'),  -- id 191
    (5, 2, 5, 8, 1, '2026-11-10 08:50:00', 'ATENDIDA', NULL, '2026-11-07 05:40:00', 'recepcion.giron', '2026-11-10 09:20:00', 'jpabon'),  -- id 192
    (25, 2, 3, 8, 2, '2026-11-10 09:20:00', 'ATENDIDA', NULL, '2026-11-05 06:15:00', 'recepcion.giron', '2026-11-10 09:40:00', 'jpabon'),  -- id 193
    (5, 4, 1, 4, 1, '2026-11-11 07:20:00', 'NO_ASISTIO', NULL, '2026-10-22 02:05:00', 'recepcion.canaveral', '2026-11-11 07:50:00', 'recepcion.canaveral'),  -- id 194
    (30, 4, 1, 4, 2, '2026-11-11 08:00:00', 'ATENDIDA', NULL, '2026-11-07 08:25:00', 'recepcion.canaveral', '2026-11-11 08:20:00', 'dquintero'),  -- id 195
    (11, 7, 7, 11, 10, '2026-11-11 08:00:00', 'CANCELADA', 7, '2026-10-29 08:40:00', 'recepcion.piedecuesta', '2026-11-09 08:05:00', 'recepcion.piedecuesta'),  -- id 196
    (22, 6, 4, 5, 6, '2026-11-11 13:00:00', 'ATENDIDA', NULL, '2026-11-03 13:40:00', 'recepcion.canaveral', '2026-11-11 13:30:00', 'pmendez'),  -- id 197
    (5, 8, 1, 1, 2, '2026-11-12 13:00:00', 'ATENDIDA', NULL, '2026-10-25 11:05:00', 'recepcion.cabecera', '2026-11-12 13:20:00', 'lgomez'),  -- id 198
    (19, 7, 7, 11, 10, '2026-11-13 07:00:00', 'ATENDIDA', NULL, '2026-11-01 01:15:00', 'recepcion.piedecuesta', '2026-11-13 07:40:00', 'svillamizar'),  -- id 199
    (13, 4, 1, 4, 2, '2026-11-13 07:20:00', 'ATENDIDA', NULL, '2026-11-04 05:15:00', 'recepcion.canaveral', '2026-11-13 07:40:00', 'dquintero');  -- id 200

INSERT INTO appointments (patient_id, doctor_id, specialty_id, office_id, appointment_type_id, start_at, status, cancellation_reason_id, created_at, created_by, status_changed_at, updated_by) VALUES
    (4, 3, 1, 1, 2, '2026-11-13 08:00:00', 'ATENDIDA', NULL, '2026-11-10 02:25:00', 'recepcion.cabecera', '2026-11-13 08:20:00', 'crincon'),  -- id 201
    (17, 4, 1, 4, 4, '2026-11-13 08:00:00', 'ATENDIDA', NULL, '2026-10-31 07:40:00', 'recepcion.canaveral', '2026-11-13 08:20:00', 'dquintero'),  -- id 202
    (18, 3, 1, 1, 2, '2026-11-13 08:30:00', 'ATENDIDA', NULL, '2026-11-06 04:05:00', 'recepcion.cabecera', '2026-11-13 08:50:00', 'crincon'),  -- id 203
    (6, 3, 1, 1, 2, '2026-11-13 08:50:00', 'ATENDIDA', NULL, '2026-11-08 05:05:00', 'recepcion.cabecera', '2026-11-13 09:10:00', 'crincon'),  -- id 204
    (1, 8, 1, 1, 2, '2026-11-13 13:00:00', 'ATENDIDA', NULL, '2026-11-07 11:05:00', 'recepcion.cabecera', '2026-11-13 13:20:00', 'lgomez'),  -- id 205
    (20, 1, 2, 2, 2, '2026-11-16 07:00:00', 'ATENDIDA', NULL, '2026-11-13 06:25:00', 'recepcion.cabecera', '2026-11-16 07:20:00', 'asalazar'),  -- id 206
    (10, 1, 6, 2, 2, '2026-11-16 07:20:00', 'ATENDIDA', NULL, '2026-10-27 03:25:00', 'recepcion.cabecera', '2026-11-16 07:40:00', 'asalazar'),  -- id 207
    (26, 4, 1, 4, 4, '2026-11-16 07:20:00', 'ATENDIDA', NULL, '2026-10-30 03:25:00', 'recepcion.canaveral', '2026-11-16 07:40:00', 'dquintero'),  -- id 208
    (16, 4, 1, 4, 8, '2026-11-16 07:40:00', 'ATENDIDA', NULL, '2026-11-08 04:40:00', 'recepcion.canaveral', '2026-11-16 08:10:00', 'dquintero'),  -- id 209
    (19, 2, 5, 2, 2, '2026-11-16 13:00:00', 'ATENDIDA', NULL, '2026-11-10 07:25:00', 'recepcion.cabecera', '2026-11-16 13:20:00', 'jpabon'),  -- id 210
    (5, 10, 9, 6, 1, '2026-11-16 14:00:00', 'NO_ASISTIO', NULL, '2026-11-10 11:05:00', 'recepcion.canaveral', '2026-11-16 14:30:00', 'recepcion.canaveral'),  -- id 211
    (1, 11, 6, 2, 1, '2026-11-17 07:40:00', 'ATENDIDA', NULL, '2026-11-10 03:15:00', 'recepcion.cabecera', '2026-11-17 08:10:00', 'rduarte'),  -- id 212
    (20, 3, 1, 1, 8, '2026-11-17 08:00:00', 'ATENDIDA', NULL, '2026-11-01 04:50:00', 'recepcion.cabecera', '2026-11-17 08:30:00', 'crincon'),  -- id 213
    (15, 3, 1, 1, 2, '2026-11-17 08:50:00', 'ATENDIDA', NULL, '2026-10-29 02:25:00', 'recepcion.cabecera', '2026-11-17 09:10:00', 'crincon'),  -- id 214
    (21, 4, 1, 4, 8, '2026-11-18 08:00:00', 'ATENDIDA', NULL, '2026-11-05 05:15:00', 'recepcion.canaveral', '2026-11-18 08:30:00', 'dquintero'),  -- id 215
    (18, 10, 8, 6, 1, '2026-11-18 13:00:00', 'NO_ASISTIO', NULL, '2026-11-02 12:15:00', 'recepcion.canaveral', '2026-11-18 13:30:00', 'recepcion.canaveral'),  -- id 216
    (12, 10, 8, 6, 1, '2026-11-18 13:30:00', 'ATENDIDA', NULL, '2026-11-14 10:15:00', 'recepcion.canaveral', '2026-11-18 14:00:00', 'nortega'),  -- id 217
    (22, 4, 1, 10, 2, '2026-11-19 08:00:00', 'ATENDIDA', NULL, '2026-11-03 04:25:00', 'recepcion.piedecuesta', '2026-11-19 08:20:00', 'dquintero'),  -- id 218
    (24, 6, 4, 5, 1, '2026-11-20 13:20:00', 'CANCELADA', 6, '2026-10-31 10:25:00', 'recepcion.canaveral', '2026-11-17 09:37:00', 'recepcion.canaveral'),  -- id 219
    (4, 10, 8, 6, 1, '2026-11-20 13:40:00', 'ATENDIDA', NULL, '2026-11-12 10:05:00', 'recepcion.canaveral', '2026-11-20 14:10:00', 'nortega'),  -- id 220
    (20, 6, 4, 5, 2, '2026-11-20 14:10:00', 'CANCELADA', 10, '2026-11-03 14:05:00', 'recepcion.canaveral', '2026-11-19 12:16:00', 'recepcion.canaveral'),  -- id 221
    (26, 10, 8, 6, 5, '2026-11-20 14:50:00', 'ATENDIDA', NULL, '2026-11-12 12:05:00', 'recepcion.canaveral', '2026-11-20 15:10:00', 'nortega'),  -- id 222
    (18, 10, 8, 6, 1, '2026-11-23 14:00:00', 'ATENDIDA', NULL, '2026-11-15 11:50:00', 'recepcion.canaveral', '2026-11-23 14:30:00', 'nortega'),  -- id 223
    (12, 10, 8, 6, 5, '2026-11-23 14:30:00', 'NO_ASISTIO', NULL, '2026-11-09 12:25:00', 'recepcion.canaveral', '2026-11-23 15:00:00', 'recepcion.canaveral'),  -- id 224
    (10, 10, 9, 6, 2, '2026-11-23 14:50:00', 'ATENDIDA', NULL, '2026-11-07 12:15:00', 'recepcion.canaveral', '2026-11-23 15:10:00', 'nortega'),  -- id 225
    (25, 2, 3, 8, 2, '2026-11-24 07:40:00', 'ATENDIDA', NULL, '2026-11-17 07:25:00', 'recepcion.giron', '2026-11-24 08:00:00', 'jpabon'),  -- id 226
    (3, 4, 1, 10, 4, '2026-11-24 08:00:00', 'ATENDIDA', NULL, '2026-11-10 08:25:00', 'recepcion.piedecuesta', '2026-11-24 08:20:00', 'dquintero'),  -- id 227
    (23, 2, 5, 8, 3, '2026-11-24 08:20:00', 'ATENDIDA', NULL, '2026-11-14 08:15:00', 'recepcion.giron', '2026-11-24 09:00:00', 'jpabon'),  -- id 228
    (24, 7, 7, 3, 1, '2026-11-24 13:00:00', 'ATENDIDA', NULL, '2026-11-11 08:25:00', 'recepcion.cabecera', '2026-11-24 13:30:00', 'svillamizar'),  -- id 229
    (27, 7, 7, 3, 10, '2026-11-24 13:40:00', 'ATENDIDA', NULL, '2026-11-08 10:50:00', 'recepcion.cabecera', '2026-11-24 14:20:00', 'svillamizar'),  -- id 230
    (1, 5, 1, 10, 8, '2026-11-24 14:00:00', 'ATENDIDA', NULL, '2026-11-15 10:50:00', 'recepcion.piedecuesta', '2026-11-24 14:30:00', 'fardila'),  -- id 231
    (5, 7, 7, 3, 10, '2026-11-24 14:20:00', 'ATENDIDA', NULL, '2026-11-12 14:50:00', 'recepcion.cabecera', '2026-11-24 15:00:00', 'svillamizar'),  -- id 232
    (26, 5, 1, 10, 2, '2026-11-24 14:30:00', 'ATENDIDA', NULL, '2026-11-07 14:40:00', 'recepcion.piedecuesta', '2026-11-24 14:50:00', 'fardila'),  -- id 233
    (3, 5, 1, 7, 1, '2026-11-25 08:00:00', 'CANCELADA', 9, '2026-11-22 07:25:00', 'recepcion.giron', '2026-11-23 16:21:00', 'recepcion.giron'),  -- id 234
    (4, 5, 1, 7, 8, '2026-11-25 08:50:00', 'ATENDIDA', NULL, '2026-11-12 03:05:00', 'recepcion.giron', '2026-11-25 09:20:00', 'fardila'),  -- id 235
    (22, 6, 4, 5, 2, '2026-11-25 13:00:00', 'ATENDIDA', NULL, '2026-11-14 09:50:00', 'recepcion.canaveral', '2026-11-25 13:20:00', 'pmendez'),  -- id 236
    (19, 8, 1, 1, 5, '2026-11-25 13:00:00', 'ATENDIDA', NULL, '2026-11-07 10:50:00', 'recepcion.cabecera', '2026-11-25 13:20:00', 'lgomez'),  -- id 237
    (4, 10, 8, 6, 5, '2026-11-25 13:00:00', 'NO_ASISTIO', NULL, '2026-11-22 09:15:00', 'recepcion.canaveral', '2026-11-25 13:30:00', 'recepcion.canaveral'),  -- id 238
    (25, 8, 1, 1, 2, '2026-11-25 13:20:00', 'NO_ASISTIO', NULL, '2026-11-05 08:05:00', 'recepcion.cabecera', '2026-11-25 13:50:00', 'recepcion.cabecera'),  -- id 239
    (12, 10, 8, 6, 2, '2026-11-25 13:20:00', 'ATENDIDA', NULL, '2026-11-15 12:05:00', 'recepcion.canaveral', '2026-11-25 13:40:00', 'nortega');  -- id 240

INSERT INTO appointments (patient_id, doctor_id, specialty_id, office_id, appointment_type_id, start_at, status, cancellation_reason_id, created_at, created_by, status_changed_at, updated_by) VALUES
    (11, 6, 4, 5, 2, '2026-11-25 13:40:00', 'ATENDIDA', NULL, '2026-11-21 07:25:00', 'recepcion.canaveral', '2026-11-25 14:00:00', 'pmendez'),  -- id 241
    (1, 8, 1, 1, 4, '2026-11-25 13:40:00', 'ATENDIDA', NULL, '2026-11-08 12:15:00', 'recepcion.cabecera', '2026-11-25 14:00:00', 'lgomez'),  -- id 242
    (21, 2, 3, 8, 2, '2026-11-26 07:40:00', 'ATENDIDA', NULL, '2026-11-15 03:40:00', 'recepcion.giron', '2026-11-26 08:00:00', 'jpabon'),  -- id 243
    (4, 8, 1, 1, 1, '2026-11-26 13:20:00', 'CANCELADA', 6, '2026-11-14 07:15:00', 'recepcion.cabecera', '2026-11-23 13:38:00', 'recepcion.cabecera'),  -- id 244
    (18, 8, 1, 1, 5, '2026-11-26 14:10:00', 'ATENDIDA', NULL, '2026-11-23 12:05:00', 'recepcion.cabecera', '2026-11-26 14:30:00', 'lgomez'),  -- id 245
    (11, 5, 1, 7, 5, '2026-11-27 07:20:00', 'ATENDIDA', NULL, '2026-11-17 01:50:00', 'recepcion.giron', '2026-11-27 07:40:00', 'fardila'),  -- id 246
    (12, 5, 1, 7, 2, '2026-11-27 07:40:00', 'CANCELADA', 8, '2026-11-12 03:50:00', 'recepcion.giron', '2026-11-26 08:59:00', 'recepcion.giron'),  -- id 247
    (12, 8, 1, 1, 2, '2026-11-27 14:00:00', 'ATENDIDA', NULL, '2026-11-23 11:05:00', 'recepcion.cabecera', '2026-11-27 14:20:00', 'lgomez'),  -- id 248
    (3, 5, 1, 7, 5, '2026-11-30 07:00:00', 'NO_ASISTIO', NULL, '2026-11-25 07:25:00', 'recepcion.giron', '2026-11-30 07:30:00', 'recepcion.giron'),  -- id 249
    (10, 3, 1, 1, 1, '2026-11-30 08:00:00', 'ATENDIDA', NULL, '2026-11-12 02:05:00', 'recepcion.cabecera', '2026-11-30 08:30:00', 'crincon'),  -- id 250
    (17, 3, 1, 1, 2, '2026-11-30 09:10:00', 'ATENDIDA', NULL, '2026-11-16 06:50:00', 'recepcion.cabecera', '2026-11-30 09:30:00', 'crincon'),  -- id 251
    (4, 10, 8, 6, 2, '2026-11-30 13:00:00', 'ATENDIDA', NULL, '2026-11-14 11:50:00', 'recepcion.canaveral', '2026-11-30 13:20:00', 'nortega'),  -- id 252
    (6, 2, 3, 2, 2, '2026-11-30 13:20:00', 'ATENDIDA', NULL, '2026-11-13 07:25:00', 'recepcion.cabecera', '2026-11-30 13:40:00', 'jpabon'),  -- id 253
    (23, 8, 1, 1, 4, '2026-11-30 13:20:00', 'PROGRAMADA', NULL, '2026-11-27 10:05:00', 'recepcion.cabecera', '2026-11-27 10:05:00', 'recepcion.cabecera'),  -- id 254
    (19, 8, 1, 1, 5, '2026-11-30 14:20:00', 'CONFIRMADA', NULL, '2026-11-27 08:25:00', 'recepcion.cabecera', '2026-11-29 09:26:00', 'paciente.llamada'),  -- id 255
    (20, 8, 1, 1, 4, '2026-11-30 14:40:00', 'CONFIRMADA', NULL, '2026-11-19 10:05:00', 'recepcion.cabecera', '2026-11-29 09:55:00', 'paciente.llamada'),  -- id 256
    (5, 3, 1, 1, 1, '2026-12-01 07:00:00', 'PROGRAMADA', NULL, '2026-11-26 01:50:00', 'recepcion.cabecera', '2026-11-26 01:50:00', 'recepcion.cabecera'),  -- id 257
    (9, 9, 5, 6, 3, '2026-12-01 07:00:00', 'CONFIRMADA', NULL, '2026-11-16 06:15:00', 'recepcion.canaveral', '2026-11-30 09:37:00', 'paciente.llamada'),  -- id 258
    (12, 4, 1, 10, 5, '2026-12-01 07:20:00', 'CONFIRMADA', NULL, '2026-11-26 05:05:00', 'recepcion.piedecuesta', '2026-11-30 09:51:00', 'paciente.llamada'),  -- id 259
    (10, 1, 2, 5, 2, '2026-12-01 07:40:00', 'PROGRAMADA', NULL, '2026-11-28 07:40:00', 'recepcion.canaveral', '2026-11-28 07:40:00', 'recepcion.canaveral'),  -- id 260
    (1, 2, 5, 8, 2, '2026-12-01 07:40:00', 'PROGRAMADA', NULL, '2026-11-25 05:25:00', 'recepcion.giron', '2026-11-25 05:25:00', 'recepcion.giron'),  -- id 261
    (5, 4, 1, 10, 1, '2026-12-01 07:40:00', 'CONFIRMADA', NULL, '2026-11-18 07:50:00', 'recepcion.piedecuesta', '2026-11-30 09:36:00', 'paciente.llamada'),  -- id 262
    (20, 11, 6, 2, 1, '2026-12-01 07:40:00', 'CONFIRMADA', NULL, '2026-11-16 05:40:00', 'recepcion.cabecera', '2026-11-30 09:58:00', 'paciente.llamada'),  -- id 263
    (3, 1, 6, 5, 9, '2026-12-01 08:00:00', 'PROGRAMADA', NULL, '2026-11-11 03:05:00', 'recepcion.canaveral', '2026-11-11 03:05:00', 'recepcion.canaveral'),  -- id 264
    (26, 11, 6, 2, 1, '2026-12-01 08:30:00', 'PROGRAMADA', NULL, '2026-11-16 05:50:00', 'recepcion.cabecera', '2026-11-16 05:50:00', 'recepcion.cabecera'),  -- id 265
    (15, 4, 1, 10, 2, '2026-12-01 08:50:00', 'PROGRAMADA', NULL, '2026-11-26 08:05:00', 'recepcion.piedecuesta', '2026-11-26 08:05:00', 'recepcion.piedecuesta'),  -- id 266
    (12, 1, 2, 5, 5, '2026-12-01 09:00:00', 'PROGRAMADA', NULL, '2026-11-11 05:05:00', 'recepcion.canaveral', '2026-11-11 05:05:00', 'recepcion.canaveral'),  -- id 267
    (4, 5, 1, 10, 2, '2026-12-01 13:00:00', 'CONFIRMADA', NULL, '2026-11-12 08:40:00', 'recepcion.piedecuesta', '2026-11-30 09:44:00', 'paciente.llamada'),  -- id 268
    (22, 6, 4, 5, 1, '2026-12-01 13:20:00', 'CONFIRMADA', NULL, '2026-11-11 09:15:00', 'recepcion.canaveral', '2026-11-30 09:07:00', 'paciente.llamada'),  -- id 269
    (24, 7, 7, 3, 10, '2026-12-01 13:40:00', 'CONFIRMADA', NULL, '2026-11-16 10:05:00', 'recepcion.cabecera', '2026-11-30 09:15:00', 'paciente.llamada'),  -- id 270
    (22, 6, 4, 5, 6, '2026-12-01 14:00:00', 'CONFIRMADA', NULL, '2026-11-28 11:15:00', 'recepcion.canaveral', '2026-11-30 09:40:00', 'paciente.llamada'),  -- id 271
    (24, 7, 7, 3, 10, '2026-12-01 14:40:00', 'PROGRAMADA', NULL, '2026-11-23 12:05:00', 'recepcion.cabecera', '2026-11-23 12:05:00', 'recepcion.cabecera'),  -- id 272
    (5, 7, 7, 3, 10, '2026-12-01 15:40:00', 'PROGRAMADA', NULL, '2026-11-26 12:40:00', 'recepcion.cabecera', '2026-11-26 12:40:00', 'recepcion.cabecera'),  -- id 273
    (22, 6, 4, 5, 6, '2026-12-04 13:20:00', 'PROGRAMADA', NULL, '2026-11-22 12:15:00', 'recepcion.canaveral', '2026-11-22 12:15:00', 'recepcion.canaveral'),  -- id 274
    (16, 6, 4, 5, 2, '2026-12-04 13:50:00', 'CONFIRMADA', NULL, '2026-11-27 09:05:00', 'recepcion.canaveral', '2026-12-03 09:50:00', 'paciente.llamada'),  -- id 275
    (12, 6, 4, 5, 1, '2026-12-04 14:20:00', 'PROGRAMADA', NULL, '2026-11-25 11:40:00', 'recepcion.canaveral', '2026-11-25 11:40:00', 'recepcion.canaveral'),  -- id 276
    (1, 1, 2, 2, 1, '2026-12-07 07:40:00', 'PROGRAMADA', NULL, '2026-11-17 03:25:00', 'recepcion.cabecera', '2026-11-17 03:25:00', 'recepcion.cabecera'),  -- id 277
    (23, 4, 1, 4, 2, '2026-12-07 08:00:00', 'PROGRAMADA', NULL, '2026-12-02 06:05:00', 'recepcion.canaveral', '2026-12-02 06:05:00', 'recepcion.canaveral'),  -- id 278
    (17, 9, 5, 6, 2, '2026-12-07 08:00:00', 'PROGRAMADA', NULL, '2026-12-01 08:05:00', 'recepcion.canaveral', '2026-12-01 08:05:00', 'recepcion.canaveral'),  -- id 279
    (4, 1, 6, 2, 2, '2026-12-07 08:10:00', 'CANCELADA', 10, '2026-11-30 06:25:00', 'recepcion.cabecera', '2026-12-05 12:37:00', 'recepcion.cabecera');  -- id 280

INSERT INTO appointments (patient_id, doctor_id, specialty_id, office_id, appointment_type_id, start_at, status, cancellation_reason_id, created_at, created_by, status_changed_at, updated_by) VALUES
    (30, 9, 5, 6, 2, '2026-12-07 08:30:00', 'CANCELADA', 4, '2026-11-29 07:50:00', 'recepcion.canaveral', '2026-12-05 10:58:00', 'recepcion.canaveral'),  -- id 281
    (10, 1, 2, 2, 1, '2026-12-07 08:40:00', 'PROGRAMADA', NULL, '2026-11-28 05:50:00', 'recepcion.cabecera', '2026-11-28 05:50:00', 'recepcion.cabecera'),  -- id 282
    (11, 9, 5, 6, 1, '2026-12-07 09:00:00', 'CONFIRMADA', NULL, '2026-11-18 06:25:00', 'recepcion.canaveral', '2026-12-06 09:44:00', 'paciente.llamada'),  -- id 283
    (17, 9, 5, 6, 2, '2026-12-08 08:00:00', 'PROGRAMADA', NULL, '2026-11-29 04:25:00', 'recepcion.canaveral', '2026-11-29 04:25:00', 'recepcion.canaveral'),  -- id 284
    (7, 9, 5, 6, 3, '2026-12-08 08:40:00', 'CONFIRMADA', NULL, '2026-12-02 03:05:00', 'recepcion.canaveral', '2026-12-07 09:27:00', 'paciente.llamada'),  -- id 285
    (15, 3, 1, 1, 5, '2026-12-09 07:40:00', 'PROGRAMADA', NULL, '2026-11-29 07:40:00', 'recepcion.cabecera', '2026-11-29 07:40:00', 'recepcion.cabecera'),  -- id 286
    (18, 3, 1, 1, 4, '2026-12-09 08:40:00', 'CONFIRMADA', NULL, '2026-11-20 02:15:00', 'recepcion.cabecera', '2026-12-08 09:37:00', 'paciente.llamada'),  -- id 287
    (15, 2, 5, 2, 2, '2026-12-09 13:00:00', 'CANCELADA', 6, '2026-11-21 08:15:00', 'recepcion.cabecera', '2026-12-07 15:05:00', 'recepcion.cabecera'),  -- id 288
    (13, 2, 3, 2, 1, '2026-12-09 13:20:00', 'PROGRAMADA', NULL, '2026-11-19 09:50:00', 'recepcion.cabecera', '2026-11-19 09:50:00', 'recepcion.cabecera'),  -- id 289
    (18, 9, 5, 6, 3, '2026-12-10 07:20:00', 'CONFIRMADA', NULL, '2026-11-29 05:40:00', 'recepcion.canaveral', '2026-12-09 09:53:00', 'paciente.llamada'),  -- id 290
    (18, 4, 1, 10, 8, '2026-12-10 08:00:00', 'PROGRAMADA', NULL, '2026-11-23 07:25:00', 'recepcion.piedecuesta', '2026-11-23 07:25:00', 'recepcion.piedecuesta'),  -- id 291
    (12, 9, 5, 6, 1, '2026-12-10 08:20:00', 'CONFIRMADA', NULL, '2026-12-05 04:05:00', 'recepcion.canaveral', '2026-12-09 09:05:00', 'paciente.llamada'),  -- id 292
    (20, 5, 1, 10, 2, '2026-12-10 13:20:00', 'CONFIRMADA', NULL, '2026-11-21 09:50:00', 'recepcion.piedecuesta', '2026-12-09 09:52:00', 'paciente.llamada'),  -- id 293
    (17, 5, 1, 10, 5, '2026-12-10 13:40:00', 'CONFIRMADA', NULL, '2026-11-29 11:50:00', 'recepcion.piedecuesta', '2026-12-09 09:34:00', 'paciente.llamada'),  -- id 294
    (30, 9, 5, 6, 2, '2026-12-14 07:20:00', 'PROGRAMADA', NULL, '2026-12-07 04:50:00', 'recepcion.canaveral', '2026-12-07 04:50:00', 'recepcion.canaveral'),  -- id 295
    (22, 6, 4, 5, 6, '2026-12-14 13:40:00', 'PROGRAMADA', NULL, '2026-12-01 12:15:00', 'recepcion.canaveral', '2026-12-01 12:15:00', 'recepcion.canaveral');  -- id 296

-- ---------------------------------------------------------------------
-- Historial de estados de cada cita (en producción lo llena el trigger T-3)
-- ---------------------------------------------------------------------
INSERT INTO appointment_status_history (appointment_id, old_status, new_status, changed_at, changed_by) VALUES
    (10, NULL, 'PROGRAMADA', '2026-08-13 12:05:00', 'recepcion.cabecera'),
    (13, NULL, 'PROGRAMADA', '2026-08-14 05:40:00', 'recepcion.canaveral'),
    (1, NULL, 'PROGRAMADA', '2026-08-15 03:05:00', 'recepcion.canaveral'),
    (8, NULL, 'PROGRAMADA', '2026-08-16 10:15:00', 'recepcion.cabecera'),
    (11, NULL, 'PROGRAMADA', '2026-08-18 08:25:00', 'recepcion.cabecera'),
    (16, NULL, 'PROGRAMADA', '2026-08-20 01:50:00', 'recepcion.cabecera'),
    (4, NULL, 'PROGRAMADA', '2026-08-21 02:40:00', 'recepcion.piedecuesta'),
    (9, NULL, 'PROGRAMADA', '2026-08-22 08:25:00', 'recepcion.cabecera'),
    (3, NULL, 'PROGRAMADA', '2026-08-23 01:15:00', 'recepcion.giron'),
    (15, NULL, 'PROGRAMADA', '2026-08-25 03:40:00', 'recepcion.giron'),
    (25, NULL, 'PROGRAMADA', '2026-08-25 03:50:00', 'recepcion.giron'),
    (6, NULL, 'PROGRAMADA', '2026-08-25 06:25:00', 'recepcion.canaveral'),
    (26, NULL, 'PROGRAMADA', '2026-08-26 04:05:00', 'recepcion.giron'),
    (23, NULL, 'PROGRAMADA', '2026-08-26 04:15:00', 'recepcion.cabecera'),
    (28, NULL, 'PROGRAMADA', '2026-08-26 08:50:00', 'recepcion.canaveral'),
    (22, NULL, 'PROGRAMADA', '2026-08-27 02:50:00', 'recepcion.cabecera'),
    (5, NULL, 'PROGRAMADA', '2026-08-27 05:25:00', 'recepcion.canaveral'),
    (27, NULL, 'PROGRAMADA', '2026-08-27 10:05:00', 'recepcion.canaveral'),
    (12, NULL, 'PROGRAMADA', '2026-08-27 10:15:00', 'recepcion.cabecera'),
    (2, NULL, 'PROGRAMADA', '2026-08-28 02:05:00', 'recepcion.piedecuesta'),
    (14, NULL, 'PROGRAMADA', '2026-08-29 07:05:00', 'recepcion.canaveral'),
    (2, 'PROGRAMADA', 'CANCELADA', '2026-08-29 15:57:00', 'recepcion.piedecuesta'),
    (18, NULL, 'PROGRAMADA', '2026-08-30 03:50:00', 'recepcion.canaveral'),
    (7, NULL, 'PROGRAMADA', '2026-08-30 06:05:00', 'recepcion.giron'),
    (32, NULL, 'PROGRAMADA', '2026-08-30 07:40:00', 'recepcion.canaveral'),
    (1, 'PROGRAMADA', 'CONFIRMADA', '2026-08-31 09:04:00', 'paciente.llamada'),
    (4, 'PROGRAMADA', 'CONFIRMADA', '2026-08-31 09:06:00', 'paciente.llamada'),
    (3, 'PROGRAMADA', 'CONFIRMADA', '2026-08-31 09:13:00', 'paciente.llamada'),
    (6, 'PROGRAMADA', 'CONFIRMADA', '2026-08-31 09:24:00', 'paciente.llamada'),
    (1, 'CONFIRMADA', 'ATENDIDA', '2026-09-01 07:30:00', 'acastillo'),
    (3, 'CONFIRMADA', 'ATENDIDA', '2026-09-01 08:00:00', 'jpabon'),
    (4, 'CONFIRMADA', 'ATENDIDA', '2026-09-01 08:20:00', 'dquintero'),
    (5, 'PROGRAMADA', 'NO_ASISTIO', '2026-09-01 08:20:00', 'recepcion.canaveral'),
    (6, 'CONFIRMADA', 'ATENDIDA', '2026-09-01 08:50:00', 'acastillo'),
    (11, 'PROGRAMADA', 'CONFIRMADA', '2026-09-01 09:27:00', 'paciente.llamada'),
    (9, 'PROGRAMADA', 'CONFIRMADA', '2026-09-01 09:41:00', 'paciente.llamada'),
    (7, 'PROGRAMADA', 'CONFIRMADA', '2026-09-01 09:44:00', 'paciente.llamada'),
    (12, 'PROGRAMADA', 'CONFIRMADA', '2026-09-01 09:46:00', 'paciente.llamada'),
    (10, 'PROGRAMADA', 'CONFIRMADA', '2026-09-01 09:49:00', 'paciente.llamada'),
    (17, NULL, 'PROGRAMADA', '2026-09-02 08:15:00', 'recepcion.cabecera');

INSERT INTO appointment_status_history (appointment_id, old_status, new_status, changed_at, changed_by) VALUES
    (7, 'CONFIRMADA', 'ATENDIDA', '2026-09-02 08:20:00', 'fardila'),
    (30, NULL, 'PROGRAMADA', '2026-09-02 08:50:00', 'recepcion.cabecera'),
    (14, 'PROGRAMADA', 'CONFIRMADA', '2026-09-02 09:34:00', 'paciente.llamada'),
    (8, 'PROGRAMADA', 'ATENDIDA', '2026-09-02 13:40:00', 'lgomez'),
    (9, 'CONFIRMADA', 'ATENDIDA', '2026-09-02 14:10:00', 'jpabon'),
    (10, 'CONFIRMADA', 'ATENDIDA', '2026-09-02 14:20:00', 'lgomez'),
    (11, 'CONFIRMADA', 'NO_ASISTIO', '2026-09-02 14:50:00', 'recepcion.cabecera'),
    (12, 'CONFIRMADA', 'ATENDIDA', '2026-09-02 15:50:00', 'jpabon'),
    (20, NULL, 'PROGRAMADA', '2026-09-03 06:50:00', 'recepcion.cabecera'),
    (13, 'PROGRAMADA', 'ATENDIDA', '2026-09-03 07:40:00', 'asalazar'),
    (14, 'CONFIRMADA', 'ATENDIDA', '2026-09-03 08:10:00', 'asalazar'),
    (42, NULL, 'PROGRAMADA', '2026-09-03 11:05:00', 'recepcion.canaveral'),
    (24, NULL, 'PROGRAMADA', '2026-09-04 04:40:00', 'recepcion.cabecera'),
    (29, NULL, 'PROGRAMADA', '2026-09-04 06:40:00', 'recepcion.cabecera'),
    (46, NULL, 'PROGRAMADA', '2026-09-04 07:05:00', 'recepcion.cabecera'),
    (51, NULL, 'PROGRAMADA', '2026-09-04 10:05:00', 'recepcion.canaveral'),
    (35, NULL, 'PROGRAMADA', '2026-09-04 10:40:00', 'recepcion.cabecera'),
    (36, NULL, 'PROGRAMADA', '2026-09-05 02:25:00', 'recepcion.giron'),
    (19, NULL, 'PROGRAMADA', '2026-09-06 01:50:00', 'recepcion.cabecera'),
    (47, NULL, 'PROGRAMADA', '2026-09-06 04:25:00', 'recepcion.cabecera'),
    (34, NULL, 'PROGRAMADA', '2026-09-06 08:05:00', 'recepcion.cabecera'),
    (15, 'PROGRAMADA', 'CONFIRMADA', '2026-09-06 09:00:00', 'paciente.llamada'),
    (17, 'PROGRAMADA', 'CONFIRMADA', '2026-09-06 09:03:00', 'paciente.llamada'),
    (16, 'PROGRAMADA', 'CONFIRMADA', '2026-09-06 09:11:00', 'paciente.llamada'),
    (44, NULL, 'PROGRAMADA', '2026-09-07 01:05:00', 'recepcion.canaveral'),
    (31, NULL, 'PROGRAMADA', '2026-09-07 07:15:00', 'recepcion.cabecera'),
    (15, 'CONFIRMADA', 'ATENDIDA', '2026-09-07 07:30:00', 'mserrano'),
    (16, 'CONFIRMADA', 'ATENDIDA', '2026-09-07 08:10:00', 'crincon'),
    (17, 'CONFIRMADA', 'NO_ASISTIO', '2026-09-07 09:20:00', 'recepcion.cabecera'),
    (18, 'PROGRAMADA', 'CONFIRMADA', '2026-09-07 09:43:00', 'paciente.llamada'),
    (21, NULL, 'PROGRAMADA', '2026-09-08 03:50:00', 'recepcion.cabecera'),
    (18, 'CONFIRMADA', 'ATENDIDA', '2026-09-08 08:10:00', 'acastillo'),
    (54, NULL, 'PROGRAMADA', '2026-09-09 05:15:00', 'recepcion.giron'),
    (40, NULL, 'PROGRAMADA', '2026-09-09 10:15:00', 'recepcion.canaveral'),
    (19, 'PROGRAMADA', 'ATENDIDA', '2026-09-10 07:50:00', 'crincon'),
    (20, 'PROGRAMADA', 'ATENDIDA', '2026-09-10 09:00:00', 'crincon'),
    (21, 'PROGRAMADA', 'CONFIRMADA', '2026-09-10 09:00:00', 'paciente.llamada'),
    (23, 'PROGRAMADA', 'CONFIRMADA', '2026-09-10 09:27:00', 'paciente.llamada'),
    (22, 'PROGRAMADA', 'CONFIRMADA', '2026-09-10 09:40:00', 'paciente.llamada'),
    (33, NULL, 'PROGRAMADA', '2026-09-10 11:40:00', 'recepcion.canaveral');

INSERT INTO appointment_status_history (appointment_id, old_status, new_status, changed_at, changed_by) VALUES
    (21, 'CONFIRMADA', 'ATENDIDA', '2026-09-11 07:20:00', 'crincon'),
    (22, 'CONFIRMADA', 'NO_ASISTIO', '2026-09-11 08:00:00', 'recepcion.cabecera'),
    (23, 'CONFIRMADA', 'ATENDIDA', '2026-09-11 08:30:00', 'crincon'),
    (50, NULL, 'PROGRAMADA', '2026-09-11 08:50:00', 'recepcion.canaveral'),
    (49, NULL, 'PROGRAMADA', '2026-09-13 03:50:00', 'recepcion.canaveral'),
    (39, NULL, 'PROGRAMADA', '2026-09-13 08:25:00', 'recepcion.canaveral'),
    (26, 'PROGRAMADA', 'CONFIRMADA', '2026-09-13 09:10:00', 'paciente.llamada'),
    (24, 'PROGRAMADA', 'CONFIRMADA', '2026-09-13 09:16:00', 'paciente.llamada'),
    (27, 'PROGRAMADA', 'CONFIRMADA', '2026-09-13 09:21:00', 'paciente.llamada'),
    (28, 'PROGRAMADA', 'CONFIRMADA', '2026-09-13 09:47:00', 'paciente.llamada'),
    (25, 'PROGRAMADA', 'CONFIRMADA', '2026-09-13 09:57:00', 'paciente.llamada'),
    (24, 'CONFIRMADA', 'NO_ASISTIO', '2026-09-14 07:30:00', 'recepcion.cabecera'),
    (68, NULL, 'PROGRAMADA', '2026-09-14 08:25:00', 'recepcion.canaveral'),
    (25, 'CONFIRMADA', 'NO_ASISTIO', '2026-09-14 08:30:00', 'recepcion.giron'),
    (26, 'CONFIRMADA', 'ATENDIDA', '2026-09-14 08:40:00', 'fardila'),
    (58, NULL, 'PROGRAMADA', '2026-09-14 10:15:00', 'recepcion.cabecera'),
    (27, 'CONFIRMADA', 'ATENDIDA', '2026-09-14 13:30:00', 'nortega'),
    (28, 'CONFIRMADA', 'ATENDIDA', '2026-09-14 14:00:00', 'nortega'),
    (30, 'PROGRAMADA', 'CONFIRMADA', '2026-09-15 09:43:00', 'paciente.llamada'),
    (53, NULL, 'PROGRAMADA', '2026-09-15 09:50:00', 'recepcion.canaveral'),
    (41, NULL, 'PROGRAMADA', '2026-09-15 13:40:00', 'recepcion.cabecera'),
    (29, 'PROGRAMADA', 'ATENDIDA', '2026-09-16 08:20:00', 'asalazar'),
    (30, 'CONFIRMADA', 'ATENDIDA', '2026-09-16 08:20:00', 'crincon'),
    (33, 'PROGRAMADA', 'CONFIRMADA', '2026-09-16 09:13:00', 'paciente.llamada'),
    (31, 'PROGRAMADA', 'ATENDIDA', '2026-09-16 09:20:00', 'asalazar'),
    (32, 'PROGRAMADA', 'CONFIRMADA', '2026-09-16 09:31:00', 'paciente.llamada'),
    (48, NULL, 'PROGRAMADA', '2026-09-17 02:25:00', 'recepcion.canaveral'),
    (65, NULL, 'PROGRAMADA', '2026-09-17 03:50:00', 'recepcion.cabecera'),
    (57, NULL, 'PROGRAMADA', '2026-09-17 09:25:00', 'recepcion.cabecera'),
    (66, NULL, 'PROGRAMADA', '2026-09-17 11:40:00', 'recepcion.canaveral'),
    (32, 'CONFIRMADA', 'ATENDIDA', '2026-09-17 13:40:00', 'pmendez'),
    (33, 'CONFIRMADA', 'ATENDIDA', '2026-09-17 14:10:00', 'pmendez'),
    (63, NULL, 'PROGRAMADA', '2026-09-18 01:40:00', 'recepcion.cabecera'),
    (38, NULL, 'PROGRAMADA', '2026-09-18 04:50:00', 'recepcion.cabecera'),
    (37, NULL, 'PROGRAMADA', '2026-09-18 06:50:00', 'recepcion.cabecera'),
    (52, NULL, 'PROGRAMADA', '2026-09-18 09:25:00', 'recepcion.cabecera'),
    (43, NULL, 'PROGRAMADA', '2026-09-18 12:40:00', 'recepcion.canaveral'),
    (75, NULL, 'PROGRAMADA', '2026-09-19 07:25:00', 'recepcion.piedecuesta'),
    (67, NULL, 'PROGRAMADA', '2026-09-19 13:15:00', 'recepcion.canaveral'),
    (80, NULL, 'PROGRAMADA', '2026-09-19 13:40:00', 'recepcion.cabecera');

INSERT INTO appointment_status_history (appointment_id, old_status, new_status, changed_at, changed_by) VALUES
    (59, NULL, 'PROGRAMADA', '2026-09-20 03:40:00', 'recepcion.piedecuesta'),
    (45, NULL, 'PROGRAMADA', '2026-09-20 04:50:00', 'recepcion.canaveral'),
    (34, 'PROGRAMADA', 'CONFIRMADA', '2026-09-20 09:11:00', 'paciente.llamada'),
    (35, 'PROGRAMADA', 'CONFIRMADA', '2026-09-20 09:25:00', 'paciente.llamada'),
    (55, NULL, 'PROGRAMADA', '2026-09-20 10:15:00', 'recepcion.cabecera'),
    (70, NULL, 'PROGRAMADA', '2026-09-21 05:15:00', 'recepcion.canaveral'),
    (56, NULL, 'PROGRAMADA', '2026-09-21 08:50:00', 'recepcion.cabecera'),
    (36, 'PROGRAMADA', 'CONFIRMADA', '2026-09-21 09:12:00', 'paciente.llamada'),
    (38, 'PROGRAMADA', 'CONFIRMADA', '2026-09-21 09:30:00', 'paciente.llamada'),
    (37, 'PROGRAMADA', 'CONFIRMADA', '2026-09-21 09:49:00', 'paciente.llamada'),
    (34, 'CONFIRMADA', 'ATENDIDA', '2026-09-21 14:00:00', 'lgomez'),
    (35, 'CONFIRMADA', 'ATENDIDA', '2026-09-21 15:00:00', 'lgomez'),
    (36, 'CONFIRMADA', 'ATENDIDA', '2026-09-22 08:00:00', 'jpabon'),
    (37, 'CONFIRMADA', 'ATENDIDA', '2026-09-22 08:40:00', 'rduarte'),
    (39, 'PROGRAMADA', 'CONFIRMADA', '2026-09-22 09:12:00', 'paciente.llamada'),
    (42, 'PROGRAMADA', 'CONFIRMADA', '2026-09-22 09:14:00', 'paciente.llamada'),
    (41, 'PROGRAMADA', 'CONFIRMADA', '2026-09-22 09:17:00', 'paciente.llamada'),
    (38, 'CONFIRMADA', 'NO_ASISTIO', '2026-09-22 09:30:00', 'recepcion.cabecera'),
    (40, 'PROGRAMADA', 'CONFIRMADA', '2026-09-22 09:35:00', 'paciente.llamada'),
    (72, NULL, 'PROGRAMADA', '2026-09-23 05:15:00', 'recepcion.cabecera'),
    (45, 'PROGRAMADA', 'CONFIRMADA', '2026-09-23 09:05:00', 'paciente.llamada'),
    (49, 'PROGRAMADA', 'CONFIRMADA', '2026-09-23 09:09:00', 'paciente.llamada'),
    (48, 'PROGRAMADA', 'CONFIRMADA', '2026-09-23 09:14:00', 'paciente.llamada'),
    (46, 'PROGRAMADA', 'CONFIRMADA', '2026-09-23 09:18:00', 'paciente.llamada'),
    (50, 'PROGRAMADA', 'CONFIRMADA', '2026-09-23 09:27:00', 'paciente.llamada'),
    (53, 'PROGRAMADA', 'CONFIRMADA', '2026-09-23 09:33:00', 'paciente.llamada'),
    (44, 'PROGRAMADA', 'CONFIRMADA', '2026-09-23 09:40:00', 'paciente.llamada'),
    (52, 'PROGRAMADA', 'CONFIRMADA', '2026-09-23 09:44:00', 'paciente.llamada'),
    (47, 'PROGRAMADA', 'CONFIRMADA', '2026-09-23 09:46:00', 'paciente.llamada'),
    (60, NULL, 'PROGRAMADA', '2026-09-23 10:50:00', 'recepcion.cabecera'),
    (39, 'CONFIRMADA', 'ATENDIDA', '2026-09-23 13:30:00', 'pmendez'),
    (40, 'CONFIRMADA', 'NO_ASISTIO', '2026-09-23 13:50:00', 'recepcion.canaveral'),
    (41, 'CONFIRMADA', 'ATENDIDA', '2026-09-23 14:10:00', 'lgomez'),
    (42, 'CONFIRMADA', 'ATENDIDA', '2026-09-23 14:10:00', 'pmendez'),
    (43, 'PROGRAMADA', 'ATENDIDA', '2026-09-23 14:40:00', 'pmendez'),
    (44, 'CONFIRMADA', 'ATENDIDA', '2026-09-24 08:00:00', 'acastillo'),
    (46, 'CONFIRMADA', 'ATENDIDA', '2026-09-24 08:10:00', 'rduarte'),
    (45, 'CONFIRMADA', 'ATENDIDA', '2026-09-24 08:20:00', 'asalazar'),
    (48, 'CONFIRMADA', 'ATENDIDA', '2026-09-24 08:50:00', 'asalazar'),
    (47, 'CONFIRMADA', 'ATENDIDA', '2026-09-24 09:00:00', 'rduarte');

INSERT INTO appointment_status_history (appointment_id, old_status, new_status, changed_at, changed_by) VALUES
    (49, 'CONFIRMADA', 'ATENDIDA', '2026-09-24 09:20:00', 'acastillo'),
    (50, 'CONFIRMADA', 'ATENDIDA', '2026-09-24 09:20:00', 'asalazar'),
    (54, 'PROGRAMADA', 'CONFIRMADA', '2026-09-24 09:29:00', 'paciente.llamada'),
    (51, 'PROGRAMADA', 'ATENDIDA', '2026-09-24 13:30:00', 'pmendez'),
    (52, 'CONFIRMADA', 'NO_ASISTIO', '2026-09-24 14:10:00', 'recepcion.cabecera'),
    (53, 'CONFIRMADA', 'ATENDIDA', '2026-09-24 14:40:00', 'pmendez'),
    (64, NULL, 'PROGRAMADA', '2026-09-25 03:50:00', 'recepcion.giron'),
    (69, NULL, 'PROGRAMADA', '2026-09-25 04:50:00', 'recepcion.canaveral'),
    (92, NULL, 'PROGRAMADA', '2026-09-25 05:05:00', 'recepcion.canaveral'),
    (90, NULL, 'PROGRAMADA', '2026-09-25 06:15:00', 'recepcion.canaveral'),
    (54, 'CONFIRMADA', 'ATENDIDA', '2026-09-25 07:40:00', 'fardila'),
    (62, NULL, 'PROGRAMADA', '2026-09-26 01:25:00', 'recepcion.canaveral'),
    (76, NULL, 'PROGRAMADA', '2026-09-26 02:40:00', 'recepcion.cabecera'),
    (74, NULL, 'PROGRAMADA', '2026-09-26 07:40:00', 'recepcion.cabecera'),
    (71, NULL, 'PROGRAMADA', '2026-09-27 03:25:00', 'recepcion.cabecera'),
    (61, NULL, 'PROGRAMADA', '2026-09-27 04:50:00', 'recepcion.giron'),
    (55, 'PROGRAMADA', 'CONFIRMADA', '2026-09-27 09:22:00', 'paciente.llamada'),
    (77, NULL, 'PROGRAMADA', '2026-09-28 02:25:00', 'recepcion.cabecera'),
    (84, NULL, 'PROGRAMADA', '2026-09-28 09:25:00', 'recepcion.canaveral'),
    (57, 'PROGRAMADA', 'CONFIRMADA', '2026-09-28 09:33:00', 'paciente.llamada'),
    (55, 'CONFIRMADA', 'ATENDIDA', '2026-09-28 14:10:00', 'jpabon'),
    (89, NULL, 'PROGRAMADA', '2026-09-29 07:40:00', 'recepcion.cabecera'),
    (98, NULL, 'PROGRAMADA', '2026-09-29 09:15:00', 'recepcion.cabecera'),
    (60, 'PROGRAMADA', 'CONFIRMADA', '2026-09-29 09:55:00', 'paciente.llamada'),
    (59, 'PROGRAMADA', 'CANCELADA', '2026-09-29 13:32:00', 'recepcion.piedecuesta'),
    (56, 'PROGRAMADA', 'NO_ASISTIO', '2026-09-29 13:50:00', 'recepcion.cabecera'),
    (57, 'CONFIRMADA', 'ATENDIDA', '2026-09-29 14:20:00', 'lgomez'),
    (58, 'PROGRAMADA', 'ATENDIDA', '2026-09-29 15:30:00', 'lgomez'),
    (78, NULL, 'PROGRAMADA', '2026-09-30 03:15:00', 'recepcion.cabecera'),
    (61, 'PROGRAMADA', 'CONFIRMADA', '2026-09-30 09:06:00', 'paciente.llamada'),
    (65, 'PROGRAMADA', 'CONFIRMADA', '2026-09-30 09:07:00', 'paciente.llamada'),
    (63, 'PROGRAMADA', 'CONFIRMADA', '2026-09-30 09:18:00', 'paciente.llamada'),
    (62, 'PROGRAMADA', 'CONFIRMADA', '2026-09-30 09:35:00', 'paciente.llamada'),
    (64, 'PROGRAMADA', 'CONFIRMADA', '2026-09-30 09:38:00', 'paciente.llamada'),
    (96, NULL, 'PROGRAMADA', '2026-09-30 13:05:00', 'recepcion.cabecera'),
    (60, 'CONFIRMADA', 'ATENDIDA', '2026-09-30 13:40:00', 'jpabon'),
    (86, NULL, 'PROGRAMADA', '2026-09-30 13:40:00', 'recepcion.cabecera'),
    (83, NULL, 'PROGRAMADA', '2026-10-01 03:50:00', 'recepcion.canaveral'),
    (61, 'CONFIRMADA', 'ATENDIDA', '2026-10-01 07:30:00', 'jpabon'),
    (63, 'CONFIRMADA', 'NO_ASISTIO', '2026-10-01 07:30:00', 'recepcion.cabecera');

INSERT INTO appointment_status_history (appointment_id, old_status, new_status, changed_at, changed_by) VALUES
    (62, 'CONFIRMADA', 'ATENDIDA', '2026-10-01 07:40:00', 'acastillo'),
    (64, 'CONFIRMADA', 'ATENDIDA', '2026-10-01 07:50:00', 'jpabon'),
    (65, 'CONFIRMADA', 'ATENDIDA', '2026-10-01 08:20:00', 'rduarte'),
    (82, NULL, 'PROGRAMADA', '2026-10-01 08:50:00', 'recepcion.piedecuesta'),
    (67, 'PROGRAMADA', 'CONFIRMADA', '2026-10-01 09:10:00', 'paciente.llamada'),
    (66, 'PROGRAMADA', 'CONFIRMADA', '2026-10-01 09:29:00', 'paciente.llamada'),
    (68, 'PROGRAMADA', 'CONFIRMADA', '2026-10-01 09:38:00', 'paciente.llamada'),
    (94, NULL, 'PROGRAMADA', '2026-10-01 12:40:00', 'recepcion.cabecera'),
    (85, NULL, 'PROGRAMADA', '2026-10-01 12:50:00', 'recepcion.canaveral'),
    (73, NULL, 'PROGRAMADA', '2026-10-02 06:05:00', 'recepcion.cabecera'),
    (95, NULL, 'PROGRAMADA', '2026-10-02 07:50:00', 'recepcion.canaveral'),
    (66, 'CONFIRMADA', 'ATENDIDA', '2026-10-02 14:00:00', 'nortega'),
    (67, 'CONFIRMADA', 'ATENDIDA', '2026-10-02 14:50:00', 'nortega'),
    (68, 'CONFIRMADA', 'ATENDIDA', '2026-10-02 15:10:00', 'nortega'),
    (109, NULL, 'PROGRAMADA', '2026-10-03 10:40:00', 'recepcion.piedecuesta'),
    (79, NULL, 'PROGRAMADA', '2026-10-04 02:25:00', 'recepcion.canaveral'),
    (121, NULL, 'PROGRAMADA', '2026-10-04 06:25:00', 'recepcion.canaveral'),
    (69, 'PROGRAMADA', 'CONFIRMADA', '2026-10-04 09:14:00', 'paciente.llamada'),
    (71, 'PROGRAMADA', 'CONFIRMADA', '2026-10-04 09:58:00', 'paciente.llamada'),
    (81, NULL, 'PROGRAMADA', '2026-10-05 04:25:00', 'recepcion.piedecuesta'),
    (69, 'CONFIRMADA', 'ATENDIDA', '2026-10-05 07:20:00', 'acastillo'),
    (70, 'PROGRAMADA', 'ATENDIDA', '2026-10-05 07:50:00', 'acastillo'),
    (124, NULL, 'PROGRAMADA', '2026-10-05 08:05:00', 'recepcion.canaveral'),
    (71, 'CONFIRMADA', 'ATENDIDA', '2026-10-05 08:40:00', 'asalazar'),
    (73, 'PROGRAMADA', 'CONFIRMADA', '2026-10-05 09:20:00', 'paciente.llamada'),
    (74, 'PROGRAMADA', 'CONFIRMADA', '2026-10-05 09:54:00', 'paciente.llamada'),
    (120, NULL, 'PROGRAMADA', '2026-10-06 01:25:00', 'recepcion.canaveral'),
    (72, 'PROGRAMADA', 'ATENDIDA', '2026-10-06 07:20:00', 'rduarte'),
    (73, 'CONFIRMADA', 'ATENDIDA', '2026-10-06 07:40:00', 'rduarte'),
    (127, NULL, 'PROGRAMADA', '2026-10-06 07:40:00', 'recepcion.giron'),
    (76, 'PROGRAMADA', 'CANCELADA', '2026-10-06 08:54:00', 'recepcion.cabecera'),
    (75, 'PROGRAMADA', 'CONFIRMADA', '2026-10-06 09:06:00', 'paciente.llamada'),
    (77, 'PROGRAMADA', 'CONFIRMADA', '2026-10-06 09:49:00', 'paciente.llamada'),
    (82, 'PROGRAMADA', 'CANCELADA', '2026-10-06 11:52:00', 'recepcion.piedecuesta'),
    (74, 'CONFIRMADA', 'ATENDIDA', '2026-10-06 14:10:00', 'lgomez'),
    (91, NULL, 'PROGRAMADA', '2026-10-07 02:25:00', 'recepcion.canaveral'),
    (88, NULL, 'PROGRAMADA', '2026-10-07 07:05:00', 'recepcion.cabecera'),
    (103, NULL, 'PROGRAMADA', '2026-10-07 07:15:00', 'recepcion.canaveral'),
    (75, 'CONFIRMADA', 'ATENDIDA', '2026-10-07 07:30:00', 'svillamizar'),
    (77, 'CONFIRMADA', 'ATENDIDA', '2026-10-07 08:50:00', 'crincon');

INSERT INTO appointment_status_history (appointment_id, old_status, new_status, changed_at, changed_by) VALUES
    (80, 'PROGRAMADA', 'CONFIRMADA', '2026-10-07 09:21:00', 'paciente.llamada'),
    (87, NULL, 'PROGRAMADA', '2026-10-07 14:05:00', 'recepcion.canaveral'),
    (123, NULL, 'PROGRAMADA', '2026-10-08 02:25:00', 'recepcion.canaveral'),
    (104, NULL, 'PROGRAMADA', '2026-10-08 05:15:00', 'recepcion.piedecuesta'),
    (101, NULL, 'PROGRAMADA', '2026-10-08 07:15:00', 'recepcion.piedecuesta'),
    (78, 'PROGRAMADA', 'ATENDIDA', '2026-10-08 07:40:00', 'rduarte'),
    (105, NULL, 'PROGRAMADA', '2026-10-08 07:50:00', 'recepcion.canaveral'),
    (79, 'PROGRAMADA', 'ATENDIDA', '2026-10-08 08:20:00', 'acastillo'),
    (81, 'PROGRAMADA', 'CONFIRMADA', '2026-10-08 09:39:00', 'paciente.llamada'),
    (119, NULL, 'PROGRAMADA', '2026-10-08 11:25:00', 'recepcion.piedecuesta'),
    (125, NULL, 'PROGRAMADA', '2026-10-08 11:50:00', 'recepcion.canaveral'),
    (80, 'CONFIRMADA', 'ATENDIDA', '2026-10-08 14:30:00', 'lgomez'),
    (102, NULL, 'PROGRAMADA', '2026-10-09 01:50:00', 'recepcion.canaveral'),
    (81, 'CONFIRMADA', 'ATENDIDA', '2026-10-09 07:50:00', 'svillamizar'),
    (135, NULL, 'PROGRAMADA', '2026-10-09 13:05:00', 'recepcion.piedecuesta'),
    (113, NULL, 'PROGRAMADA', '2026-10-10 03:25:00', 'recepcion.giron'),
    (133, NULL, 'PROGRAMADA', '2026-10-10 05:25:00', 'recepcion.cabecera'),
    (99, NULL, 'PROGRAMADA', '2026-10-10 07:50:00', 'recepcion.cabecera'),
    (144, NULL, 'PROGRAMADA', '2026-10-10 08:50:00', 'recepcion.giron'),
    (116, NULL, 'PROGRAMADA', '2026-10-10 10:05:00', 'recepcion.cabecera'),
    (93, NULL, 'PROGRAMADA', '2026-10-10 13:40:00', 'recepcion.cabecera'),
    (107, NULL, 'PROGRAMADA', '2026-10-11 09:40:00', 'recepcion.piedecuesta'),
    (83, 'PROGRAMADA', 'CONFIRMADA', '2026-10-11 09:51:00', 'paciente.llamada'),
    (118, NULL, 'PROGRAMADA', '2026-10-11 10:40:00', 'recepcion.piedecuesta'),
    (108, NULL, 'PROGRAMADA', '2026-10-11 11:15:00', 'recepcion.piedecuesta'),
    (112, NULL, 'PROGRAMADA', '2026-10-12 06:25:00', 'recepcion.giron'),
    (83, 'CONFIRMADA', 'ATENDIDA', '2026-10-12 07:20:00', 'dquintero'),
    (110, NULL, 'PROGRAMADA', '2026-10-12 07:40:00', 'recepcion.canaveral'),
    (128, NULL, 'PROGRAMADA', '2026-10-12 09:25:00', 'recepcion.cabecera'),
    (87, 'PROGRAMADA', 'CONFIRMADA', '2026-10-12 09:44:00', 'paciente.llamada'),
    (131, NULL, 'PROGRAMADA', '2026-10-13 07:05:00', 'recepcion.piedecuesta'),
    (90, 'PROGRAMADA', 'CONFIRMADA', '2026-10-13 09:04:00', 'paciente.llamada'),
    (129, NULL, 'PROGRAMADA', '2026-10-13 10:05:00', 'recepcion.cabecera'),
    (84, 'PROGRAMADA', 'ATENDIDA', '2026-10-13 13:50:00', 'pmendez'),
    (85, 'PROGRAMADA', 'ATENDIDA', '2026-10-13 14:30:00', 'pmendez'),
    (86, 'PROGRAMADA', 'ATENDIDA', '2026-10-13 14:40:00', 'svillamizar'),
    (87, 'CONFIRMADA', 'ATENDIDA', '2026-10-13 15:20:00', 'pmendez'),
    (153, NULL, 'PROGRAMADA', '2026-10-14 04:40:00', 'recepcion.piedecuesta'),
    (100, NULL, 'PROGRAMADA', '2026-10-14 04:50:00', 'recepcion.canaveral'),
    (106, NULL, 'PROGRAMADA', '2026-10-14 05:25:00', 'recepcion.canaveral');

INSERT INTO appointment_status_history (appointment_id, old_status, new_status, changed_at, changed_by) VALUES
    (151, NULL, 'PROGRAMADA', '2026-10-14 05:50:00', 'recepcion.cabecera'),
    (111, NULL, 'PROGRAMADA', '2026-10-14 06:40:00', 'recepcion.giron'),
    (88, 'PROGRAMADA', 'ATENDIDA', '2026-10-14 07:20:00', 'crincon'),
    (89, 'PROGRAMADA', 'ATENDIDA', '2026-10-14 08:00:00', 'crincon'),
    (90, 'CONFIRMADA', 'NO_ASISTIO', '2026-10-14 08:30:00', 'recepcion.canaveral'),
    (91, 'PROGRAMADA', 'CONFIRMADA', '2026-10-14 09:39:00', 'paciente.llamada'),
    (94, 'PROGRAMADA', 'CONFIRMADA', '2026-10-14 09:44:00', 'paciente.llamada'),
    (93, 'PROGRAMADA', 'CONFIRMADA', '2026-10-14 09:46:00', 'paciente.llamada'),
    (115, NULL, 'PROGRAMADA', '2026-10-14 09:50:00', 'recepcion.cabecera'),
    (142, NULL, 'PROGRAMADA', '2026-10-14 09:50:00', 'recepcion.cabecera'),
    (92, 'PROGRAMADA', 'CONFIRMADA', '2026-10-14 09:51:00', 'paciente.llamada'),
    (126, NULL, 'PROGRAMADA', '2026-10-14 10:50:00', 'recepcion.canaveral'),
    (97, NULL, 'PROGRAMADA', '2026-10-15 02:05:00', 'recepcion.cabecera'),
    (91, 'CONFIRMADA', 'ATENDIDA', '2026-10-15 07:20:00', 'acastillo'),
    (92, 'CONFIRMADA', 'ATENDIDA', '2026-10-15 08:00:00', 'acastillo'),
    (95, 'PROGRAMADA', 'CONFIRMADA', '2026-10-15 09:14:00', 'paciente.llamada'),
    (93, 'CONFIRMADA', 'ATENDIDA', '2026-10-15 13:30:00', 'lgomez'),
    (94, 'CONFIRMADA', 'ATENDIDA', '2026-10-15 14:20:00', 'lgomez'),
    (136, NULL, 'PROGRAMADA', '2026-10-15 14:25:00', 'recepcion.piedecuesta'),
    (149, NULL, 'PROGRAMADA', '2026-10-16 01:25:00', 'recepcion.giron'),
    (95, 'CONFIRMADA', 'ATENDIDA', '2026-10-16 07:50:00', 'acastillo'),
    (134, NULL, 'PROGRAMADA', '2026-10-16 08:15:00', 'recepcion.piedecuesta'),
    (96, 'PROGRAMADA', 'ATENDIDA', '2026-10-16 13:40:00', 'lgomez'),
    (98, 'PROGRAMADA', 'CANCELADA', '2026-10-16 15:07:00', 'recepcion.cabecera'),
    (174, NULL, 'PROGRAMADA', '2026-10-17 08:15:00', 'recepcion.cabecera'),
    (166, NULL, 'PROGRAMADA', '2026-10-17 08:50:00', 'recepcion.cabecera'),
    (140, NULL, 'PROGRAMADA', '2026-10-17 12:05:00', 'recepcion.cabecera'),
    (114, NULL, 'PROGRAMADA', '2026-10-17 12:50:00', 'recepcion.cabecera'),
    (122, NULL, 'PROGRAMADA', '2026-10-18 06:40:00', 'recepcion.canaveral'),
    (117, NULL, 'PROGRAMADA', '2026-10-18 08:05:00', 'recepcion.piedecuesta'),
    (97, 'PROGRAMADA', 'CANCELADA', '2026-10-18 11:20:00', 'recepcion.cabecera'),
    (137, NULL, 'PROGRAMADA', '2026-10-18 12:40:00', 'recepcion.cabecera'),
    (169, NULL, 'PROGRAMADA', '2026-10-19 04:15:00', 'recepcion.cabecera'),
    (167, NULL, 'PROGRAMADA', '2026-10-19 05:50:00', 'recepcion.cabecera'),
    (106, 'PROGRAMADA', 'CONFIRMADA', '2026-10-19 09:04:00', 'paciente.llamada'),
    (104, 'PROGRAMADA', 'CONFIRMADA', '2026-10-19 09:41:00', 'paciente.llamada'),
    (103, 'PROGRAMADA', 'CONFIRMADA', '2026-10-19 09:47:00', 'paciente.llamada'),
    (107, 'PROGRAMADA', 'CONFIRMADA', '2026-10-19 09:50:00', 'paciente.llamada'),
    (105, 'PROGRAMADA', 'CONFIRMADA', '2026-10-19 09:51:00', 'paciente.llamada'),
    (108, 'PROGRAMADA', 'CONFIRMADA', '2026-10-19 09:54:00', 'paciente.llamada');

INSERT INTO appointment_status_history (appointment_id, old_status, new_status, changed_at, changed_by) VALUES
    (100, 'PROGRAMADA', 'CONFIRMADA', '2026-10-19 09:59:00', 'paciente.llamada'),
    (102, 'PROGRAMADA', 'CANCELADA', '2026-10-19 10:41:00', 'recepcion.canaveral'),
    (99, 'PROGRAMADA', 'ATENDIDA', '2026-10-19 14:10:00', 'lgomez'),
    (100, 'CONFIRMADA', 'ATENDIDA', '2026-10-20 07:20:00', 'acastillo'),
    (101, 'PROGRAMADA', 'ATENDIDA', '2026-10-20 07:40:00', 'dquintero'),
    (139, NULL, 'PROGRAMADA', '2026-10-20 07:50:00', 'recepcion.piedecuesta'),
    (104, 'CONFIRMADA', 'ATENDIDA', '2026-10-20 08:10:00', 'dquintero'),
    (103, 'CONFIRMADA', 'ATENDIDA', '2026-10-20 08:20:00', 'asalazar'),
    (105, 'CONFIRMADA', 'ATENDIDA', '2026-10-20 08:30:00', 'acastillo'),
    (106, 'CONFIRMADA', 'ATENDIDA', '2026-10-20 09:00:00', 'asalazar'),
    (116, 'PROGRAMADA', 'CONFIRMADA', '2026-10-20 09:04:00', 'paciente.llamada'),
    (115, 'PROGRAMADA', 'CONFIRMADA', '2026-10-20 09:39:00', 'paciente.llamada'),
    (114, 'PROGRAMADA', 'CONFIRMADA', '2026-10-20 09:44:00', 'paciente.llamada'),
    (111, 'PROGRAMADA', 'CONFIRMADA', '2026-10-20 09:46:00', 'paciente.llamada'),
    (110, 'PROGRAMADA', 'CANCELADA', '2026-10-20 12:56:00', 'recepcion.canaveral'),
    (107, 'CONFIRMADA', 'ATENDIDA', '2026-10-20 13:20:00', 'fardila'),
    (108, 'CONFIRMADA', 'ATENDIDA', '2026-10-20 14:00:00', 'fardila'),
    (109, 'PROGRAMADA', 'ATENDIDA', '2026-10-20 14:20:00', 'fardila'),
    (130, NULL, 'PROGRAMADA', '2026-10-21 01:15:00', 'recepcion.canaveral'),
    (185, NULL, 'PROGRAMADA', '2026-10-21 03:05:00', 'recepcion.canaveral'),
    (145, NULL, 'PROGRAMADA', '2026-10-21 03:50:00', 'recepcion.cabecera'),
    (111, 'CONFIRMADA', 'ATENDIDA', '2026-10-21 08:30:00', 'fardila'),
    (112, 'PROGRAMADA', 'ATENDIDA', '2026-10-21 09:10:00', 'fardila'),
    (113, 'PROGRAMADA', 'ATENDIDA', '2026-10-21 09:30:00', 'fardila'),
    (118, 'PROGRAMADA', 'CONFIRMADA', '2026-10-21 09:36:00', 'paciente.llamada'),
    (117, 'PROGRAMADA', 'CONFIRMADA', '2026-10-21 09:48:00', 'paciente.llamada'),
    (138, NULL, 'PROGRAMADA', '2026-10-21 13:50:00', 'recepcion.cabecera'),
    (114, 'CONFIRMADA', 'ATENDIDA', '2026-10-21 14:30:00', 'lgomez'),
    (115, 'CONFIRMADA', 'ATENDIDA', '2026-10-21 15:00:00', 'lgomez'),
    (116, 'CONFIRMADA', 'ATENDIDA', '2026-10-21 16:10:00', 'lgomez'),
    (194, NULL, 'PROGRAMADA', '2026-10-22 02:05:00', 'recepcion.canaveral'),
    (132, NULL, 'PROGRAMADA', '2026-10-22 05:40:00', 'recepcion.piedecuesta'),
    (126, 'PROGRAMADA', 'CONFIRMADA', '2026-10-22 09:00:00', 'paciente.llamada'),
    (123, 'PROGRAMADA', 'CONFIRMADA', '2026-10-22 09:09:00', 'paciente.llamada'),
    (120, 'PROGRAMADA', 'CONFIRMADA', '2026-10-22 09:17:00', 'paciente.llamada'),
    (124, 'PROGRAMADA', 'CONFIRMADA', '2026-10-22 09:19:00', 'paciente.llamada'),
    (117, 'CONFIRMADA', 'ATENDIDA', '2026-10-22 13:20:00', 'fardila'),
    (118, 'CONFIRMADA', 'ATENDIDA', '2026-10-22 13:40:00', 'fardila'),
    (119, 'PROGRAMADA', 'ATENDIDA', '2026-10-22 14:10:00', 'fardila'),
    (162, NULL, 'PROGRAMADA', '2026-10-23 04:40:00', 'recepcion.giron');

INSERT INTO appointment_status_history (appointment_id, old_status, new_status, changed_at, changed_by) VALUES
    (189, NULL, 'PROGRAMADA', '2026-10-23 04:40:00', 'recepcion.cabecera'),
    (120, 'CONFIRMADA', 'ATENDIDA', '2026-10-23 07:50:00', 'acastillo'),
    (121, 'PROGRAMADA', 'ATENDIDA', '2026-10-23 08:00:00', 'dquintero'),
    (122, 'PROGRAMADA', 'NO_ASISTIO', '2026-10-23 08:30:00', 'recepcion.canaveral'),
    (123, 'CONFIRMADA', 'ATENDIDA', '2026-10-23 08:30:00', 'dquintero'),
    (124, 'CONFIRMADA', 'ATENDIDA', '2026-10-23 09:40:00', 'dquintero'),
    (176, NULL, 'PROGRAMADA', '2026-10-23 10:50:00', 'recepcion.cabecera'),
    (125, 'PROGRAMADA', 'ATENDIDA', '2026-10-23 14:20:00', 'nortega'),
    (126, 'CONFIRMADA', 'ATENDIDA', '2026-10-23 14:40:00', 'nortega'),
    (148, NULL, 'PROGRAMADA', '2026-10-24 07:15:00', 'recepcion.canaveral'),
    (165, NULL, 'PROGRAMADA', '2026-10-24 09:15:00', 'recepcion.cabecera'),
    (156, NULL, 'PROGRAMADA', '2026-10-24 11:25:00', 'recepcion.canaveral'),
    (143, NULL, 'PROGRAMADA', '2026-10-25 05:05:00', 'recepcion.giron'),
    (129, 'PROGRAMADA', 'CONFIRMADA', '2026-10-25 09:27:00', 'paciente.llamada'),
    (127, 'PROGRAMADA', 'CONFIRMADA', '2026-10-25 09:42:00', 'paciente.llamada'),
    (128, 'PROGRAMADA', 'CONFIRMADA', '2026-10-25 09:47:00', 'paciente.llamada'),
    (155, NULL, 'PROGRAMADA', '2026-10-25 10:05:00', 'recepcion.canaveral'),
    (198, NULL, 'PROGRAMADA', '2026-10-25 11:05:00', 'recepcion.cabecera'),
    (187, NULL, 'PROGRAMADA', '2026-10-25 11:50:00', 'recepcion.cabecera'),
    (141, NULL, 'PROGRAMADA', '2026-10-25 14:40:00', 'recepcion.cabecera'),
    (172, NULL, 'PROGRAMADA', '2026-10-26 02:50:00', 'recepcion.piedecuesta'),
    (159, NULL, 'PROGRAMADA', '2026-10-26 03:05:00', 'recepcion.cabecera'),
    (190, NULL, 'PROGRAMADA', '2026-10-26 04:15:00', 'recepcion.cabecera'),
    (177, NULL, 'PROGRAMADA', '2026-10-26 06:40:00', 'recepcion.cabecera'),
    (127, 'CONFIRMADA', 'ATENDIDA', '2026-10-26 07:20:00', 'fardila'),
    (163, NULL, 'PROGRAMADA', '2026-10-26 07:40:00', 'recepcion.canaveral'),
    (135, 'PROGRAMADA', 'CONFIRMADA', '2026-10-26 09:03:00', 'paciente.llamada'),
    (131, 'PROGRAMADA', 'CONFIRMADA', '2026-10-26 09:09:00', 'paciente.llamada'),
    (136, 'PROGRAMADA', 'CONFIRMADA', '2026-10-26 09:12:00', 'paciente.llamada'),
    (132, 'PROGRAMADA', 'CONFIRMADA', '2026-10-26 09:36:00', 'paciente.llamada'),
    (133, 'PROGRAMADA', 'CONFIRMADA', '2026-10-26 09:58:00', 'paciente.llamada'),
    (128, 'CONFIRMADA', 'ATENDIDA', '2026-10-26 13:40:00', 'lgomez'),
    (164, NULL, 'PROGRAMADA', '2026-10-26 13:40:00', 'recepcion.cabecera'),
    (129, 'CONFIRMADA', 'NO_ASISTIO', '2026-10-26 14:50:00', 'recepcion.cabecera'),
    (157, NULL, 'PROGRAMADA', '2026-10-27 01:40:00', 'recepcion.cabecera'),
    (207, NULL, 'PROGRAMADA', '2026-10-27 03:25:00', 'recepcion.cabecera'),
    (158, NULL, 'PROGRAMADA', '2026-10-27 06:15:00', 'recepcion.cabecera'),
    (130, 'PROGRAMADA', 'ATENDIDA', '2026-10-27 07:50:00', 'acastillo'),
    (131, 'CONFIRMADA', 'NO_ASISTIO', '2026-10-27 08:10:00', 'recepcion.piedecuesta'),
    (133, 'CONFIRMADA', 'ATENDIDA', '2026-10-27 08:20:00', 'rduarte');

INSERT INTO appointment_status_history (appointment_id, old_status, new_status, changed_at, changed_by) VALUES
    (132, 'CONFIRMADA', 'ATENDIDA', '2026-10-27 08:30:00', 'dquintero'),
    (137, 'PROGRAMADA', 'CONFIRMADA', '2026-10-27 09:08:00', 'paciente.llamada'),
    (138, 'PROGRAMADA', 'CONFIRMADA', '2026-10-27 09:40:00', 'paciente.llamada'),
    (160, NULL, 'PROGRAMADA', '2026-10-27 13:50:00', 'recepcion.cabecera'),
    (134, 'PROGRAMADA', 'ATENDIDA', '2026-10-27 14:30:00', 'fardila'),
    (135, 'CONFIRMADA', 'ATENDIDA', '2026-10-27 15:00:00', 'fardila'),
    (136, 'CONFIRMADA', 'ATENDIDA', '2026-10-27 15:20:00', 'fardila'),
    (188, NULL, 'PROGRAMADA', '2026-10-28 03:05:00', 'recepcion.giron'),
    (182, NULL, 'PROGRAMADA', '2026-10-28 06:15:00', 'recepcion.cabecera'),
    (147, NULL, 'PROGRAMADA', '2026-10-28 07:40:00', 'recepcion.cabecera'),
    (140, 'PROGRAMADA', 'CANCELADA', '2026-10-28 09:10:00', 'recepcion.cabecera'),
    (141, 'PROGRAMADA', 'CONFIRMADA', '2026-10-28 09:31:00', 'paciente.llamada'),
    (139, 'PROGRAMADA', 'CONFIRMADA', '2026-10-28 09:34:00', 'paciente.llamada'),
    (137, 'CONFIRMADA', 'ATENDIDA', '2026-10-28 14:30:00', 'lgomez'),
    (138, 'CONFIRMADA', 'ATENDIDA', '2026-10-28 15:00:00', 'lgomez'),
    (214, NULL, 'PROGRAMADA', '2026-10-29 02:25:00', 'recepcion.cabecera'),
    (146, NULL, 'PROGRAMADA', '2026-10-29 03:15:00', 'recepcion.canaveral'),
    (152, NULL, 'PROGRAMADA', '2026-10-29 06:40:00', 'recepcion.piedecuesta'),
    (150, NULL, 'PROGRAMADA', '2026-10-29 07:05:00', 'recepcion.canaveral'),
    (186, NULL, 'PROGRAMADA', '2026-10-29 08:15:00', 'recepcion.cabecera'),
    (196, NULL, 'PROGRAMADA', '2026-10-29 08:40:00', 'recepcion.piedecuesta'),
    (144, 'PROGRAMADA', 'CONFIRMADA', '2026-10-29 09:19:00', 'paciente.llamada'),
    (143, 'PROGRAMADA', 'CONFIRMADA', '2026-10-29 09:38:00', 'paciente.llamada'),
    (139, 'CONFIRMADA', 'ATENDIDA', '2026-10-29 13:20:00', 'fardila'),
    (141, 'CONFIRMADA', 'NO_ASISTIO', '2026-10-29 15:00:00', 'recepcion.cabecera'),
    (142, 'PROGRAMADA', 'ATENDIDA', '2026-10-29 15:50:00', 'lgomez'),
    (173, NULL, 'PROGRAMADA', '2026-10-30 01:50:00', 'recepcion.cabecera'),
    (208, NULL, 'PROGRAMADA', '2026-10-30 03:25:00', 'recepcion.canaveral'),
    (154, NULL, 'PROGRAMADA', '2026-10-30 07:15:00', 'recepcion.canaveral'),
    (191, NULL, 'PROGRAMADA', '2026-10-30 07:25:00', 'recepcion.cabecera'),
    (143, 'CONFIRMADA', 'ATENDIDA', '2026-10-30 08:00:00', 'fardila'),
    (171, NULL, 'PROGRAMADA', '2026-10-30 08:25:00', 'recepcion.piedecuesta'),
    (144, 'CONFIRMADA', 'ATENDIDA', '2026-10-30 08:40:00', 'fardila'),
    (178, NULL, 'PROGRAMADA', '2026-10-31 02:50:00', 'recepcion.piedecuesta'),
    (161, NULL, 'PROGRAMADA', '2026-10-31 03:15:00', 'recepcion.giron'),
    (179, NULL, 'PROGRAMADA', '2026-10-31 05:25:00', 'recepcion.cabecera'),
    (202, NULL, 'PROGRAMADA', '2026-10-31 07:40:00', 'recepcion.canaveral'),
    (219, NULL, 'PROGRAMADA', '2026-10-31 10:25:00', 'recepcion.canaveral'),
    (199, NULL, 'PROGRAMADA', '2026-11-01 01:15:00', 'recepcion.piedecuesta'),
    (213, NULL, 'PROGRAMADA', '2026-11-01 04:50:00', 'recepcion.cabecera');

INSERT INTO appointment_status_history (appointment_id, old_status, new_status, changed_at, changed_by) VALUES
    (175, NULL, 'PROGRAMADA', '2026-11-01 08:25:00', 'recepcion.cabecera'),
    (146, 'PROGRAMADA', 'CONFIRMADA', '2026-11-01 09:01:00', 'paciente.llamada'),
    (156, 'PROGRAMADA', 'CONFIRMADA', '2026-11-01 09:02:00', 'paciente.llamada'),
    (153, 'PROGRAMADA', 'CONFIRMADA', '2026-11-01 09:07:00', 'paciente.llamada'),
    (148, 'PROGRAMADA', 'CONFIRMADA', '2026-11-01 09:09:00', 'paciente.llamada'),
    (150, 'PROGRAMADA', 'CONFIRMADA', '2026-11-01 09:31:00', 'paciente.llamada'),
    (154, 'PROGRAMADA', 'CONFIRMADA', '2026-11-01 09:41:00', 'paciente.llamada'),
    (152, 'PROGRAMADA', 'CONFIRMADA', '2026-11-01 09:43:00', 'paciente.llamada'),
    (168, NULL, 'PROGRAMADA', '2026-11-02 02:25:00', 'recepcion.giron'),
    (170, NULL, 'PROGRAMADA', '2026-11-02 04:15:00', 'recepcion.giron'),
    (145, 'PROGRAMADA', 'ATENDIDA', '2026-11-02 07:30:00', 'crincon'),
    (146, 'CONFIRMADA', 'ATENDIDA', '2026-11-02 07:50:00', 'acastillo'),
    (147, 'PROGRAMADA', 'ATENDIDA', '2026-11-02 08:00:00', 'crincon'),
    (148, 'CONFIRMADA', 'ATENDIDA', '2026-11-02 08:00:00', 'dquintero'),
    (149, 'PROGRAMADA', 'ATENDIDA', '2026-11-02 08:00:00', 'fardila'),
    (150, 'CONFIRMADA', 'ATENDIDA', '2026-11-02 08:30:00', 'acastillo'),
    (151, 'PROGRAMADA', 'ATENDIDA', '2026-11-02 08:30:00', 'crincon'),
    (152, 'CONFIRMADA', 'ATENDIDA', '2026-11-02 08:30:00', 'svillamizar'),
    (157, 'PROGRAMADA', 'CONFIRMADA', '2026-11-02 09:28:00', 'paciente.llamada'),
    (159, 'PROGRAMADA', 'CONFIRMADA', '2026-11-02 09:39:00', 'paciente.llamada'),
    (153, 'CONFIRMADA', 'ATENDIDA', '2026-11-02 09:50:00', 'svillamizar'),
    (160, 'PROGRAMADA', 'CONFIRMADA', '2026-11-02 09:55:00', 'paciente.llamada'),
    (216, NULL, 'PROGRAMADA', '2026-11-02 12:15:00', 'recepcion.canaveral'),
    (167, 'PROGRAMADA', 'CANCELADA', '2026-11-02 12:40:00', 'recepcion.cabecera'),
    (154, 'CONFIRMADA', 'ATENDIDA', '2026-11-02 13:20:00', 'nortega'),
    (155, 'PROGRAMADA', 'ATENDIDA', '2026-11-02 14:00:00', 'nortega'),
    (156, 'CONFIRMADA', 'ATENDIDA', '2026-11-02 14:30:00', 'pmendez'),
    (184, NULL, 'PROGRAMADA', '2026-11-03 03:15:00', 'recepcion.canaveral'),
    (218, NULL, 'PROGRAMADA', '2026-11-03 04:25:00', 'recepcion.piedecuesta'),
    (157, 'CONFIRMADA', 'NO_ASISTIO', '2026-11-03 07:30:00', 'recepcion.cabecera'),
    (158, 'PROGRAMADA', 'ATENDIDA', '2026-11-03 08:40:00', 'rduarte'),
    (166, 'PROGRAMADA', 'CONFIRMADA', '2026-11-03 09:01:00', 'paciente.llamada'),
    (161, 'PROGRAMADA', 'CONFIRMADA', '2026-11-03 09:15:00', 'paciente.llamada'),
    (162, 'PROGRAMADA', 'CONFIRMADA', '2026-11-03 09:15:00', 'paciente.llamada'),
    (164, 'PROGRAMADA', 'CONFIRMADA', '2026-11-03 09:19:00', 'paciente.llamada'),
    (159, 'CONFIRMADA', 'ATENDIDA', '2026-11-03 09:20:00', 'rduarte'),
    (165, 'PROGRAMADA', 'CONFIRMADA', '2026-11-03 09:39:00', 'paciente.llamada'),
    (174, 'PROGRAMADA', 'CANCELADA', '2026-11-03 12:27:00', 'recepcion.cabecera'),
    (160, 'CONFIRMADA', 'NO_ASISTIO', '2026-11-03 13:30:00', 'recepcion.cabecera'),
    (197, NULL, 'PROGRAMADA', '2026-11-03 13:40:00', 'recepcion.canaveral');

INSERT INTO appointment_status_history (appointment_id, old_status, new_status, changed_at, changed_by) VALUES
    (221, NULL, 'PROGRAMADA', '2026-11-03 14:05:00', 'recepcion.canaveral'),
    (200, NULL, 'PROGRAMADA', '2026-11-04 05:15:00', 'recepcion.canaveral'),
    (181, NULL, 'PROGRAMADA', '2026-11-04 07:05:00', 'recepcion.canaveral'),
    (161, 'CONFIRMADA', 'ATENDIDA', '2026-11-04 07:40:00', 'fardila'),
    (162, 'CONFIRMADA', 'NO_ASISTIO', '2026-11-04 08:10:00', 'recepcion.giron'),
    (172, 'PROGRAMADA', 'CONFIRMADA', '2026-11-04 09:28:00', 'paciente.llamada'),
    (163, 'PROGRAMADA', 'ATENDIDA', '2026-11-04 13:30:00', 'pmendez'),
    (173, 'PROGRAMADA', 'CANCELADA', '2026-11-04 13:51:00', 'recepcion.cabecera'),
    (164, 'CONFIRMADA', 'ATENDIDA', '2026-11-04 14:00:00', 'lgomez'),
    (165, 'CONFIRMADA', 'ATENDIDA', '2026-11-04 14:30:00', 'lgomez'),
    (166, 'CONFIRMADA', 'ATENDIDA', '2026-11-04 14:50:00', 'lgomez'),
    (180, NULL, 'PROGRAMADA', '2026-11-05 03:40:00', 'recepcion.cabecera'),
    (215, NULL, 'PROGRAMADA', '2026-11-05 05:15:00', 'recepcion.canaveral'),
    (193, NULL, 'PROGRAMADA', '2026-11-05 06:15:00', 'recepcion.giron'),
    (168, 'PROGRAMADA', 'ATENDIDA', '2026-11-05 08:00:00', 'jpabon'),
    (239, NULL, 'PROGRAMADA', '2026-11-05 08:05:00', 'recepcion.cabecera'),
    (169, 'PROGRAMADA', 'NO_ASISTIO', '2026-11-05 08:20:00', 'recepcion.cabecera'),
    (170, 'PROGRAMADA', 'ATENDIDA', '2026-11-05 08:20:00', 'jpabon'),
    (171, 'PROGRAMADA', 'NO_ASISTIO', '2026-11-05 08:30:00', 'recepcion.piedecuesta'),
    (172, 'CONFIRMADA', 'ATENDIDA', '2026-11-05 08:50:00', 'dquintero'),
    (176, 'PROGRAMADA', 'CONFIRMADA', '2026-11-05 09:01:00', 'paciente.llamada'),
    (203, NULL, 'PROGRAMADA', '2026-11-06 04:05:00', 'recepcion.cabecera'),
    (183, NULL, 'PROGRAMADA', '2026-11-06 07:15:00', 'recepcion.cabecera'),
    (175, 'PROGRAMADA', 'ATENDIDA', '2026-11-06 13:50:00', 'lgomez'),
    (176, 'CONFIRMADA', 'ATENDIDA', '2026-11-06 14:10:00', 'lgomez'),
    (185, 'PROGRAMADA', 'CANCELADA', '2026-11-06 15:16:00', 'recepcion.canaveral'),
    (192, NULL, 'PROGRAMADA', '2026-11-07 05:40:00', 'recepcion.giron'),
    (195, NULL, 'PROGRAMADA', '2026-11-07 08:25:00', 'recepcion.canaveral'),
    (237, NULL, 'PROGRAMADA', '2026-11-07 10:50:00', 'recepcion.cabecera'),
    (205, NULL, 'PROGRAMADA', '2026-11-07 11:05:00', 'recepcion.cabecera'),
    (225, NULL, 'PROGRAMADA', '2026-11-07 12:15:00', 'recepcion.canaveral'),
    (233, NULL, 'PROGRAMADA', '2026-11-07 14:40:00', 'recepcion.piedecuesta'),
    (209, NULL, 'PROGRAMADA', '2026-11-08 04:40:00', 'recepcion.canaveral'),
    (204, NULL, 'PROGRAMADA', '2026-11-08 05:05:00', 'recepcion.cabecera'),
    (177, 'PROGRAMADA', 'CONFIRMADA', '2026-11-08 09:02:00', 'paciente.llamada'),
    (181, 'PROGRAMADA', 'CONFIRMADA', '2026-11-08 09:10:00', 'paciente.llamada'),
    (184, 'PROGRAMADA', 'CONFIRMADA', '2026-11-08 09:26:00', 'paciente.llamada'),
    (186, 'PROGRAMADA', 'CONFIRMADA', '2026-11-08 09:43:00', 'paciente.llamada'),
    (182, 'PROGRAMADA', 'CONFIRMADA', '2026-11-08 09:51:00', 'paciente.llamada'),
    (187, 'PROGRAMADA', 'CONFIRMADA', '2026-11-08 09:55:00', 'paciente.llamada');

INSERT INTO appointment_status_history (appointment_id, old_status, new_status, changed_at, changed_by) VALUES
    (230, NULL, 'PROGRAMADA', '2026-11-08 10:50:00', 'recepcion.cabecera'),
    (242, NULL, 'PROGRAMADA', '2026-11-08 12:15:00', 'recepcion.cabecera'),
    (177, 'CONFIRMADA', 'NO_ASISTIO', '2026-11-09 07:50:00', 'recepcion.cabecera'),
    (178, 'PROGRAMADA', 'ATENDIDA', '2026-11-09 08:00:00', 'svillamizar'),
    (179, 'PROGRAMADA', 'ATENDIDA', '2026-11-09 08:00:00', 'asalazar'),
    (180, 'PROGRAMADA', 'ATENDIDA', '2026-11-09 08:00:00', 'crincon'),
    (181, 'CONFIRMADA', 'ATENDIDA', '2026-11-09 08:00:00', 'dquintero'),
    (196, 'PROGRAMADA', 'CANCELADA', '2026-11-09 08:05:00', 'recepcion.piedecuesta'),
    (182, 'CONFIRMADA', 'ATENDIDA', '2026-11-09 08:30:00', 'asalazar'),
    (183, 'PROGRAMADA', 'ATENDIDA', '2026-11-09 09:00:00', 'crincon'),
    (184, 'CONFIRMADA', 'ATENDIDA', '2026-11-09 09:00:00', 'dquintero'),
    (191, 'PROGRAMADA', 'CONFIRMADA', '2026-11-09 09:04:00', 'paciente.llamada'),
    (192, 'PROGRAMADA', 'CONFIRMADA', '2026-11-09 09:20:00', 'paciente.llamada'),
    (188, 'PROGRAMADA', 'CONFIRMADA', '2026-11-09 09:33:00', 'paciente.llamada'),
    (193, 'PROGRAMADA', 'CONFIRMADA', '2026-11-09 09:36:00', 'paciente.llamada'),
    (186, 'CONFIRMADA', 'ATENDIDA', '2026-11-09 09:40:00', 'crincon'),
    (190, 'PROGRAMADA', 'CONFIRMADA', '2026-11-09 09:46:00', 'paciente.llamada'),
    (224, NULL, 'PROGRAMADA', '2026-11-09 12:25:00', 'recepcion.canaveral'),
    (187, 'CONFIRMADA', 'NO_ASISTIO', '2026-11-09 14:10:00', 'recepcion.cabecera'),
    (201, NULL, 'PROGRAMADA', '2026-11-10 02:25:00', 'recepcion.cabecera'),
    (212, NULL, 'PROGRAMADA', '2026-11-10 03:15:00', 'recepcion.cabecera'),
    (210, NULL, 'PROGRAMADA', '2026-11-10 07:25:00', 'recepcion.cabecera'),
    (189, 'PROGRAMADA', 'ATENDIDA', '2026-11-10 08:00:00', 'crincon'),
    (188, 'CONFIRMADA', 'ATENDIDA', '2026-11-10 08:10:00', 'jpabon'),
    (227, NULL, 'PROGRAMADA', '2026-11-10 08:25:00', 'recepcion.piedecuesta'),
    (190, 'CONFIRMADA', 'ATENDIDA', '2026-11-10 08:30:00', 'crincon'),
    (191, 'CONFIRMADA', 'ATENDIDA', '2026-11-10 09:00:00', 'crincon'),
    (194, 'PROGRAMADA', 'CONFIRMADA', '2026-11-10 09:03:00', 'paciente.llamada'),
    (192, 'CONFIRMADA', 'ATENDIDA', '2026-11-10 09:20:00', 'jpabon'),
    (193, 'CONFIRMADA', 'ATENDIDA', '2026-11-10 09:40:00', 'jpabon'),
    (195, 'PROGRAMADA', 'CONFIRMADA', '2026-11-10 09:56:00', 'paciente.llamada'),
    (211, NULL, 'PROGRAMADA', '2026-11-10 11:05:00', 'recepcion.canaveral'),
    (264, NULL, 'PROGRAMADA', '2026-11-11 03:05:00', 'recepcion.canaveral'),
    (267, NULL, 'PROGRAMADA', '2026-11-11 05:05:00', 'recepcion.canaveral'),
    (194, 'CONFIRMADA', 'NO_ASISTIO', '2026-11-11 07:50:00', 'recepcion.canaveral'),
    (195, 'CONFIRMADA', 'ATENDIDA', '2026-11-11 08:20:00', 'dquintero'),
    (229, NULL, 'PROGRAMADA', '2026-11-11 08:25:00', 'recepcion.cabecera'),
    (269, NULL, 'PROGRAMADA', '2026-11-11 09:15:00', 'recepcion.canaveral'),
    (198, 'PROGRAMADA', 'CONFIRMADA', '2026-11-11 09:53:00', 'paciente.llamada'),
    (197, 'PROGRAMADA', 'ATENDIDA', '2026-11-11 13:30:00', 'pmendez');

INSERT INTO appointment_status_history (appointment_id, old_status, new_status, changed_at, changed_by) VALUES
    (250, NULL, 'PROGRAMADA', '2026-11-12 02:05:00', 'recepcion.cabecera'),
    (235, NULL, 'PROGRAMADA', '2026-11-12 03:05:00', 'recepcion.giron'),
    (247, NULL, 'PROGRAMADA', '2026-11-12 03:50:00', 'recepcion.giron'),
    (268, NULL, 'PROGRAMADA', '2026-11-12 08:40:00', 'recepcion.piedecuesta'),
    (202, 'PROGRAMADA', 'CONFIRMADA', '2026-11-12 09:04:00', 'paciente.llamada'),
    (203, 'PROGRAMADA', 'CONFIRMADA', '2026-11-12 09:23:00', 'paciente.llamada'),
    (205, 'PROGRAMADA', 'CONFIRMADA', '2026-11-12 09:30:00', 'paciente.llamada'),
    (204, 'PROGRAMADA', 'CONFIRMADA', '2026-11-12 09:41:00', 'paciente.llamada'),
    (201, 'PROGRAMADA', 'CONFIRMADA', '2026-11-12 09:54:00', 'paciente.llamada'),
    (220, NULL, 'PROGRAMADA', '2026-11-12 10:05:00', 'recepcion.canaveral'),
    (222, NULL, 'PROGRAMADA', '2026-11-12 12:05:00', 'recepcion.canaveral'),
    (198, 'CONFIRMADA', 'ATENDIDA', '2026-11-12 13:20:00', 'lgomez'),
    (232, NULL, 'PROGRAMADA', '2026-11-12 14:50:00', 'recepcion.cabecera'),
    (206, NULL, 'PROGRAMADA', '2026-11-13 06:25:00', 'recepcion.cabecera'),
    (253, NULL, 'PROGRAMADA', '2026-11-13 07:25:00', 'recepcion.cabecera'),
    (199, 'PROGRAMADA', 'ATENDIDA', '2026-11-13 07:40:00', 'svillamizar'),
    (200, 'PROGRAMADA', 'ATENDIDA', '2026-11-13 07:40:00', 'dquintero'),
    (201, 'CONFIRMADA', 'ATENDIDA', '2026-11-13 08:20:00', 'crincon'),
    (202, 'CONFIRMADA', 'ATENDIDA', '2026-11-13 08:20:00', 'dquintero'),
    (203, 'CONFIRMADA', 'ATENDIDA', '2026-11-13 08:50:00', 'crincon'),
    (204, 'CONFIRMADA', 'ATENDIDA', '2026-11-13 09:10:00', 'crincon'),
    (205, 'CONFIRMADA', 'ATENDIDA', '2026-11-13 13:20:00', 'lgomez'),
    (244, NULL, 'PROGRAMADA', '2026-11-14 07:15:00', 'recepcion.cabecera'),
    (228, NULL, 'PROGRAMADA', '2026-11-14 08:15:00', 'recepcion.giron'),
    (236, NULL, 'PROGRAMADA', '2026-11-14 09:50:00', 'recepcion.canaveral'),
    (217, NULL, 'PROGRAMADA', '2026-11-14 10:15:00', 'recepcion.canaveral'),
    (252, NULL, 'PROGRAMADA', '2026-11-14 11:50:00', 'recepcion.canaveral'),
    (243, NULL, 'PROGRAMADA', '2026-11-15 03:40:00', 'recepcion.giron'),
    (207, 'PROGRAMADA', 'CONFIRMADA', '2026-11-15 09:20:00', 'paciente.llamada'),
    (208, 'PROGRAMADA', 'CONFIRMADA', '2026-11-15 09:38:00', 'paciente.llamada'),
    (231, NULL, 'PROGRAMADA', '2026-11-15 10:50:00', 'recepcion.piedecuesta'),
    (223, NULL, 'PROGRAMADA', '2026-11-15 11:50:00', 'recepcion.canaveral'),
    (240, NULL, 'PROGRAMADA', '2026-11-15 12:05:00', 'recepcion.canaveral'),
    (263, NULL, 'PROGRAMADA', '2026-11-16 05:40:00', 'recepcion.cabecera'),
    (265, NULL, 'PROGRAMADA', '2026-11-16 05:50:00', 'recepcion.cabecera'),
    (258, NULL, 'PROGRAMADA', '2026-11-16 06:15:00', 'recepcion.canaveral'),
    (251, NULL, 'PROGRAMADA', '2026-11-16 06:50:00', 'recepcion.cabecera'),
    (206, 'PROGRAMADA', 'ATENDIDA', '2026-11-16 07:20:00', 'asalazar'),
    (207, 'CONFIRMADA', 'ATENDIDA', '2026-11-16 07:40:00', 'asalazar'),
    (208, 'CONFIRMADA', 'ATENDIDA', '2026-11-16 07:40:00', 'dquintero');

INSERT INTO appointment_status_history (appointment_id, old_status, new_status, changed_at, changed_by) VALUES
    (209, 'PROGRAMADA', 'ATENDIDA', '2026-11-16 08:10:00', 'dquintero'),
    (212, 'PROGRAMADA', 'CONFIRMADA', '2026-11-16 09:46:00', 'paciente.llamada'),
    (270, NULL, 'PROGRAMADA', '2026-11-16 10:05:00', 'recepcion.cabecera'),
    (210, 'PROGRAMADA', 'ATENDIDA', '2026-11-16 13:20:00', 'jpabon'),
    (211, 'PROGRAMADA', 'NO_ASISTIO', '2026-11-16 14:30:00', 'recepcion.canaveral'),
    (246, NULL, 'PROGRAMADA', '2026-11-17 01:50:00', 'recepcion.giron'),
    (277, NULL, 'PROGRAMADA', '2026-11-17 03:25:00', 'recepcion.cabecera'),
    (226, NULL, 'PROGRAMADA', '2026-11-17 07:25:00', 'recepcion.giron'),
    (212, 'CONFIRMADA', 'ATENDIDA', '2026-11-17 08:10:00', 'rduarte'),
    (213, 'PROGRAMADA', 'ATENDIDA', '2026-11-17 08:30:00', 'crincon'),
    (214, 'PROGRAMADA', 'ATENDIDA', '2026-11-17 09:10:00', 'crincon'),
    (215, 'PROGRAMADA', 'CONFIRMADA', '2026-11-17 09:37:00', 'paciente.llamada'),
    (219, 'PROGRAMADA', 'CANCELADA', '2026-11-17 09:37:00', 'recepcion.canaveral'),
    (283, NULL, 'PROGRAMADA', '2026-11-18 06:25:00', 'recepcion.canaveral'),
    (262, NULL, 'PROGRAMADA', '2026-11-18 07:50:00', 'recepcion.piedecuesta'),
    (215, 'CONFIRMADA', 'ATENDIDA', '2026-11-18 08:30:00', 'dquintero'),
    (218, 'PROGRAMADA', 'CONFIRMADA', '2026-11-18 09:12:00', 'paciente.llamada'),
    (216, 'PROGRAMADA', 'NO_ASISTIO', '2026-11-18 13:30:00', 'recepcion.canaveral'),
    (217, 'PROGRAMADA', 'ATENDIDA', '2026-11-18 14:00:00', 'nortega'),
    (218, 'CONFIRMADA', 'ATENDIDA', '2026-11-19 08:20:00', 'dquintero'),
    (220, 'PROGRAMADA', 'CONFIRMADA', '2026-11-19 09:00:00', 'paciente.llamada'),
    (222, 'PROGRAMADA', 'CONFIRMADA', '2026-11-19 09:13:00', 'paciente.llamada'),
    (289, NULL, 'PROGRAMADA', '2026-11-19 09:50:00', 'recepcion.cabecera'),
    (256, NULL, 'PROGRAMADA', '2026-11-19 10:05:00', 'recepcion.cabecera'),
    (221, 'PROGRAMADA', 'CANCELADA', '2026-11-19 12:16:00', 'recepcion.canaveral'),
    (287, NULL, 'PROGRAMADA', '2026-11-20 02:15:00', 'recepcion.cabecera'),
    (220, 'CONFIRMADA', 'ATENDIDA', '2026-11-20 14:10:00', 'nortega'),
    (222, 'CONFIRMADA', 'ATENDIDA', '2026-11-20 15:10:00', 'nortega'),
    (241, NULL, 'PROGRAMADA', '2026-11-21 07:25:00', 'recepcion.canaveral'),
    (288, NULL, 'PROGRAMADA', '2026-11-21 08:15:00', 'recepcion.cabecera'),
    (293, NULL, 'PROGRAMADA', '2026-11-21 09:50:00', 'recepcion.piedecuesta'),
    (234, NULL, 'PROGRAMADA', '2026-11-22 07:25:00', 'recepcion.giron'),
    (224, 'PROGRAMADA', 'CONFIRMADA', '2026-11-22 09:04:00', 'paciente.llamada'),
    (238, NULL, 'PROGRAMADA', '2026-11-22 09:15:00', 'recepcion.canaveral'),
    (225, 'PROGRAMADA', 'CONFIRMADA', '2026-11-22 09:39:00', 'paciente.llamada'),
    (223, 'PROGRAMADA', 'CONFIRMADA', '2026-11-22 09:48:00', 'paciente.llamada'),
    (274, NULL, 'PROGRAMADA', '2026-11-22 12:15:00', 'recepcion.canaveral'),
    (291, NULL, 'PROGRAMADA', '2026-11-23 07:25:00', 'recepcion.piedecuesta'),
    (226, 'PROGRAMADA', 'CONFIRMADA', '2026-11-23 09:04:00', 'paciente.llamada'),
    (231, 'PROGRAMADA', 'CONFIRMADA', '2026-11-23 09:06:00', 'paciente.llamada');

INSERT INTO appointment_status_history (appointment_id, old_status, new_status, changed_at, changed_by) VALUES
    (232, 'PROGRAMADA', 'CONFIRMADA', '2026-11-23 09:07:00', 'paciente.llamada'),
    (228, 'PROGRAMADA', 'CONFIRMADA', '2026-11-23 09:29:00', 'paciente.llamada'),
    (227, 'PROGRAMADA', 'CONFIRMADA', '2026-11-23 09:33:00', 'paciente.llamada'),
    (230, 'PROGRAMADA', 'CONFIRMADA', '2026-11-23 09:39:00', 'paciente.llamada'),
    (233, 'PROGRAMADA', 'CONFIRMADA', '2026-11-23 09:50:00', 'paciente.llamada'),
    (248, NULL, 'PROGRAMADA', '2026-11-23 11:05:00', 'recepcion.cabecera'),
    (245, NULL, 'PROGRAMADA', '2026-11-23 12:05:00', 'recepcion.cabecera'),
    (272, NULL, 'PROGRAMADA', '2026-11-23 12:05:00', 'recepcion.cabecera'),
    (244, 'PROGRAMADA', 'CANCELADA', '2026-11-23 13:38:00', 'recepcion.cabecera'),
    (223, 'CONFIRMADA', 'ATENDIDA', '2026-11-23 14:30:00', 'nortega'),
    (224, 'CONFIRMADA', 'NO_ASISTIO', '2026-11-23 15:00:00', 'recepcion.canaveral'),
    (225, 'CONFIRMADA', 'ATENDIDA', '2026-11-23 15:10:00', 'nortega'),
    (234, 'PROGRAMADA', 'CANCELADA', '2026-11-23 16:21:00', 'recepcion.giron'),
    (226, 'CONFIRMADA', 'ATENDIDA', '2026-11-24 08:00:00', 'jpabon'),
    (227, 'CONFIRMADA', 'ATENDIDA', '2026-11-24 08:20:00', 'dquintero'),
    (228, 'CONFIRMADA', 'ATENDIDA', '2026-11-24 09:00:00', 'jpabon'),
    (240, 'PROGRAMADA', 'CONFIRMADA', '2026-11-24 09:13:00', 'paciente.llamada'),
    (235, 'PROGRAMADA', 'CONFIRMADA', '2026-11-24 09:44:00', 'paciente.llamada'),
    (241, 'PROGRAMADA', 'CONFIRMADA', '2026-11-24 09:50:00', 'paciente.llamada'),
    (229, 'PROGRAMADA', 'ATENDIDA', '2026-11-24 13:30:00', 'svillamizar'),
    (230, 'CONFIRMADA', 'ATENDIDA', '2026-11-24 14:20:00', 'svillamizar'),
    (231, 'CONFIRMADA', 'ATENDIDA', '2026-11-24 14:30:00', 'fardila'),
    (233, 'CONFIRMADA', 'ATENDIDA', '2026-11-24 14:50:00', 'fardila'),
    (232, 'CONFIRMADA', 'ATENDIDA', '2026-11-24 15:00:00', 'svillamizar'),
    (261, NULL, 'PROGRAMADA', '2026-11-25 05:25:00', 'recepcion.giron'),
    (249, NULL, 'PROGRAMADA', '2026-11-25 07:25:00', 'recepcion.giron'),
    (235, 'CONFIRMADA', 'ATENDIDA', '2026-11-25 09:20:00', 'fardila'),
    (243, 'PROGRAMADA', 'CONFIRMADA', '2026-11-25 09:54:00', 'paciente.llamada'),
    (245, 'PROGRAMADA', 'CONFIRMADA', '2026-11-25 09:58:00', 'paciente.llamada'),
    (276, NULL, 'PROGRAMADA', '2026-11-25 11:40:00', 'recepcion.canaveral'),
    (236, 'PROGRAMADA', 'ATENDIDA', '2026-11-25 13:20:00', 'pmendez'),
    (237, 'PROGRAMADA', 'ATENDIDA', '2026-11-25 13:20:00', 'lgomez'),
    (238, 'PROGRAMADA', 'NO_ASISTIO', '2026-11-25 13:30:00', 'recepcion.canaveral'),
    (240, 'CONFIRMADA', 'ATENDIDA', '2026-11-25 13:40:00', 'nortega'),
    (239, 'PROGRAMADA', 'NO_ASISTIO', '2026-11-25 13:50:00', 'recepcion.cabecera'),
    (241, 'CONFIRMADA', 'ATENDIDA', '2026-11-25 14:00:00', 'pmendez'),
    (242, 'PROGRAMADA', 'ATENDIDA', '2026-11-25 14:00:00', 'lgomez'),
    (257, NULL, 'PROGRAMADA', '2026-11-26 01:50:00', 'recepcion.cabecera'),
    (259, NULL, 'PROGRAMADA', '2026-11-26 05:05:00', 'recepcion.piedecuesta'),
    (243, 'CONFIRMADA', 'ATENDIDA', '2026-11-26 08:00:00', 'jpabon');

INSERT INTO appointment_status_history (appointment_id, old_status, new_status, changed_at, changed_by) VALUES
    (266, NULL, 'PROGRAMADA', '2026-11-26 08:05:00', 'recepcion.piedecuesta'),
    (247, 'PROGRAMADA', 'CANCELADA', '2026-11-26 08:59:00', 'recepcion.giron'),
    (248, 'PROGRAMADA', 'CONFIRMADA', '2026-11-26 09:16:00', 'paciente.llamada'),
    (273, NULL, 'PROGRAMADA', '2026-11-26 12:40:00', 'recepcion.cabecera'),
    (245, 'CONFIRMADA', 'ATENDIDA', '2026-11-26 14:30:00', 'lgomez'),
    (246, 'PROGRAMADA', 'ATENDIDA', '2026-11-27 07:40:00', 'fardila'),
    (255, NULL, 'PROGRAMADA', '2026-11-27 08:25:00', 'recepcion.cabecera'),
    (275, NULL, 'PROGRAMADA', '2026-11-27 09:05:00', 'recepcion.canaveral'),
    (254, NULL, 'PROGRAMADA', '2026-11-27 10:05:00', 'recepcion.cabecera'),
    (248, 'CONFIRMADA', 'ATENDIDA', '2026-11-27 14:20:00', 'lgomez'),
    (282, NULL, 'PROGRAMADA', '2026-11-28 05:50:00', 'recepcion.cabecera'),
    (260, NULL, 'PROGRAMADA', '2026-11-28 07:40:00', 'recepcion.canaveral'),
    (271, NULL, 'PROGRAMADA', '2026-11-28 11:15:00', 'recepcion.canaveral'),
    (284, NULL, 'PROGRAMADA', '2026-11-29 04:25:00', 'recepcion.canaveral'),
    (290, NULL, 'PROGRAMADA', '2026-11-29 05:40:00', 'recepcion.canaveral'),
    (286, NULL, 'PROGRAMADA', '2026-11-29 07:40:00', 'recepcion.cabecera'),
    (281, NULL, 'PROGRAMADA', '2026-11-29 07:50:00', 'recepcion.canaveral'),
    (251, 'PROGRAMADA', 'CONFIRMADA', '2026-11-29 09:00:00', 'paciente.llamada'),
    (253, 'PROGRAMADA', 'CONFIRMADA', '2026-11-29 09:08:00', 'paciente.llamada'),
    (250, 'PROGRAMADA', 'CONFIRMADA', '2026-11-29 09:21:00', 'paciente.llamada'),
    (255, 'PROGRAMADA', 'CONFIRMADA', '2026-11-29 09:26:00', 'paciente.llamada'),
    (252, 'PROGRAMADA', 'CONFIRMADA', '2026-11-29 09:36:00', 'paciente.llamada'),
    (249, 'PROGRAMADA', 'CONFIRMADA', '2026-11-29 09:41:00', 'paciente.llamada'),
    (256, 'PROGRAMADA', 'CONFIRMADA', '2026-11-29 09:55:00', 'paciente.llamada'),
    (294, NULL, 'PROGRAMADA', '2026-11-29 11:50:00', 'recepcion.piedecuesta'),
    (280, NULL, 'PROGRAMADA', '2026-11-30 06:25:00', 'recepcion.cabecera'),
    (249, 'CONFIRMADA', 'NO_ASISTIO', '2026-11-30 07:30:00', 'recepcion.giron'),
    (250, 'CONFIRMADA', 'ATENDIDA', '2026-11-30 08:30:00', 'crincon'),
    (269, 'PROGRAMADA', 'CONFIRMADA', '2026-11-30 09:07:00', 'paciente.llamada'),
    (270, 'PROGRAMADA', 'CONFIRMADA', '2026-11-30 09:15:00', 'paciente.llamada'),
    (251, 'CONFIRMADA', 'ATENDIDA', '2026-11-30 09:30:00', 'crincon'),
    (262, 'PROGRAMADA', 'CONFIRMADA', '2026-11-30 09:36:00', 'paciente.llamada'),
    (258, 'PROGRAMADA', 'CONFIRMADA', '2026-11-30 09:37:00', 'paciente.llamada'),
    (271, 'PROGRAMADA', 'CONFIRMADA', '2026-11-30 09:40:00', 'paciente.llamada'),
    (268, 'PROGRAMADA', 'CONFIRMADA', '2026-11-30 09:44:00', 'paciente.llamada'),
    (259, 'PROGRAMADA', 'CONFIRMADA', '2026-11-30 09:51:00', 'paciente.llamada'),
    (263, 'PROGRAMADA', 'CONFIRMADA', '2026-11-30 09:58:00', 'paciente.llamada'),
    (252, 'CONFIRMADA', 'ATENDIDA', '2026-11-30 13:20:00', 'nortega'),
    (253, 'CONFIRMADA', 'ATENDIDA', '2026-11-30 13:40:00', 'jpabon'),
    (279, NULL, 'PROGRAMADA', '2026-12-01 08:05:00', 'recepcion.canaveral');

INSERT INTO appointment_status_history (appointment_id, old_status, new_status, changed_at, changed_by) VALUES
    (296, NULL, 'PROGRAMADA', '2026-12-01 12:15:00', 'recepcion.canaveral'),
    (285, NULL, 'PROGRAMADA', '2026-12-02 03:05:00', 'recepcion.canaveral'),
    (278, NULL, 'PROGRAMADA', '2026-12-02 06:05:00', 'recepcion.canaveral'),
    (275, 'PROGRAMADA', 'CONFIRMADA', '2026-12-03 09:50:00', 'paciente.llamada'),
    (292, NULL, 'PROGRAMADA', '2026-12-05 04:05:00', 'recepcion.canaveral'),
    (281, 'PROGRAMADA', 'CANCELADA', '2026-12-05 10:58:00', 'recepcion.canaveral'),
    (280, 'PROGRAMADA', 'CANCELADA', '2026-12-05 12:37:00', 'recepcion.cabecera'),
    (283, 'PROGRAMADA', 'CONFIRMADA', '2026-12-06 09:44:00', 'paciente.llamada'),
    (295, NULL, 'PROGRAMADA', '2026-12-07 04:50:00', 'recepcion.canaveral'),
    (285, 'PROGRAMADA', 'CONFIRMADA', '2026-12-07 09:27:00', 'paciente.llamada'),
    (288, 'PROGRAMADA', 'CANCELADA', '2026-12-07 15:05:00', 'recepcion.cabecera'),
    (287, 'PROGRAMADA', 'CONFIRMADA', '2026-12-08 09:37:00', 'paciente.llamada'),
    (292, 'PROGRAMADA', 'CONFIRMADA', '2026-12-09 09:05:00', 'paciente.llamada'),
    (294, 'PROGRAMADA', 'CONFIRMADA', '2026-12-09 09:34:00', 'paciente.llamada'),
    (293, 'PROGRAMADA', 'CONFIRMADA', '2026-12-09 09:52:00', 'paciente.llamada'),
    (290, 'PROGRAMADA', 'CONFIRMADA', '2026-12-09 09:53:00', 'paciente.llamada');

-- ---------------------------------------------------------------------
-- Recordatorios (la cita del 1 de diciembre que ya tiene uno no recibe otro del evento E-2)
-- ---------------------------------------------------------------------
-- La última fila es un duplicado que se borra en la sección de DELETE.
INSERT INTO reminders (appointment_id, channel, scheduled_for, status, sent_at) VALUES
    (1, 'SMS', '2026-08-31', 'ENVIADO', '2026-08-31 08:09:00'),
    (2, 'SMS', '2026-08-31', 'ENVIADO', '2026-08-31 08:13:00'),
    (3, 'WHATSAPP', '2026-08-31', 'ENVIADO', '2026-08-31 08:33:00'),
    (4, 'WHATSAPP', '2026-08-31', 'ENVIADO', '2026-08-31 08:29:00'),
    (5, 'SMS', '2026-08-31', 'ENVIADO', '2026-08-31 08:54:00'),
    (6, 'WHATSAPP', '2026-08-31', 'ENVIADO', '2026-08-31 08:07:00'),
    (7, 'WHATSAPP', '2026-09-01', 'ENVIADO', '2026-09-01 08:58:00'),
    (8, 'CORREO', '2026-09-01', 'ENVIADO', '2026-09-01 08:43:00'),
    (9, 'CORREO', '2026-09-01', 'ENVIADO', '2026-09-01 08:23:00'),
    (10, 'SMS', '2026-09-01', 'ENVIADO', '2026-09-01 08:18:00'),
    (14, 'CORREO', '2026-09-02', 'ENVIADO', '2026-09-02 08:49:00'),
    (17, 'SMS', '2026-09-06', 'ENVIADO', '2026-09-06 08:23:00'),
    (19, 'WHATSAPP', '2026-09-09', 'ENVIADO', '2026-09-09 08:29:00'),
    (20, 'WHATSAPP', '2026-09-09', 'FALLIDO', NULL),
    (21, 'SMS', '2026-09-10', 'ENVIADO', '2026-09-10 08:18:00'),
    (23, 'WHATSAPP', '2026-09-10', 'ENVIADO', '2026-09-10 08:07:00'),
    (24, 'WHATSAPP', '2026-09-13', 'ENVIADO', '2026-09-13 08:03:00'),
    (28, 'WHATSAPP', '2026-09-13', 'ENVIADO', '2026-09-13 08:07:00'),
    (29, 'WHATSAPP', '2026-09-15', 'ENVIADO', '2026-09-15 08:57:00'),
    (31, 'WHATSAPP', '2026-09-15', 'ENVIADO', '2026-09-15 08:13:00'),
    (32, 'WHATSAPP', '2026-09-16', 'ENVIADO', '2026-09-16 08:53:00'),
    (33, 'WHATSAPP', '2026-09-16', 'ENVIADO', '2026-09-16 08:56:00'),
    (34, 'WHATSAPP', '2026-09-20', 'FALLIDO', NULL),
    (36, 'WHATSAPP', '2026-09-21', 'ENVIADO', '2026-09-21 08:23:00'),
    (38, 'WHATSAPP', '2026-09-21', 'ENVIADO', '2026-09-21 08:34:00'),
    (39, 'CORREO', '2026-09-22', 'ENVIADO', '2026-09-22 08:05:00'),
    (41, 'SMS', '2026-09-22', 'ENVIADO', '2026-09-22 08:28:00'),
    (42, 'WHATSAPP', '2026-09-22', 'ENVIADO', '2026-09-22 08:26:00'),
    (44, 'CORREO', '2026-09-23', 'ENVIADO', '2026-09-23 08:48:00'),
    (47, 'WHATSAPP', '2026-09-23', 'ENVIADO', '2026-09-23 08:19:00'),
    (48, 'WHATSAPP', '2026-09-23', 'FALLIDO', NULL),
    (51, 'WHATSAPP', '2026-09-23', 'ENVIADO', '2026-09-23 08:21:00'),
    (52, 'CORREO', '2026-09-23', 'ENVIADO', '2026-09-23 08:53:00'),
    (53, 'WHATSAPP', '2026-09-23', 'ENVIADO', '2026-09-23 08:31:00'),
    (54, 'SMS', '2026-09-24', 'ENVIADO', '2026-09-24 08:58:00'),
    (55, 'WHATSAPP', '2026-09-27', 'ENVIADO', '2026-09-27 08:37:00'),
    (57, 'WHATSAPP', '2026-09-28', 'ENVIADO', '2026-09-28 08:13:00'),
    (58, 'SMS', '2026-09-28', 'ENVIADO', '2026-09-28 08:41:00'),
    (59, 'WHATSAPP', '2026-09-29', 'ENVIADO', '2026-09-29 08:15:00'),
    (60, 'WHATSAPP', '2026-09-29', 'ENVIADO', '2026-09-29 08:55:00');

INSERT INTO reminders (appointment_id, channel, scheduled_for, status, sent_at) VALUES
    (61, 'SMS', '2026-09-30', 'FALLIDO', NULL),
    (63, 'SMS', '2026-09-30', 'ENVIADO', '2026-09-30 08:48:00'),
    (66, 'WHATSAPP', '2026-10-01', 'ENVIADO', '2026-10-01 08:36:00'),
    (70, 'SMS', '2026-10-04', 'FALLIDO', NULL),
    (72, 'WHATSAPP', '2026-10-05', 'ENVIADO', '2026-10-05 08:08:00'),
    (74, 'WHATSAPP', '2026-10-05', 'ENVIADO', '2026-10-05 08:44:00'),
    (76, 'SMS', '2026-10-06', 'ENVIADO', '2026-10-06 08:25:00'),
    (77, 'SMS', '2026-10-06', 'ENVIADO', '2026-10-06 08:11:00'),
    (78, 'WHATSAPP', '2026-10-07', 'ENVIADO', '2026-10-07 08:20:00'),
    (81, 'WHATSAPP', '2026-10-08', 'ENVIADO', '2026-10-08 08:01:00'),
    (82, 'WHATSAPP', '2026-10-08', 'ENVIADO', '2026-10-08 08:18:00'),
    (84, 'WHATSAPP', '2026-10-12', 'ENVIADO', '2026-10-12 08:30:00'),
    (85, 'CORREO', '2026-10-12', 'ENVIADO', '2026-10-12 08:27:00'),
    (87, 'WHATSAPP', '2026-10-12', 'ENVIADO', '2026-10-12 08:55:00'),
    (88, 'WHATSAPP', '2026-10-13', 'FALLIDO', NULL),
    (89, 'SMS', '2026-10-13', 'ENVIADO', '2026-10-13 08:46:00'),
    (90, 'WHATSAPP', '2026-10-13', 'ENVIADO', '2026-10-13 08:31:00'),
    (91, 'WHATSAPP', '2026-10-14', 'ENVIADO', '2026-10-14 08:44:00'),
    (92, 'WHATSAPP', '2026-10-14', 'ENVIADO', '2026-10-14 08:04:00'),
    (97, 'SMS', '2026-10-18', 'ENVIADO', '2026-10-18 08:18:00'),
    (98, 'WHATSAPP', '2026-10-18', 'ENVIADO', '2026-10-18 08:29:00'),
    (101, 'WHATSAPP', '2026-10-19', 'ENVIADO', '2026-10-19 08:38:00'),
    (102, 'WHATSAPP', '2026-10-19', 'FALLIDO', NULL),
    (103, 'CORREO', '2026-10-19', 'ENVIADO', '2026-10-19 08:40:00'),
    (105, 'WHATSAPP', '2026-10-19', 'ENVIADO', '2026-10-19 08:30:00'),
    (106, 'WHATSAPP', '2026-10-19', 'ENVIADO', '2026-10-19 08:03:00'),
    (107, 'CORREO', '2026-10-19', 'FALLIDO', NULL),
    (108, 'WHATSAPP', '2026-10-19', 'FALLIDO', NULL),
    (111, 'SMS', '2026-10-20', 'ENVIADO', '2026-10-20 08:45:00'),
    (112, 'CORREO', '2026-10-20', 'ENVIADO', '2026-10-20 08:09:00'),
    (113, 'WHATSAPP', '2026-10-20', 'ENVIADO', '2026-10-20 08:48:00'),
    (116, 'SMS', '2026-10-20', 'ENVIADO', '2026-10-20 08:07:00'),
    (117, 'SMS', '2026-10-21', 'ENVIADO', '2026-10-21 08:27:00'),
    (118, 'CORREO', '2026-10-21', 'ENVIADO', '2026-10-21 08:09:00'),
    (120, 'WHATSAPP', '2026-10-22', 'ENVIADO', '2026-10-22 08:31:00'),
    (121, 'WHATSAPP', '2026-10-22', 'FALLIDO', NULL),
    (124, 'SMS', '2026-10-22', 'ENVIADO', '2026-10-22 08:36:00'),
    (126, 'WHATSAPP', '2026-10-22', 'ENVIADO', '2026-10-22 08:38:00'),
    (128, 'WHATSAPP', '2026-10-25', 'ENVIADO', '2026-10-25 08:07:00'),
    (129, 'CORREO', '2026-10-25', 'ENVIADO', '2026-10-25 08:44:00');

INSERT INTO reminders (appointment_id, channel, scheduled_for, status, sent_at) VALUES
    (131, 'SMS', '2026-10-26', 'ENVIADO', '2026-10-26 08:59:00'),
    (132, 'SMS', '2026-10-26', 'ENVIADO', '2026-10-26 08:50:00'),
    (133, 'SMS', '2026-10-26', 'ENVIADO', '2026-10-26 08:06:00'),
    (134, 'SMS', '2026-10-26', 'FALLIDO', NULL),
    (135, 'SMS', '2026-10-26', 'ENVIADO', '2026-10-26 08:50:00'),
    (138, 'CORREO', '2026-10-27', 'ENVIADO', '2026-10-27 08:11:00'),
    (139, 'WHATSAPP', '2026-10-28', 'ENVIADO', '2026-10-28 08:59:00'),
    (141, 'WHATSAPP', '2026-10-28', 'ENVIADO', '2026-10-28 08:13:00'),
    (142, 'SMS', '2026-10-28', 'ENVIADO', '2026-10-28 08:16:00'),
    (143, 'SMS', '2026-10-29', 'FALLIDO', NULL),
    (144, 'WHATSAPP', '2026-10-29', 'ENVIADO', '2026-10-29 08:41:00'),
    (145, 'CORREO', '2026-11-01', 'ENVIADO', '2026-11-01 08:33:00'),
    (146, 'WHATSAPP', '2026-11-01', 'FALLIDO', NULL),
    (147, 'WHATSAPP', '2026-11-01', 'ENVIADO', '2026-11-01 08:18:00'),
    (149, 'CORREO', '2026-11-01', 'ENVIADO', '2026-11-01 08:29:00'),
    (150, 'SMS', '2026-11-01', 'ENVIADO', '2026-11-01 08:07:00'),
    (151, 'WHATSAPP', '2026-11-01', 'ENVIADO', '2026-11-01 08:22:00'),
    (154, 'WHATSAPP', '2026-11-01', 'ENVIADO', '2026-11-01 08:31:00'),
    (155, 'WHATSAPP', '2026-11-01', 'ENVIADO', '2026-11-01 08:32:00'),
    (156, 'SMS', '2026-11-01', 'ENVIADO', '2026-11-01 08:19:00'),
    (157, 'SMS', '2026-11-02', 'ENVIADO', '2026-11-02 08:23:00'),
    (158, 'WHATSAPP', '2026-11-02', 'FALLIDO', NULL),
    (159, 'SMS', '2026-11-02', 'ENVIADO', '2026-11-02 08:30:00'),
    (160, 'WHATSAPP', '2026-11-02', 'ENVIADO', '2026-11-02 08:32:00'),
    (162, 'WHATSAPP', '2026-11-03', 'ENVIADO', '2026-11-03 08:59:00'),
    (163, 'WHATSAPP', '2026-11-03', 'ENVIADO', '2026-11-03 08:19:00'),
    (165, 'SMS', '2026-11-03', 'ENVIADO', '2026-11-03 08:40:00'),
    (169, 'WHATSAPP', '2026-11-04', 'ENVIADO', '2026-11-04 08:38:00'),
    (170, 'WHATSAPP', '2026-11-04', 'ENVIADO', '2026-11-04 08:37:00'),
    (172, 'WHATSAPP', '2026-11-04', 'ENVIADO', '2026-11-04 08:33:00'),
    (173, 'SMS', '2026-11-05', 'ENVIADO', '2026-11-05 08:04:00'),
    (176, 'CORREO', '2026-11-05', 'ENVIADO', '2026-11-05 08:47:00'),
    (178, 'WHATSAPP', '2026-11-08', 'FALLIDO', NULL),
    (179, 'WHATSAPP', '2026-11-08', 'ENVIADO', '2026-11-08 08:19:00'),
    (182, 'SMS', '2026-11-08', 'ENVIADO', '2026-11-08 08:28:00'),
    (183, 'CORREO', '2026-11-08', 'ENVIADO', '2026-11-08 08:11:00'),
    (184, 'WHATSAPP', '2026-11-08', 'ENVIADO', '2026-11-08 08:18:00'),
    (186, 'SMS', '2026-11-08', 'ENVIADO', '2026-11-08 08:34:00'),
    (187, 'WHATSAPP', '2026-11-08', 'ENVIADO', '2026-11-08 08:13:00'),
    (189, 'SMS', '2026-11-09', 'ENVIADO', '2026-11-09 08:16:00');

INSERT INTO reminders (appointment_id, channel, scheduled_for, status, sent_at) VALUES
    (190, 'WHATSAPP', '2026-11-09', 'ENVIADO', '2026-11-09 08:14:00'),
    (193, 'SMS', '2026-11-09', 'ENVIADO', '2026-11-09 08:17:00'),
    (195, 'SMS', '2026-11-10', 'ENVIADO', '2026-11-10 08:52:00'),
    (198, 'CORREO', '2026-11-11', 'ENVIADO', '2026-11-11 08:25:00'),
    (201, 'WHATSAPP', '2026-11-12', 'FALLIDO', NULL),
    (202, 'SMS', '2026-11-12', 'ENVIADO', '2026-11-12 08:55:00'),
    (203, 'CORREO', '2026-11-12', 'FALLIDO', NULL),
    (207, 'SMS', '2026-11-15', 'FALLIDO', NULL),
    (208, 'CORREO', '2026-11-15', 'ENVIADO', '2026-11-15 08:46:00'),
    (210, 'WHATSAPP', '2026-11-15', 'ENVIADO', '2026-11-15 08:01:00'),
    (212, 'WHATSAPP', '2026-11-16', 'FALLIDO', NULL),
    (217, 'WHATSAPP', '2026-11-17', 'ENVIADO', '2026-11-17 08:10:00'),
    (220, 'WHATSAPP', '2026-11-19', 'ENVIADO', '2026-11-19 08:59:00'),
    (225, 'WHATSAPP', '2026-11-22', 'ENVIADO', '2026-11-22 08:37:00'),
    (226, 'WHATSAPP', '2026-11-23', 'ENVIADO', '2026-11-23 08:00:00'),
    (227, 'SMS', '2026-11-23', 'ENVIADO', '2026-11-23 08:23:00'),
    (230, 'WHATSAPP', '2026-11-23', 'ENVIADO', '2026-11-23 08:18:00'),
    (231, 'WHATSAPP', '2026-11-23', 'ENVIADO', '2026-11-23 08:01:00'),
    (233, 'CORREO', '2026-11-23', 'ENVIADO', '2026-11-23 08:37:00'),
    (234, 'WHATSAPP', '2026-11-24', 'ENVIADO', '2026-11-24 08:44:00'),
    (235, 'WHATSAPP', '2026-11-24', 'FALLIDO', NULL),
    (238, 'WHATSAPP', '2026-11-24', 'ENVIADO', '2026-11-24 08:35:00'),
    (239, 'SMS', '2026-11-24', 'FALLIDO', NULL),
    (240, 'WHATSAPP', '2026-11-24', 'ENVIADO', '2026-11-24 08:58:00'),
    (242, 'CORREO', '2026-11-24', 'ENVIADO', '2026-11-24 08:55:00'),
    (243, 'CORREO', '2026-11-25', 'ENVIADO', '2026-11-25 08:07:00'),
    (244, 'WHATSAPP', '2026-11-25', 'ENVIADO', '2026-11-25 08:28:00'),
    (245, 'CORREO', '2026-11-25', 'ENVIADO', '2026-11-25 08:36:00'),
    (246, 'WHATSAPP', '2026-11-26', 'ENVIADO', '2026-11-26 08:42:00'),
    (248, 'CORREO', '2026-11-26', 'ENVIADO', '2026-11-26 08:45:00'),
    (249, 'CORREO', '2026-11-29', 'ENVIADO', '2026-11-29 08:41:00'),
    (251, 'SMS', '2026-11-29', 'ENVIADO', '2026-11-29 08:20:00'),
    (253, 'SMS', '2026-11-29', 'ENVIADO', '2026-11-29 08:54:00'),
    (254, 'CORREO', '2026-11-29', 'ENVIADO', '2026-11-29 08:26:00'),
    (255, 'WHATSAPP', '2026-11-29', 'ENVIADO', '2026-11-29 08:31:00'),
    (257, 'WHATSAPP', '2026-11-30', 'PENDIENTE', NULL),
    (1, 'CORREO', '2026-08-31', 'FALLIDO', NULL);

-- ---------------------------------------------------------------------
-- Atenciones (204): una por cada cita ATENDIDA
-- ---------------------------------------------------------------------
INSERT INTO attendances (appointment_id, attended_at, consultation_reason, notes) VALUES
    (1, '2026-09-01 07:10:00', 'Lesiones en piel con picazón', NULL),  -- id 1
    (3, '2026-09-01 07:50:00', 'Acné', NULL),  -- id 2
    (4, '2026-09-01 07:55:00', 'Control de presión arterial', NULL),  -- id 3
    (6, '2026-09-01 08:30:00', 'Lesiones en piel con picazón', NULL),  -- id 4
    (7, '2026-09-02 08:00:00', 'Control de presión arterial', NULL),  -- id 5
    (8, '2026-09-02 13:25:00', 'Control de peso', NULL),  -- id 6
    (9, '2026-09-02 13:45:00', 'Acné', NULL),  -- id 7
    (10, '2026-09-02 14:05:00', 'Control de diabetes', NULL),  -- id 8
    (12, '2026-09-02 15:25:00', 'Dificultad respiratoria', NULL),  -- id 9
    (13, '2026-09-03 07:30:00', 'Control de presión arterial', NULL),  -- id 10
    (14, '2026-09-03 07:40:00', 'Control de presión arterial', NULL),  -- id 11
    (15, '2026-09-07 07:00:00', 'Dolor de espalda', NULL),  -- id 12
    (16, '2026-09-07 07:45:00', 'Control de presión arterial', NULL),  -- id 13
    (18, '2026-09-08 07:50:00', 'Acné', NULL),  -- id 14
    (19, '2026-09-10 07:30:00', 'Control de presión arterial', NULL),  -- id 15
    (20, '2026-09-10 08:40:00', 'Fiebre, tos y dolor de garganta', NULL),  -- id 16
    (21, '2026-09-11 07:00:00', 'Dolor de cabeza', NULL),  -- id 17
    (23, '2026-09-11 08:15:00', 'Control de presión arterial', NULL),  -- id 18
    (26, '2026-09-14 08:30:00', 'Control de peso', NULL),  -- id 19
    (27, '2026-09-14 13:05:00', 'Control de diabetes', NULL),  -- id 20
    (28, '2026-09-14 13:35:00', 'Control de peso', NULL),  -- id 21
    (29, '2026-09-16 07:50:00', 'Revisión de colesterol', NULL),  -- id 22
    (30, '2026-09-16 08:10:00', 'Control de diabetes', NULL),  -- id 23
    (31, '2026-09-16 09:10:00', 'Control de diabetes', NULL),  -- id 24
    (32, '2026-09-17 13:20:00', 'Ardor al orinar', NULL),  -- id 25
    (33, '2026-09-17 13:50:00', 'Control prenatal', NULL),  -- id 26
    (34, '2026-09-21 13:45:00', 'Control de presión arterial', NULL),  -- id 27
    (35, '2026-09-21 14:40:00', 'Dolor abdominal y acidez', NULL),  -- id 28
    (36, '2026-09-22 07:30:00', 'Acné', NULL),  -- id 29
    (37, '2026-09-22 08:00:00', 'Revisión de colesterol', NULL),  -- id 30
    (39, '2026-09-23 13:00:00', 'Control prenatal', NULL),  -- id 31
    (41, '2026-09-23 13:45:00', 'Control de presión arterial', NULL),  -- id 32
    (42, '2026-09-23 14:00:00', 'Control de crecimiento y desarrollo', NULL),  -- id 33
    (43, '2026-09-23 14:15:00', 'Control prenatal', NULL),  -- id 34
    (44, '2026-09-24 07:25:00', 'Acné', NULL),  -- id 35
    (45, '2026-09-24 07:45:00', 'Control de presión arterial', NULL),  -- id 36
    (46, '2026-09-24 07:50:00', 'Control de presión arterial', NULL),  -- id 37
    (47, '2026-09-24 08:25:00', 'Control de presión arterial', NULL),  -- id 38
    (48, '2026-09-24 08:35:00', 'Control de presión arterial', NULL),  -- id 39
    (49, '2026-09-24 08:50:00', 'Acné', NULL);  -- id 40

INSERT INTO attendances (appointment_id, attended_at, consultation_reason, notes) VALUES
    (50, '2026-09-24 08:50:00', 'Dolor abdominal y acidez', NULL),  -- id 41
    (51, '2026-09-24 13:00:00', 'Control prenatal', NULL),  -- id 42
    (53, '2026-09-24 14:15:00', 'Control prenatal', NULL),  -- id 43
    (54, '2026-09-25 07:30:00', 'Fiebre, tos y dolor de garganta', NULL),  -- id 44
    (55, '2026-09-28 13:40:00', 'Lesiones en piel con picazón', NULL),  -- id 45
    (57, '2026-09-29 14:00:00', 'Fiebre, tos y dolor de garganta', NULL),  -- id 46
    (58, '2026-09-29 15:00:00', 'Control de diabetes', NULL),  -- id 47
    (60, '2026-09-30 13:25:00', 'Dificultad respiratoria', NULL),  -- id 48
    (61, '2026-10-01 07:10:00', 'Acné', NULL),  -- id 49
    (62, '2026-10-01 07:10:00', 'Lesiones en piel con picazón', NULL),  -- id 50
    (64, '2026-10-01 07:40:00', 'Lesiones en piel con picazón', NULL),  -- id 51
    (65, '2026-10-01 08:00:00', 'Control de presión arterial', NULL),  -- id 52
    (66, '2026-10-02 13:40:00', 'Control de diabetes', NULL),  -- id 53
    (67, '2026-10-02 14:20:00', 'Control de diabetes', NULL),  -- id 54
    (68, '2026-10-02 15:00:00', 'Control de diabetes', NULL),  -- id 55
    (69, '2026-10-05 07:00:00', 'Lesiones en piel con picazón', NULL),  -- id 56
    (70, '2026-10-05 07:25:00', 'Lesiones en piel con picazón', NULL),  -- id 57
    (71, '2026-10-05 08:00:00', 'Control de presión arterial', NULL),  -- id 58
    (72, '2026-10-06 07:05:00', 'Control de presión arterial', NULL),  -- id 59
    (73, '2026-10-06 07:25:00', 'Control de presión arterial', NULL),  -- id 60
    (74, '2026-10-06 13:45:00', 'Control de diabetes', NULL),  -- id 61
    (75, '2026-10-07 07:10:00', 'Tristeza persistente', NULL),  -- id 62
    (77, '2026-10-07 08:30:00', 'Control de presión arterial', NULL),  -- id 63
    (78, '2026-10-08 07:25:00', 'Revisión de colesterol', NULL),  -- id 64
    (79, '2026-10-08 08:05:00', 'Lesiones en piel con picazón', NULL),  -- id 65
    (80, '2026-10-08 14:00:00', 'Fiebre, tos y dolor de garganta', NULL),  -- id 66
    (81, '2026-10-09 07:25:00', 'Tristeza persistente', NULL),  -- id 67
    (83, '2026-10-12 07:10:00', 'Dolor abdominal y acidez', NULL),  -- id 68
    (84, '2026-10-13 13:20:00', 'Control prenatal', NULL),  -- id 69
    (85, '2026-10-13 14:10:00', 'Control de crecimiento y desarrollo', NULL),  -- id 70
    (86, '2026-10-13 14:05:00', 'Ansiedad y dificultad para dormir', NULL),  -- id 71
    (87, '2026-10-13 14:50:00', 'Control prenatal', NULL),  -- id 72
    (88, '2026-10-14 07:10:00', 'Control de presión arterial', NULL),  -- id 73
    (89, '2026-10-14 07:50:00', 'Control de presión arterial', NULL),  -- id 74
    (91, '2026-10-15 07:05:00', 'Lesiones en piel con picazón', NULL),  -- id 75
    (92, '2026-10-15 07:40:00', 'Lesiones en piel con picazón', NULL),  -- id 76
    (93, '2026-10-15 13:05:00', 'Dificultad respiratoria', NULL),  -- id 77
    (94, '2026-10-15 14:00:00', 'Control de diabetes', NULL),  -- id 78
    (95, '2026-10-16 07:25:00', 'Acné', NULL),  -- id 79
    (96, '2026-10-16 13:25:00', 'Fiebre, tos y dolor de garganta', NULL);  -- id 80

INSERT INTO attendances (appointment_id, attended_at, consultation_reason, notes) VALUES
    (99, '2026-10-19 13:45:00', 'Dolor abdominal y acidez', NULL),  -- id 81
    (100, '2026-10-20 07:10:00', 'Acné', NULL),  -- id 82
    (101, '2026-10-20 07:25:00', 'Control de presión arterial', NULL),  -- id 83
    (103, '2026-10-20 07:50:00', 'Control de presión arterial', NULL),  -- id 84
    (104, '2026-10-20 07:40:00', 'Fiebre, tos y dolor de garganta', NULL),  -- id 85
    (105, '2026-10-20 08:10:00', 'Acné', NULL),  -- id 86
    (106, '2026-10-20 08:45:00', 'Control de presión arterial', NULL),  -- id 87
    (107, '2026-10-20 13:10:00', 'Dolor abdominal y acidez', NULL),  -- id 88
    (108, '2026-10-20 13:40:00', 'Control de presión arterial', NULL),  -- id 89
    (109, '2026-10-20 14:10:00', 'Control de presión arterial', NULL),  -- id 90
    (111, '2026-10-21 08:05:00', 'Control de presión arterial', NULL),  -- id 91
    (112, '2026-10-21 09:00:00', 'Dolor abdominal y acidez', NULL),  -- id 92
    (113, '2026-10-21 09:10:00', 'Ardor al orinar', NULL),  -- id 93
    (114, '2026-10-21 14:05:00', 'Dificultad respiratoria', NULL),  -- id 94
    (115, '2026-10-21 14:40:00', 'Control de presión arterial', NULL),  -- id 95
    (116, '2026-10-21 15:50:00', 'Lesiones en piel con picazón', NULL),  -- id 96
    (117, '2026-10-22 13:05:00', 'Dolor de espalda', NULL),  -- id 97
    (118, '2026-10-22 13:20:00', 'Control de peso', NULL),  -- id 98
    (119, '2026-10-22 13:40:00', 'Dolor abdominal y acidez', NULL),  -- id 99
    (120, '2026-10-23 07:30:00', 'Acné', NULL),  -- id 100
    (121, '2026-10-23 07:40:00', 'Ansiedad y dificultad para dormir', NULL),  -- id 101
    (123, '2026-10-23 08:15:00', 'Control de diabetes', NULL),  -- id 102
    (124, '2026-10-23 09:20:00', 'Dolor abdominal y acidez', NULL),  -- id 103
    (125, '2026-10-23 14:05:00', 'Control de peso', NULL),  -- id 104
    (126, '2026-10-23 14:25:00', 'Revisión de colesterol', NULL),  -- id 105
    (127, '2026-10-26 07:10:00', 'Control de presión arterial', NULL),  -- id 106
    (128, '2026-10-26 13:30:00', 'Dolor de espalda', NULL),  -- id 107
    (130, '2026-10-27 07:20:00', 'Lesiones en piel con picazón', NULL),  -- id 108
    (132, '2026-10-27 08:05:00', 'Control de presión arterial', NULL),  -- id 109
    (133, '2026-10-27 08:00:00', 'Revisión de colesterol', NULL),  -- id 110
    (134, '2026-10-27 14:00:00', 'Dolor de cabeza', NULL),  -- id 111
    (135, '2026-10-27 14:35:00', 'Control de presión arterial', NULL),  -- id 112
    (136, '2026-10-27 15:05:00', 'Ardor al orinar', NULL),  -- id 113
    (137, '2026-10-28 14:05:00', 'Fiebre, tos y dolor de garganta', NULL),  -- id 114
    (138, '2026-10-28 14:40:00', 'Control de peso', NULL),  -- id 115
    (139, '2026-10-29 13:00:00', 'Dolor abdominal y acidez', NULL),  -- id 116
    (142, '2026-10-29 15:30:00', 'Control de presión arterial', NULL),  -- id 117
    (143, '2026-10-30 07:40:00', 'Lesiones en piel con picazón', NULL),  -- id 118
    (144, '2026-10-30 08:25:00', 'Dolor de cabeza', NULL),  -- id 119
    (145, '2026-11-02 07:10:00', 'Dolor de cabeza', NULL);  -- id 120

INSERT INTO attendances (appointment_id, attended_at, consultation_reason, notes) VALUES
    (146, '2026-11-02 07:30:00', 'Acné', NULL),  -- id 121
    (147, '2026-11-02 07:50:00', 'Dolor de espalda', NULL),  -- id 122
    (148, '2026-11-02 07:50:00', 'Dolor abdominal y acidez', NULL),  -- id 123
    (149, '2026-11-02 07:45:00', 'Fiebre, tos y dolor de garganta', NULL),  -- id 124
    (150, '2026-11-02 07:55:00', 'Acné', NULL),  -- id 125
    (151, '2026-11-02 08:00:00', 'Dolor abdominal y acidez', NULL),  -- id 126
    (152, '2026-11-02 08:00:00', 'Tristeza persistente', NULL),  -- id 127
    (153, '2026-11-02 09:20:00', 'Ansiedad y dificultad para dormir', NULL),  -- id 128
    (154, '2026-11-02 13:00:00', 'Control de diabetes', NULL),  -- id 129
    (155, '2026-11-02 13:40:00', 'Control de peso', NULL),  -- id 130
    (156, '2026-11-02 14:10:00', 'Control prenatal', NULL),  -- id 131
    (158, '2026-11-03 08:00:00', 'Revisión de colesterol', NULL),  -- id 132
    (159, '2026-11-03 08:40:00', 'Revisión de colesterol', NULL),  -- id 133
    (161, '2026-11-04 07:25:00', 'Dolor de espalda', NULL),  -- id 134
    (163, '2026-11-04 13:10:00', 'Control prenatal', NULL),  -- id 135
    (164, '2026-11-04 13:50:00', 'Control de peso', NULL),  -- id 136
    (165, '2026-11-04 14:15:00', 'Fiebre, tos y dolor de garganta', NULL),  -- id 137
    (166, '2026-11-04 14:40:00', 'Ansiedad y dificultad para dormir', NULL),  -- id 138
    (168, '2026-11-05 07:40:00', 'Acné', NULL),  -- id 139
    (170, '2026-11-05 08:10:00', 'Dificultad respiratoria', NULL),  -- id 140
    (172, '2026-11-05 08:40:00', 'Dolor abdominal y acidez', NULL),  -- id 141
    (175, '2026-11-06 13:25:00', 'Dificultad respiratoria', NULL),  -- id 142
    (176, '2026-11-06 13:50:00', 'Fiebre, tos y dolor de garganta', NULL),  -- id 143
    (178, '2026-11-09 07:30:00', 'Tristeza persistente', NULL),  -- id 144
    (179, '2026-11-09 07:50:00', 'Revisión de colesterol', NULL),  -- id 145
    (180, '2026-11-09 07:40:00', 'Dolor de cabeza', NULL),  -- id 146
    (181, '2026-11-09 07:45:00', 'Control de presión arterial', NULL),  -- id 147
    (182, '2026-11-09 08:05:00', 'Revisión de colesterol', NULL),  -- id 148
    (183, '2026-11-09 08:50:00', 'Fiebre, tos y dolor de garganta', NULL),  -- id 149
    (184, '2026-11-09 08:40:00', 'Dolor abdominal y acidez', NULL),  -- id 150
    (186, '2026-11-09 09:20:00', 'Control de presión arterial', NULL),  -- id 151
    (188, '2026-11-10 07:45:00', 'Acné', NULL),  -- id 152
    (189, '2026-11-10 07:45:00', 'Control de diabetes', NULL),  -- id 153
    (190, '2026-11-10 08:10:00', 'Fiebre, tos y dolor de garganta', NULL),  -- id 154
    (191, '2026-11-10 08:50:00', 'Control de presión arterial', NULL),  -- id 155
    (192, '2026-11-10 08:55:00', 'Lesiones en piel con picazón', NULL),  -- id 156
    (193, '2026-11-10 09:25:00', 'Lesiones en piel con picazón', NULL),  -- id 157
    (195, '2026-11-11 08:00:00', 'Control de peso', NULL),  -- id 158
    (197, '2026-11-11 13:10:00', 'Control prenatal', NULL),  -- id 159
    (198, '2026-11-12 13:10:00', 'Dolor de cabeza', NULL);  -- id 160

INSERT INTO attendances (appointment_id, attended_at, consultation_reason, notes) VALUES
    (199, '2026-11-13 07:10:00', 'Ansiedad y dificultad para dormir', NULL),  -- id 161
    (200, '2026-11-13 07:30:00', 'Dolor abdominal y acidez', NULL),  -- id 162
    (201, '2026-11-13 08:00:00', 'Control de diabetes', NULL),  -- id 163
    (202, '2026-11-13 08:00:00', 'Ardor al orinar', NULL),  -- id 164
    (203, '2026-11-13 08:30:00', 'Control de peso', NULL),  -- id 165
    (204, '2026-11-13 08:50:00', 'Dificultad respiratoria', NULL),  -- id 166
    (205, '2026-11-13 13:05:00', 'Control de presión arterial', NULL),  -- id 167
    (206, '2026-11-16 07:10:00', 'Control de presión arterial', NULL),  -- id 168
    (207, '2026-11-16 07:20:00', 'Revisión de colesterol', NULL),  -- id 169
    (208, '2026-11-16 07:30:00', 'Dolor de cabeza', NULL),  -- id 170
    (209, '2026-11-16 07:50:00', 'Fiebre, tos y dolor de garganta', NULL),  -- id 171
    (210, '2026-11-16 13:00:00', 'Lesiones en piel con picazón', NULL),  -- id 172
    (212, '2026-11-17 07:40:00', 'Control de presión arterial', NULL),  -- id 173
    (213, '2026-11-17 08:10:00', 'Control de presión arterial', NULL),  -- id 174
    (214, '2026-11-17 08:50:00', 'Control de presión arterial', NULL),  -- id 175
    (215, '2026-11-18 08:00:00', 'Ardor al orinar', NULL),  -- id 176
    (217, '2026-11-18 13:30:00', 'Control de diabetes', NULL),  -- id 177
    (218, '2026-11-19 08:05:00', 'Dolor de espalda', NULL),  -- id 178
    (220, '2026-11-20 13:40:00', 'Control de diabetes', NULL),  -- id 179
    (222, '2026-11-20 15:00:00', 'Revisión de colesterol', NULL),  -- id 180
    (223, '2026-11-23 14:10:00', 'Control de diabetes', NULL),  -- id 181
    (225, '2026-11-23 15:00:00', 'Control de peso', NULL),  -- id 182
    (226, '2026-11-24 07:50:00', 'Lesiones en piel con picazón', NULL),  -- id 183
    (227, '2026-11-24 08:00:00', 'Dolor de espalda', NULL),  -- id 184
    (228, '2026-11-24 08:30:00', 'Acné', NULL),  -- id 185
    (229, '2026-11-24 13:00:00', 'Tristeza persistente', NULL),  -- id 186
    (230, '2026-11-24 13:40:00', 'Tristeza persistente', NULL),  -- id 187
    (231, '2026-11-24 14:05:00', 'Control de presión arterial', NULL),  -- id 188
    (232, '2026-11-24 14:30:00', 'Ansiedad y dificultad para dormir', NULL),  -- id 189
    (233, '2026-11-24 14:40:00', 'Fiebre, tos y dolor de garganta', NULL),  -- id 190
    (235, '2026-11-25 09:00:00', 'Dolor de cabeza', NULL),  -- id 191
    (236, '2026-11-25 13:10:00', 'Control prenatal', NULL),  -- id 192
    (237, '2026-11-25 13:00:00', 'Dolor de espalda', NULL),  -- id 193
    (240, '2026-11-25 13:20:00', 'Revisión de colesterol', NULL),  -- id 194
    (241, '2026-11-25 13:50:00', 'Ardor al orinar', NULL),  -- id 195
    (242, '2026-11-25 13:40:00', 'Control de presión arterial', NULL),  -- id 196
    (243, '2026-11-26 07:40:00', 'Control de crecimiento y desarrollo', NULL),  -- id 197
    (245, '2026-11-26 14:10:00', 'Control de peso', NULL),  -- id 198
    (246, '2026-11-27 07:20:00', 'Control de peso', NULL),  -- id 199
    (248, '2026-11-27 14:05:00', 'Control de diabetes', NULL);  -- id 200

INSERT INTO attendances (appointment_id, attended_at, consultation_reason, notes) VALUES
    (250, '2026-11-30 08:10:00', 'Control de presión arterial', NULL),  -- id 201
    (251, '2026-11-30 09:15:00', 'Dolor abdominal y acidez', NULL),  -- id 202
    (252, '2026-11-30 13:05:00', 'Control de diabetes', NULL),  -- id 203
    (253, '2026-11-30 13:30:00', 'Dificultad respiratoria', NULL);  -- id 204

-- ---------------------------------------------------------------------
-- Signos vitales (los hipertensos tienen varias tomas)
-- ---------------------------------------------------------------------
INSERT INTO vital_signs (attendance_id, measured_at, systolic_bp, diastolic_bp, heart_rate, temperature_c, weight_kg, height_cm) VALUES
    (1, '2026-09-01 07:13:00', 139, 85, 81, 36.40, 59.22, 162.20),
    (2, '2026-09-01 07:53:00', 107, 72, 92, 36.20, 57.39, 161.00),
    (3, '2026-09-01 07:58:00', 154, 103, 84, 36.40, 72.90, 164.00),
    (4, '2026-09-01 08:33:00', 157, 97, 65, 36.50, 58.61, 162.20),
    (5, '2026-09-02 08:03:00', 134, 86, 82, 37.30, 59.93, 162.20),
    (6, '2026-09-02 13:28:00', 109, 69, 83, 36.60, 79.09, 177.20),
    (7, '2026-09-02 13:48:00', 159, 102, 80, 37.00, 72.54, 164.00),
    (8, '2026-09-02 14:08:00', 127, 83, 80, 36.60, 54.97, 157.80),
    (9, '2026-09-02 15:28:00', 108, 66, 81, 36.30, 42.86, 143.90),
    (10, '2026-09-03 07:33:00', 141, 90, 83, 36.60, 77.87, 159.20),
    (11, '2026-09-03 07:43:00', 161, 105, 74, 37.20, 73.98, 164.00),
    (12, '2026-09-07 07:03:00', 142, 91, 62, 36.80, 72.80, 161.50),
    (13, '2026-09-07 07:48:00', 152, 92, 73, 36.70, 60.61, 162.20),
    (14, '2026-09-08 07:53:00', 144, 87, 75, 36.60, 59.69, 162.20),
    (15, '2026-09-10 07:33:00', 157, 106, 63, 36.30, 81.68, 158.20),
    (16, '2026-09-10 08:43:00', 119, 75, 71, 37.90, 79.48, 164.30),
    (17, '2026-09-11 07:03:00', 115, 69, 64, 37.30, 67.11, 170.90),
    (18, '2026-09-11 08:18:00', 152, 99, 83, 36.60, 80.36, 158.20),
    (19, '2026-09-14 08:33:00', 130, 80, 63, 37.40, 78.82, 177.20),
    (20, '2026-09-14 13:08:00', 125, 77, 74, 37.30, 57.36, 157.80),
    (21, '2026-09-14 13:38:00', 148, 93, 75, 37.30, 71.59, 164.00),
    (22, '2026-09-16 07:53:00', 107, 66, 77, 37.40, 61.56, 167.70),
    (23, '2026-09-16 08:13:00', 116, 78, 78, 36.90, 65.19, 159.10),
    (24, '2026-09-16 09:13:00', 111, 67, 70, 37.30, 56.68, 157.80),
    (25, '2026-09-17 13:23:00', 120, 75, 92, 36.90, 87.63, 179.70),
    (26, '2026-09-17 13:53:00', 129, 87, 69, 37.20, 72.54, 155.20),
    (27, '2026-09-21 13:48:00', 144, 96, 81, 37.20, 74.33, 161.50),
    (28, '2026-09-21 14:43:00', 119, 80, 79, 36.80, 64.95, 175.60),
    (29, '2026-09-22 07:33:00', 121, 74, 97, 37.10, 57.24, 157.80),
    (30, '2026-09-22 08:03:00', 156, 103, 81, 37.30, 58.47, 162.20),
    (31, '2026-09-23 13:03:00', 119, 71, 98, 37.10, 71.78, 155.20),
    (32, '2026-09-23 13:48:00', 152, 102, 91, 36.30, 72.32, 164.00),
    (33, '2026-09-23 14:03:00', 165, 110, 75, 36.30, 72.57, 161.50),
    (34, '2026-09-23 14:18:00', 120, 75, 70, 36.60, 72.40, 155.20),
    (35, '2026-09-24 07:28:00', 130, 87, 63, 37.30, 90.04, 166.90),
    (36, '2026-09-24 07:48:00', 144, 87, 70, 36.20, 73.20, 164.00),
    (37, '2026-09-24 07:53:00', 161, 105, 93, 36.90, 74.20, 161.50),
    (38, '2026-09-24 08:28:00', 146, 93, 93, 36.50, 72.98, 164.00),
    (39, '2026-09-24 08:38:00', 167, 102, 70, 36.50, 60.02, 162.20),
    (40, '2026-09-24 08:53:00', 120, 79, 98, 36.70, 71.93, 166.00);

INSERT INTO vital_signs (attendance_id, measured_at, systolic_bp, diastolic_bp, heart_rate, temperature_c, weight_kg, height_cm) VALUES
    (41, '2026-09-24 08:53:00', 130, 85, 88, 36.80, 58.95, 154.50),
    (42, '2026-09-24 13:03:00', 108, 71, 81, 37.30, 71.29, 155.20),
    (43, '2026-09-24 14:18:00', 107, 67, 87, 36.30, 72.63, 155.20),
    (44, '2026-09-25 07:33:00', 112, 70, 69, 38.10, 71.58, 166.00),
    (45, '2026-09-28 13:43:00', 114, 68, 89, 36.80, 89.65, 166.90),
    (46, '2026-09-29 14:03:00', 127, 85, 87, 38.20, 88.91, 166.90),
    (47, '2026-09-29 15:03:00', 151, 92, 65, 37.00, 73.95, 161.50),
    (48, '2026-09-30 13:28:00', 100, 62, 98, 37.10, 44.17, 143.90),
    (49, '2026-10-01 07:13:00', 162, 98, 66, 36.90, 74.12, 161.50),
    (50, '2026-10-01 07:13:00', 120, 73, 95, 36.50, 58.31, 154.50),
    (51, '2026-10-01 07:43:00', 104, 69, 84, 37.20, 42.89, 141.40),
    (52, '2026-10-01 08:03:00', 146, 98, 77, 37.10, 82.02, 158.20),
    (53, '2026-10-02 13:43:00', 137, 83, 72, 36.30, 73.96, 161.50),
    (54, '2026-10-02 14:23:00', 152, 98, 78, 37.10, 81.70, 158.20),
    (55, '2026-10-02 15:03:00', 117, 75, 78, 36.50, 58.52, 154.50),
    (56, '2026-10-05 07:03:00', 110, 69, 66, 36.80, 89.64, 166.90),
    (57, '2026-10-05 07:28:00', 147, 91, 97, 37.10, 74.35, 164.00),
    (58, '2026-10-05 08:03:00', 138, 85, 82, 36.80, 73.60, 164.00),
    (59, '2026-10-06 07:08:00', 114, 68, 69, 36.90, 60.76, 154.50),
    (60, '2026-10-06 07:28:00', 166, 112, 67, 36.80, 73.35, 161.50),
    (61, '2026-10-06 13:48:00', 131, 79, 93, 37.20, 57.56, 157.80),
    (62, '2026-10-07 07:13:00', 110, 72, 82, 36.90, 63.71, 175.60),
    (63, '2026-10-07 08:33:00', 165, 102, 66, 37.10, 72.33, 164.00),
    (64, '2026-10-08 07:28:00', 121, 76, 64, 36.90, 84.84, 154.80),
    (65, '2026-10-08 08:08:00', 122, 73, 62, 37.20, 67.01, 159.10),
    (66, '2026-10-08 14:03:00', 111, 71, 73, 38.40, 88.22, 172.40),
    (67, '2026-10-09 07:28:00', 126, 85, 92, 36.80, 88.90, 166.90),
    (68, '2026-10-12 07:13:00', 129, 83, 77, 36.30, 63.25, 171.30),
    (69, '2026-10-13 13:23:00', 125, 75, 78, 36.50, 71.01, 155.20),
    (70, '2026-10-13 14:13:00', 121, 74, 71, 37.40, 55.13, 157.80),
    (71, '2026-10-13 14:08:00', 132, 80, 97, 36.40, 88.67, 166.90),
    (72, '2026-10-13 14:53:00', 109, 66, 98, 36.80, 71.92, 155.20),
    (73, '2026-10-14 07:13:00', 140, 86, 77, 37.40, 77.77, 159.20),
    (74, '2026-10-14 07:53:00', 144, 86, 82, 36.50, 73.77, 164.00),
    (75, '2026-10-15 07:08:00', 159, 96, 66, 36.30, 71.54, 164.00),
    (76, '2026-10-15 07:43:00', 117, 70, 89, 37.30, 64.29, 159.10),
    (77, '2026-10-15 13:08:00', 111, 71, 63, 36.60, 58.65, 159.90),
    (78, '2026-10-15 14:03:00', 114, 72, 90, 37.10, 56.06, 157.80),
    (79, '2026-10-16 07:28:00', 117, 76, 70, 36.80, 66.70, 170.20),
    (80, '2026-10-16 13:28:00', 114, 74, 93, 38.10, 72.74, 166.00);

INSERT INTO vital_signs (attendance_id, measured_at, systolic_bp, diastolic_bp, heart_rate, temperature_c, weight_kg, height_cm) VALUES
    (81, '2026-10-19 13:48:00', 167, 111, 69, 36.30, 58.82, 162.20),
    (82, '2026-10-20 07:13:00', 154, 93, 77, 36.50, 76.98, 159.20),
    (83, '2026-10-20 07:28:00', 144, 97, 73, 37.10, 60.70, 162.20),
    (84, '2026-10-20 07:53:00', 129, 79, 84, 37.30, 61.20, 167.70),
    (85, '2026-10-20 07:43:00', 161, 106, 76, 37.70, 72.55, 164.00),
    (86, '2026-10-20 08:13:00', 151, 90, 98, 36.40, 79.64, 159.20),
    (87, '2026-10-20 08:48:00', 132, 81, 63, 37.10, 57.73, 157.80),
    (88, '2026-10-20 13:13:00', 107, 66, 69, 37.20, 86.93, 179.70),
    (89, '2026-10-20 13:43:00', 159, 96, 64, 37.10, 81.71, 158.20),
    (90, '2026-10-20 14:13:00', 138, 85, 97, 36.90, 71.73, 164.00),
    (91, '2026-10-21 08:08:00', 168, 106, 67, 36.80, 71.71, 161.50),
    (92, '2026-10-21 09:03:00', 111, 74, 78, 36.60, 67.12, 170.20),
    (93, '2026-10-21 09:13:00', 119, 77, 88, 36.70, 61.07, 167.70),
    (94, '2026-10-21 14:08:00', 107, 65, 98, 37.00, 58.53, 159.90),
    (95, '2026-10-21 14:43:00', 151, 96, 69, 36.60, 60.99, 162.20),
    (96, '2026-10-21 15:53:00', 92, 62, 115, 36.40, 53.38, 151.60),
    (97, '2026-10-22 13:08:00', 112, 75, 69, 36.90, 59.53, 154.50),
    (98, '2026-10-22 13:23:00', 107, 66, 93, 36.50, 62.62, 171.30),
    (99, '2026-10-22 13:43:00', 127, 83, 74, 36.90, 64.23, 171.30),
    (100, '2026-10-23 07:33:00', 131, 81, 85, 36.50, 88.16, 172.40),
    (101, '2026-10-23 07:43:00', 115, 75, 95, 36.90, 71.33, 161.60),
    (102, '2026-10-23 08:18:00', 107, 69, 75, 37.00, 56.52, 157.80),
    (103, '2026-10-23 09:23:00', 145, 96, 97, 36.90, 79.09, 159.20),
    (104, '2026-10-23 14:08:00', 121, 81, 90, 36.70, 81.42, 164.30),
    (105, '2026-10-23 14:28:00', 163, 102, 91, 36.70, 73.92, 164.00),
    (106, '2026-10-26 07:13:00', 167, 103, 85, 37.40, 81.34, 158.20),
    (107, '2026-10-26 13:33:00', 104, 64, 105, 36.30, 41.35, 141.40),
    (108, '2026-10-27 07:23:00', 121, 79, 98, 36.60, 62.88, 175.60),
    (109, '2026-10-27 08:08:00', 161, 103, 85, 36.90, 58.43, 162.20),
    (110, '2026-10-27 08:03:00', 116, 77, 76, 36.60, 65.34, 162.80),
    (111, '2026-10-27 14:03:00', 112, 70, 71, 36.70, 84.96, 154.80),
    (112, '2026-10-27 14:38:00', 162, 106, 73, 36.30, 80.71, 158.20),
    (113, '2026-10-27 15:08:00', 111, 71, 69, 36.50, 79.92, 177.20),
    (114, '2026-10-28 14:08:00', 118, 71, 69, 38.30, 88.33, 166.90),
    (115, '2026-10-28 14:43:00', 119, 76, 97, 36.70, 66.57, 159.10),
    (116, '2026-10-29 13:03:00', 113, 76, 77, 36.30, 62.48, 171.30),
    (117, '2026-10-29 15:33:00', 138, 83, 70, 37.10, 77.62, 159.20),
    (118, '2026-10-30 07:43:00', 107, 65, 95, 37.10, 53.40, 151.60),
    (119, '2026-10-30 08:28:00', 163, 106, 78, 36.90, 72.80, 164.00),
    (120, '2026-11-02 07:13:00', 117, 75, 75, 37.00, 89.78, 166.90);

INSERT INTO vital_signs (attendance_id, measured_at, systolic_bp, diastolic_bp, heart_rate, temperature_c, weight_kg, height_cm) VALUES
    (121, '2026-11-02 07:33:00', 121, 77, 73, 36.20, 65.65, 159.10),
    (122, '2026-11-02 07:53:00', 112, 74, 76, 36.40, 85.25, 154.80),
    (123, '2026-11-02 07:53:00', 125, 75, 74, 37.20, 87.09, 179.70),
    (124, '2026-11-02 07:48:00', 120, 72, 77, 38.00, 72.36, 166.00),
    (125, '2026-11-02 07:58:00', 130, 79, 98, 37.10, 64.06, 162.80),
    (126, '2026-11-02 08:03:00', 110, 74, 75, 37.10, 66.29, 170.20),
    (127, '2026-11-02 08:03:00', 122, 75, 79, 37.30, 71.39, 161.60),
    (128, '2026-11-02 09:23:00', 125, 84, 85, 36.40, 65.11, 175.60),
    (129, '2026-11-02 13:03:00', 107, 67, 90, 36.30, 57.49, 157.80),
    (130, '2026-11-02 13:43:00', 128, 80, 86, 37.20, 79.62, 164.30),
    (131, '2026-11-02 14:13:00', 120, 79, 74, 37.30, 72.74, 155.20),
    (132, '2026-11-03 08:03:00', 123, 76, 85, 36.70, 60.25, 154.50),
    (133, '2026-11-03 08:43:00', 127, 83, 82, 36.80, 59.96, 154.50),
    (134, '2026-11-04 07:28:00', 100, 60, 106, 37.40, 71.57, 171.40),
    (135, '2026-11-04 13:13:00', 113, 73, 66, 36.30, 71.16, 155.20),
    (136, '2026-11-04 13:53:00', 120, 77, 84, 37.30, 62.83, 175.60),
    (137, '2026-11-04 14:18:00', 115, 74, 73, 38.00, 88.59, 172.40),
    (138, '2026-11-04 14:43:00', 117, 71, 68, 37.20, 72.47, 161.60),
    (139, '2026-11-05 07:43:00', 148, 96, 77, 36.90, 71.81, 164.00),
    (140, '2026-11-05 08:13:00', 111, 70, 97, 36.60, 71.34, 171.40),
    (141, '2026-11-05 08:43:00', 129, 79, 70, 36.40, 79.99, 164.30),
    (142, '2026-11-06 13:28:00', 94, 58, 102, 36.20, 43.65, 143.90),
    (143, '2026-11-06 13:53:00', 108, 68, 81, 38.00, 58.16, 161.00),
    (144, '2026-11-09 07:33:00', 109, 71, 65, 36.20, 63.05, 171.30),
    (145, '2026-11-09 07:53:00', 118, 72, 79, 37.30, 62.06, 167.70),
    (146, '2026-11-09 07:43:00', 126, 85, 76, 37.00, 71.91, 166.00),
    (147, '2026-11-09 07:48:00', 154, 100, 82, 37.30, 79.41, 158.20),
    (148, '2026-11-09 08:08:00', 106, 69, 77, 36.20, 60.34, 154.50),
    (149, '2026-11-09 08:53:00', 131, 88, 72, 38.00, 72.52, 166.00),
    (150, '2026-11-09 08:43:00', 110, 67, 77, 36.40, 88.01, 166.90),
    (151, '2026-11-09 09:23:00', 154, 94, 97, 37.30, 59.41, 162.20),
    (152, '2026-11-10 07:48:00', 159, 102, 80, 36.40, 58.48, 162.20),
    (153, '2026-11-10 07:48:00', 143, 86, 74, 36.70, 73.32, 161.50),
    (154, '2026-11-10 08:13:00', 130, 81, 62, 38.20, 67.58, 170.90),
    (155, '2026-11-10 08:53:00', 147, 90, 88, 36.50, 80.61, 158.20),
    (156, '2026-11-10 08:58:00', 131, 83, 81, 37.20, 89.05, 166.90),
    (157, '2026-11-10 09:28:00', 97, 62, 110, 37.00, 53.12, 151.60),
    (158, '2026-11-11 08:03:00', 106, 69, 97, 37.40, 56.50, 161.00),
    (159, '2026-11-11 13:13:00', 117, 73, 62, 36.60, 70.51, 155.20),
    (160, '2026-11-12 13:13:00', 125, 84, 75, 36.40, 89.22, 166.90);

INSERT INTO vital_signs (attendance_id, measured_at, systolic_bp, diastolic_bp, heart_rate, temperature_c, weight_kg, height_cm) VALUES
    (161, '2026-11-13 07:13:00', 116, 71, 96, 37.00, 62.03, 171.30),
    (162, '2026-11-13 07:33:00', 101, 62, 106, 36.70, 41.63, 141.40),
    (163, '2026-11-13 08:03:00', 142, 92, 88, 37.00, 73.76, 161.50),
    (164, '2026-11-13 08:03:00', 129, 81, 63, 36.70, 79.69, 164.30),
    (165, '2026-11-13 08:33:00', 112, 67, 64, 37.20, 64.84, 159.10),
    (166, '2026-11-13 08:53:00', 107, 69, 115, 36.30, 45.04, 143.90),
    (167, '2026-11-13 13:08:00', 142, 85, 71, 36.80, 72.46, 164.00),
    (168, '2026-11-16 07:13:00', 152, 99, 74, 36.20, 79.45, 159.20),
    (169, '2026-11-16 07:23:00', 166, 107, 68, 37.10, 58.92, 162.20),
    (170, '2026-11-16 07:33:00', 131, 80, 84, 37.00, 85.81, 154.80),
    (171, '2026-11-16 07:53:00', 132, 89, 73, 37.60, 66.56, 170.90),
    (172, '2026-11-16 13:03:00', 127, 78, 90, 36.50, 61.60, 171.30),
    (173, '2026-11-17 07:43:00', 138, 91, 96, 36.60, 72.43, 164.00),
    (174, '2026-11-17 08:13:00', 141, 88, 82, 36.40, 79.32, 159.20),
    (175, '2026-11-17 08:53:00', 133, 83, 78, 36.50, 79.53, 158.20),
    (176, '2026-11-18 08:03:00', 101, 60, 94, 37.00, 70.73, 171.40),
    (177, '2026-11-18 13:33:00', 117, 75, 82, 37.10, 55.44, 157.80),
    (178, '2026-11-19 08:08:00', 120, 77, 70, 36.20, 72.10, 155.20),
    (179, '2026-11-20 13:43:00', 158, 95, 69, 37.00, 72.49, 161.50),
    (180, '2026-11-20 15:03:00', 125, 84, 84, 37.40, 85.01, 154.80),
    (181, '2026-11-23 14:13:00', 125, 75, 92, 36.50, 64.22, 159.10),
    (182, '2026-11-23 15:03:00', 139, 93, 70, 37.00, 60.00, 162.20),
    (183, '2026-11-24 07:53:00', 109, 69, 84, 36.80, 52.88, 151.60),
    (184, '2026-11-24 08:03:00', 131, 85, 81, 36.80, 71.78, 166.00),
    (185, '2026-11-24 08:33:00', 117, 72, 96, 37.00, 60.23, 167.70),
    (186, '2026-11-24 13:03:00', 126, 76, 82, 36.50, 75.79, 174.10),
    (187, '2026-11-24 13:43:00', 119, 75, 74, 37.20, 70.65, 161.60),
    (188, '2026-11-24 14:08:00', 132, 89, 84, 37.30, 73.60, 164.00),
    (189, '2026-11-24 14:33:00', 110, 66, 95, 37.30, 90.16, 166.90),
    (190, '2026-11-24 14:43:00', 106, 69, 85, 38.60, 83.52, 154.80),
    (191, '2026-11-25 09:03:00', 133, 90, 64, 36.20, 74.03, 161.50),
    (192, '2026-11-25 13:13:00', 113, 75, 85, 36.90, 72.96, 155.20),
    (193, '2026-11-25 13:03:00', 121, 78, 67, 37.40, 63.38, 171.30),
    (194, '2026-11-25 13:23:00', 126, 82, 90, 36.30, 56.22, 157.80),
    (195, '2026-11-25 13:53:00', 129, 85, 71, 36.60, 63.58, 175.60),
    (196, '2026-11-25 13:43:00', 152, 95, 70, 37.10, 72.48, 164.00),
    (197, '2026-11-26 07:43:00', 111, 74, 85, 36.30, 72.21, 171.40),
    (198, '2026-11-26 14:13:00', 110, 67, 93, 36.30, 64.35, 159.10),
    (199, '2026-11-27 07:23:00', 130, 78, 90, 36.40, 64.41, 175.60),
    (200, '2026-11-27 14:08:00', 108, 67, 89, 36.40, 54.95, 157.80);

INSERT INTO vital_signs (attendance_id, measured_at, systolic_bp, diastolic_bp, heart_rate, temperature_c, weight_kg, height_cm) VALUES
    (201, '2026-11-30 08:13:00', 146, 91, 96, 36.30, 58.38, 162.20),
    (202, '2026-11-30 09:18:00', 129, 79, 90, 37.00, 80.42, 164.30),
    (203, '2026-11-30 13:08:00', 128, 80, 67, 36.90, 72.35, 161.50),
    (204, '2026-11-30 13:33:00', 112, 74, 95, 36.60, 43.68, 143.90);

-- ---------------------------------------------------------------------
-- Diagnósticos de cada atención (uno principal)
-- ---------------------------------------------------------------------
INSERT INTO attendance_diagnoses (attendance_id, diagnosis_id, is_main) VALUES
    (1, 10, TRUE),
    (2, 13, TRUE),
    (2, 10, FALSE),
    (3, 1, TRUE),
    (4, 10, TRUE),
    (5, 1, TRUE),
    (6, 9, TRUE),
    (6, 4, FALSE),
    (7, 13, TRUE),
    (7, 1, FALSE),
    (8, 2, TRUE),
    (8, 16, FALSE),
    (9, 8, TRUE),
    (10, 1, TRUE),
    (11, 1, TRUE),
    (12, 5, TRUE),
    (12, 1, FALSE),
    (13, 1, TRUE),
    (13, 5, FALSE),
    (14, 13, TRUE),
    (15, 1, TRUE),
    (16, 3, TRUE),
    (17, 16, TRUE),
    (17, 3, FALSE),
    (18, 1, TRUE),
    (18, 7, FALSE),
    (19, 9, TRUE),
    (20, 2, TRUE),
    (21, 9, TRUE),
    (21, 1, FALSE),
    (22, 15, TRUE),
    (23, 2, TRUE),
    (23, 9, FALSE),
    (24, 2, TRUE),
    (25, 7, TRUE),
    (25, 11, FALSE),
    (26, 12, TRUE),
    (27, 1, TRUE),
    (28, 4, TRUE),
    (28, 16, FALSE);

INSERT INTO attendance_diagnoses (attendance_id, diagnosis_id, is_main) VALUES
    (29, 13, TRUE),
    (29, 10, FALSE),
    (30, 15, TRUE),
    (31, 12, TRUE),
    (31, 7, FALSE),
    (32, 1, TRUE),
    (33, 11, TRUE),
    (33, 7, FALSE),
    (34, 12, TRUE),
    (35, 13, TRUE),
    (35, 10, FALSE),
    (36, 1, TRUE),
    (36, 15, FALSE),
    (37, 1, TRUE),
    (38, 1, TRUE),
    (38, 15, FALSE),
    (39, 1, TRUE),
    (40, 13, TRUE),
    (41, 4, TRUE),
    (42, 12, TRUE),
    (43, 12, TRUE),
    (43, 7, FALSE),
    (44, 3, TRUE),
    (45, 10, TRUE),
    (45, 13, FALSE),
    (46, 3, TRUE),
    (47, 2, TRUE),
    (48, 8, TRUE),
    (48, 3, FALSE),
    (49, 13, TRUE),
    (49, 10, FALSE),
    (50, 10, TRUE),
    (51, 10, TRUE),
    (52, 1, TRUE),
    (53, 2, TRUE),
    (54, 2, TRUE),
    (55, 2, TRUE),
    (55, 9, FALSE),
    (56, 10, TRUE),
    (56, 13, FALSE);

INSERT INTO attendance_diagnoses (attendance_id, diagnosis_id, is_main) VALUES
    (57, 10, TRUE),
    (57, 1, FALSE),
    (58, 1, TRUE),
    (59, 1, TRUE),
    (60, 1, TRUE),
    (60, 2, FALSE),
    (61, 2, TRUE),
    (62, 14, TRUE),
    (63, 1, TRUE),
    (64, 15, TRUE),
    (64, 1, FALSE),
    (65, 10, TRUE),
    (65, 13, FALSE),
    (66, 3, TRUE),
    (67, 14, TRUE),
    (68, 4, TRUE),
    (69, 12, TRUE),
    (70, 11, TRUE),
    (70, 2, FALSE),
    (71, 6, TRUE),
    (72, 12, TRUE),
    (73, 1, TRUE),
    (74, 1, TRUE),
    (75, 10, TRUE),
    (75, 13, FALSE),
    (76, 10, TRUE),
    (76, 2, FALSE),
    (77, 8, TRUE),
    (77, 7, FALSE),
    (78, 2, TRUE),
    (79, 13, TRUE),
    (80, 3, TRUE),
    (81, 4, TRUE),
    (81, 3, FALSE),
    (82, 13, TRUE),
    (83, 1, TRUE),
    (84, 1, TRUE),
    (85, 3, TRUE),
    (86, 13, TRUE),
    (87, 1, TRUE);

INSERT INTO attendance_diagnoses (attendance_id, diagnosis_id, is_main) VALUES
    (87, 2, FALSE),
    (88, 4, TRUE),
    (88, 3, FALSE),
    (89, 1, TRUE),
    (89, 3, FALSE),
    (90, 1, TRUE),
    (91, 1, TRUE),
    (92, 4, TRUE),
    (92, 3, FALSE),
    (93, 7, TRUE),
    (94, 8, TRUE),
    (95, 1, TRUE),
    (96, 10, TRUE),
    (97, 5, TRUE),
    (97, 3, FALSE),
    (98, 9, TRUE),
    (99, 4, TRUE),
    (99, 5, FALSE),
    (100, 13, TRUE),
    (101, 6, TRUE),
    (102, 2, TRUE),
    (103, 4, TRUE),
    (103, 1, FALSE),
    (104, 9, TRUE),
    (105, 15, TRUE),
    (105, 1, FALSE),
    (106, 1, TRUE),
    (106, 3, FALSE),
    (107, 5, TRUE),
    (108, 10, TRUE),
    (108, 13, FALSE),
    (109, 1, TRUE),
    (109, 9, FALSE),
    (110, 15, TRUE),
    (111, 16, TRUE),
    (111, 3, FALSE),
    (112, 1, TRUE),
    (113, 7, TRUE),
    (114, 3, TRUE),
    (115, 9, TRUE);

INSERT INTO attendance_diagnoses (attendance_id, diagnosis_id, is_main) VALUES
    (116, 4, TRUE),
    (117, 1, TRUE),
    (118, 10, TRUE),
    (118, 16, FALSE),
    (119, 16, TRUE),
    (119, 7, FALSE),
    (120, 16, TRUE),
    (121, 13, TRUE),
    (121, 2, FALSE),
    (122, 5, TRUE),
    (123, 4, TRUE),
    (124, 3, TRUE),
    (125, 13, TRUE),
    (125, 10, FALSE),
    (126, 4, TRUE),
    (126, 9, FALSE),
    (127, 14, TRUE),
    (127, 6, FALSE),
    (128, 6, TRUE),
    (128, 14, FALSE),
    (129, 2, TRUE),
    (130, 9, TRUE),
    (131, 12, TRUE),
    (132, 15, TRUE),
    (133, 15, TRUE),
    (134, 5, TRUE),
    (135, 12, TRUE),
    (136, 9, TRUE),
    (137, 3, TRUE),
    (138, 6, TRUE),
    (139, 13, TRUE),
    (139, 10, FALSE),
    (140, 8, TRUE),
    (140, 10, FALSE),
    (141, 4, TRUE),
    (141, 16, FALSE),
    (142, 8, TRUE),
    (143, 3, TRUE),
    (144, 14, TRUE),
    (145, 15, TRUE);

INSERT INTO attendance_diagnoses (attendance_id, diagnosis_id, is_main) VALUES
    (146, 16, TRUE),
    (147, 1, TRUE),
    (147, 4, FALSE),
    (148, 15, TRUE),
    (149, 3, TRUE),
    (150, 4, TRUE),
    (151, 1, TRUE),
    (151, 9, FALSE),
    (152, 13, TRUE),
    (152, 10, FALSE),
    (153, 2, TRUE),
    (154, 3, TRUE),
    (155, 1, TRUE),
    (155, 4, FALSE),
    (156, 10, TRUE),
    (156, 13, FALSE),
    (157, 10, TRUE),
    (158, 9, TRUE),
    (159, 12, TRUE),
    (159, 7, FALSE),
    (160, 16, TRUE),
    (161, 6, TRUE),
    (162, 4, TRUE),
    (162, 3, FALSE),
    (163, 2, TRUE),
    (164, 7, TRUE),
    (165, 9, TRUE),
    (166, 8, TRUE),
    (167, 1, TRUE),
    (168, 1, TRUE),
    (168, 15, FALSE),
    (169, 15, TRUE),
    (169, 1, FALSE),
    (170, 16, TRUE),
    (171, 3, TRUE),
    (172, 10, TRUE),
    (172, 13, FALSE),
    (173, 1, TRUE),
    (173, 15, FALSE),
    (174, 1, TRUE);

INSERT INTO attendance_diagnoses (attendance_id, diagnosis_id, is_main) VALUES
    (174, 3, FALSE),
    (175, 1, TRUE),
    (175, 5, FALSE),
    (176, 7, TRUE),
    (177, 2, TRUE),
    (178, 5, TRUE),
    (179, 2, TRUE),
    (180, 15, TRUE),
    (180, 9, FALSE),
    (181, 2, TRUE),
    (182, 9, TRUE),
    (183, 10, TRUE),
    (184, 5, TRUE),
    (185, 13, TRUE),
    (186, 14, TRUE),
    (186, 6, FALSE),
    (187, 14, TRUE),
    (187, 6, FALSE),
    (188, 1, TRUE),
    (189, 6, TRUE),
    (190, 3, TRUE),
    (191, 16, TRUE),
    (192, 12, TRUE),
    (192, 7, FALSE),
    (193, 5, TRUE),
    (194, 15, TRUE),
    (194, 2, FALSE),
    (195, 7, TRUE),
    (196, 1, TRUE),
    (196, 5, FALSE),
    (197, 11, TRUE),
    (197, 10, FALSE),
    (198, 9, TRUE),
    (198, 2, FALSE),
    (199, 9, TRUE),
    (200, 2, TRUE),
    (201, 1, TRUE),
    (201, 16, FALSE),
    (202, 4, TRUE),
    (203, 2, TRUE);

INSERT INTO attendance_diagnoses (attendance_id, diagnosis_id, is_main) VALUES
    (204, 8, TRUE);

-- ---------------------------------------------------------------------
-- Procedimientos / servicios prestados (CUPS)
-- ---------------------------------------------------------------------
INSERT INTO attendance_procedures (attendance_id, service_id, quantity) VALUES
    (1, 3, 1),
    (2, 4, 1),
    (3, 2, 1),
    (3, 9, 1),
    (4, 4, 1),
    (5, 2, 1),
    (6, 2, 1),
    (7, 3, 1),
    (8, 2, 1),
    (8, 8, 1),
    (9, 3, 1),
    (9, 12, 1),
    (10, 4, 1),
    (11, 3, 1),
    (12, 3, 1),
    (13, 1, 1),
    (14, 3, 1),
    (15, 2, 1),
    (15, 9, 1),
    (16, 1, 1),
    (17, 2, 1),
    (18, 2, 1),
    (19, 2, 1),
    (20, 3, 1),
    (20, 8, 1),
    (21, 3, 1),
    (22, 3, 1),
    (22, 7, 1),
    (23, 2, 1),
    (23, 8, 1),
    (24, 4, 1),
    (24, 8, 1),
    (25, 4, 1),
    (26, 4, 1),
    (27, 2, 1),
    (27, 8, 1),
    (28, 2, 1),
    (28, 10, 1),
    (29, 4, 1),
    (29, 11, 1);

INSERT INTO attendance_procedures (attendance_id, service_id, quantity) VALUES
    (30, 3, 1),
    (30, 7, 1),
    (31, 4, 1),
    (32, 2, 1),
    (32, 9, 1),
    (33, 4, 1),
    (34, 4, 1),
    (35, 4, 1),
    (35, 11, 1),
    (36, 3, 1),
    (36, 7, 1),
    (37, 3, 1),
    (37, 7, 1),
    (38, 3, 1),
    (38, 7, 1),
    (39, 4, 1),
    (39, 7, 1),
    (40, 4, 1),
    (40, 11, 1),
    (41, 3, 1),
    (42, 3, 1),
    (43, 4, 1),
    (44, 2, 1),
    (45, 3, 1),
    (46, 1, 1),
    (47, 1, 1),
    (47, 8, 1),
    (48, 4, 1),
    (48, 12, 1),
    (49, 3, 1),
    (50, 4, 1),
    (50, 11, 1),
    (51, 4, 1),
    (52, 4, 1),
    (52, 7, 1),
    (53, 4, 1),
    (54, 3, 1),
    (55, 4, 1),
    (56, 4, 1),
    (57, 3, 1);

INSERT INTO attendance_procedures (attendance_id, service_id, quantity) VALUES
    (58, 3, 1),
    (58, 7, 1),
    (59, 4, 1),
    (59, 7, 1),
    (60, 4, 1),
    (60, 7, 1),
    (61, 2, 1),
    (61, 9, 1),
    (61, 8, 1),
    (62, 5, 1),
    (63, 2, 1),
    (64, 4, 1),
    (64, 7, 1),
    (65, 4, 1),
    (66, 2, 1),
    (66, 9, 1),
    (67, 5, 1),
    (68, 2, 1),
    (69, 4, 1),
    (70, 3, 1),
    (71, 6, 1),
    (72, 4, 1),
    (73, 2, 1),
    (74, 2, 1),
    (74, 10, 1),
    (75, 4, 1),
    (76, 3, 1),
    (77, 1, 1),
    (77, 12, 1),
    (78, 1, 1),
    (78, 8, 1),
    (79, 3, 1),
    (80, 2, 1),
    (81, 2, 1),
    (81, 9, 1),
    (82, 4, 1),
    (83, 2, 1),
    (83, 10, 1),
    (84, 3, 1),
    (84, 7, 1);

INSERT INTO attendance_procedures (attendance_id, service_id, quantity) VALUES
    (85, 1, 1),
    (86, 4, 1),
    (87, 4, 1),
    (87, 7, 1),
    (88, 2, 1),
    (88, 10, 1),
    (89, 2, 1),
    (89, 9, 1),
    (90, 2, 1),
    (91, 2, 1),
    (91, 9, 1),
    (91, 8, 1),
    (92, 2, 1),
    (93, 2, 1),
    (94, 1, 1),
    (94, 12, 1),
    (95, 2, 1),
    (95, 10, 1),
    (96, 2, 1),
    (96, 9, 1),
    (97, 2, 1),
    (98, 2, 1),
    (99, 2, 1),
    (99, 9, 1),
    (100, 3, 1),
    (101, 2, 1),
    (102, 2, 1),
    (102, 8, 1),
    (103, 1, 1),
    (104, 4, 1),
    (105, 4, 1),
    (106, 2, 1),
    (106, 10, 1),
    (107, 2, 1),
    (108, 3, 1),
    (109, 1, 1),
    (110, 4, 1),
    (110, 7, 1),
    (111, 2, 1),
    (111, 9, 1);

INSERT INTO attendance_procedures (attendance_id, service_id, quantity) VALUES
    (112, 2, 1),
    (112, 9, 1),
    (113, 2, 1),
    (114, 1, 1),
    (115, 2, 1),
    (115, 9, 1),
    (115, 8, 1),
    (116, 2, 1),
    (117, 2, 1),
    (117, 10, 1),
    (118, 2, 1),
    (119, 2, 1),
    (119, 10, 1),
    (120, 2, 1),
    (120, 9, 1),
    (121, 3, 1),
    (122, 2, 1),
    (123, 2, 1),
    (124, 2, 1),
    (125, 4, 1),
    (125, 11, 1),
    (126, 2, 1),
    (126, 9, 1),
    (127, 5, 1),
    (128, 6, 1),
    (129, 4, 1),
    (130, 4, 1),
    (131, 4, 1),
    (132, 3, 1),
    (132, 7, 1),
    (133, 3, 1),
    (133, 7, 1),
    (134, 2, 1),
    (135, 4, 1),
    (136, 2, 1),
    (137, 2, 1),
    (138, 2, 1),
    (139, 4, 1),
    (140, 4, 1),
    (140, 12, 1);

INSERT INTO attendance_procedures (attendance_id, service_id, quantity) VALUES
    (141, 2, 1),
    (141, 10, 1),
    (142, 1, 1),
    (142, 12, 1),
    (143, 2, 1),
    (144, 6, 1),
    (145, 4, 1),
    (145, 7, 1),
    (146, 2, 1),
    (147, 2, 1),
    (148, 3, 1),
    (148, 7, 1),
    (149, 2, 1),
    (149, 10, 1),
    (150, 2, 1),
    (151, 2, 1),
    (152, 3, 1),
    (153, 2, 1),
    (153, 8, 1),
    (154, 2, 1),
    (154, 10, 1),
    (155, 2, 1),
    (156, 3, 1),
    (157, 4, 1),
    (158, 2, 1),
    (159, 4, 1),
    (160, 2, 1),
    (161, 6, 1),
    (162, 2, 1),
    (163, 2, 1),
    (163, 8, 1),
    (164, 2, 1),
    (164, 10, 1),
    (165, 2, 1),
    (165, 8, 1),
    (166, 2, 1),
    (166, 12, 1),
    (167, 2, 1),
    (168, 4, 1),
    (169, 4, 1);

INSERT INTO attendance_procedures (attendance_id, service_id, quantity) VALUES
    (170, 2, 1),
    (170, 10, 1),
    (171, 2, 1),
    (171, 9, 1),
    (172, 4, 1),
    (173, 3, 1),
    (174, 2, 1),
    (174, 9, 1),
    (175, 2, 1),
    (176, 2, 1),
    (176, 9, 1),
    (177, 3, 1),
    (177, 8, 1),
    (178, 2, 1),
    (179, 3, 1),
    (179, 8, 1),
    (180, 4, 1),
    (181, 3, 1),
    (181, 8, 1),
    (182, 4, 1),
    (183, 4, 1),
    (184, 2, 1),
    (184, 10, 1),
    (185, 4, 1),
    (185, 11, 1),
    (186, 5, 1),
    (187, 6, 1),
    (188, 2, 1),
    (188, 9, 1),
    (189, 6, 1),
    (190, 2, 1),
    (191, 2, 1),
    (191, 9, 1),
    (191, 8, 1),
    (192, 4, 1),
    (193, 2, 1),
    (194, 4, 1),
    (194, 8, 1),
    (195, 4, 1),
    (196, 2, 1);

INSERT INTO attendance_procedures (attendance_id, service_id, quantity) VALUES
    (196, 10, 1),
    (197, 4, 1),
    (198, 2, 1),
    (198, 8, 1),
    (199, 2, 1),
    (200, 2, 1),
    (200, 8, 1),
    (201, 1, 1),
    (202, 2, 1),
    (203, 4, 1),
    (203, 8, 1),
    (204, 4, 1),
    (204, 12, 1);

-- ---------------------------------------------------------------------
-- Fórmulas y sus medicamentos (ninguno choca con las alergias)
-- ---------------------------------------------------------------------
INSERT INTO prescriptions (attendance_id, issued_at, notes) VALUES
    (1, '2026-09-01 07:28:00', NULL),
    (2, '2026-09-01 08:08:00', NULL),
    (3, '2026-09-01 08:13:00', NULL),
    (4, '2026-09-01 08:48:00', NULL),
    (5, '2026-09-02 08:18:00', NULL),
    (6, '2026-09-02 13:43:00', NULL),
    (7, '2026-09-02 14:03:00', NULL),
    (8, '2026-09-02 14:23:00', NULL),
    (9, '2026-09-02 15:43:00', NULL),
    (10, '2026-09-03 07:48:00', NULL),
    (11, '2026-09-03 07:58:00', NULL),
    (12, '2026-09-07 07:18:00', NULL),
    (13, '2026-09-07 08:03:00', NULL),
    (14, '2026-09-08 08:08:00', NULL),
    (16, '2026-09-10 08:58:00', NULL),
    (17, '2026-09-11 07:18:00', NULL),
    (18, '2026-09-11 08:33:00', NULL),
    (20, '2026-09-14 13:23:00', NULL),
    (21, '2026-09-14 13:53:00', NULL),
    (23, '2026-09-16 08:28:00', NULL),
    (24, '2026-09-16 09:28:00', NULL),
    (25, '2026-09-17 13:38:00', NULL),
    (28, '2026-09-21 14:58:00', NULL),
    (31, '2026-09-23 13:18:00', NULL),
    (32, '2026-09-23 14:03:00', NULL),
    (33, '2026-09-23 14:18:00', NULL),
    (34, '2026-09-23 14:33:00', NULL),
    (35, '2026-09-24 07:43:00', NULL),
    (36, '2026-09-24 08:03:00', NULL),
    (39, '2026-09-24 08:53:00', NULL),
    (40, '2026-09-24 09:08:00', NULL),
    (42, '2026-09-24 13:18:00', NULL),
    (44, '2026-09-25 07:48:00', NULL),
    (45, '2026-09-28 13:58:00', NULL),
    (46, '2026-09-29 14:18:00', NULL),
    (47, '2026-09-29 15:18:00', NULL),
    (48, '2026-09-30 13:43:00', NULL),
    (49, '2026-10-01 07:28:00', NULL),
    (50, '2026-10-01 07:28:00', NULL),
    (51, '2026-10-01 07:58:00', NULL);

INSERT INTO prescriptions (attendance_id, issued_at, notes) VALUES
    (52, '2026-10-01 08:18:00', NULL),
    (53, '2026-10-02 13:58:00', NULL),
    (54, '2026-10-02 14:38:00', NULL),
    (56, '2026-10-05 07:18:00', NULL),
    (59, '2026-10-06 07:23:00', NULL),
    (60, '2026-10-06 07:43:00', NULL),
    (61, '2026-10-06 14:03:00', NULL),
    (62, '2026-10-07 07:28:00', NULL),
    (64, '2026-10-08 07:43:00', NULL),
    (65, '2026-10-08 08:23:00', NULL),
    (66, '2026-10-08 14:18:00', NULL),
    (67, '2026-10-09 07:43:00', NULL),
    (69, '2026-10-13 13:38:00', NULL),
    (71, '2026-10-13 14:23:00', NULL),
    (72, '2026-10-13 15:08:00', NULL),
    (73, '2026-10-14 07:28:00', NULL),
    (74, '2026-10-14 08:08:00', NULL),
    (75, '2026-10-15 07:23:00', NULL),
    (76, '2026-10-15 07:58:00', NULL),
    (78, '2026-10-15 14:18:00', NULL),
    (79, '2026-10-16 07:43:00', NULL),
    (80, '2026-10-16 13:43:00', NULL),
    (83, '2026-10-20 07:43:00', NULL),
    (84, '2026-10-20 08:08:00', NULL),
    (85, '2026-10-20 07:58:00', NULL),
    (86, '2026-10-20 08:28:00', NULL),
    (87, '2026-10-20 09:03:00', NULL),
    (90, '2026-10-20 14:28:00', NULL),
    (93, '2026-10-21 09:28:00', NULL),
    (94, '2026-10-21 14:23:00', NULL),
    (95, '2026-10-21 14:58:00', NULL),
    (96, '2026-10-21 16:08:00', NULL),
    (97, '2026-10-22 13:23:00', NULL),
    (99, '2026-10-22 13:58:00', NULL),
    (101, '2026-10-23 07:58:00', NULL),
    (102, '2026-10-23 08:33:00', NULL),
    (103, '2026-10-23 09:38:00', NULL),
    (107, '2026-10-26 13:48:00', NULL),
    (108, '2026-10-27 07:38:00', NULL),
    (109, '2026-10-27 08:23:00', NULL);

INSERT INTO prescriptions (attendance_id, issued_at, notes) VALUES
    (110, '2026-10-27 08:18:00', NULL),
    (111, '2026-10-27 14:18:00', NULL),
    (112, '2026-10-27 14:53:00', NULL),
    (117, '2026-10-29 15:48:00', NULL),
    (118, '2026-10-30 07:58:00', NULL),
    (119, '2026-10-30 08:43:00', NULL),
    (120, '2026-11-02 07:28:00', NULL),
    (122, '2026-11-02 08:08:00', NULL),
    (123, '2026-11-02 08:08:00', NULL),
    (124, '2026-11-02 08:03:00', NULL),
    (125, '2026-11-02 08:13:00', NULL),
    (126, '2026-11-02 08:18:00', NULL),
    (127, '2026-11-02 08:18:00', NULL),
    (128, '2026-11-02 09:38:00', NULL),
    (129, '2026-11-02 13:18:00', NULL),
    (131, '2026-11-02 14:28:00', NULL),
    (135, '2026-11-04 13:28:00', NULL),
    (137, '2026-11-04 14:33:00', NULL),
    (138, '2026-11-04 14:58:00', NULL),
    (139, '2026-11-05 07:58:00', NULL),
    (140, '2026-11-05 08:28:00', NULL),
    (141, '2026-11-05 08:58:00', NULL),
    (142, '2026-11-06 13:43:00', NULL),
    (143, '2026-11-06 14:08:00', NULL),
    (144, '2026-11-09 07:48:00', NULL),
    (146, '2026-11-09 07:58:00', NULL),
    (147, '2026-11-09 08:03:00', NULL),
    (148, '2026-11-09 08:23:00', NULL),
    (149, '2026-11-09 09:08:00', NULL),
    (150, '2026-11-09 08:58:00', NULL),
    (151, '2026-11-09 09:38:00', NULL),
    (152, '2026-11-10 08:03:00', NULL),
    (153, '2026-11-10 08:03:00', NULL),
    (154, '2026-11-10 08:28:00', NULL),
    (155, '2026-11-10 09:08:00', NULL),
    (156, '2026-11-10 09:13:00', NULL),
    (157, '2026-11-10 09:43:00', NULL),
    (160, '2026-11-12 13:28:00', NULL),
    (161, '2026-11-13 07:28:00', NULL),
    (164, '2026-11-13 08:18:00', NULL);

INSERT INTO prescriptions (attendance_id, issued_at, notes) VALUES
    (167, '2026-11-13 13:23:00', NULL),
    (168, '2026-11-16 07:28:00', NULL),
    (169, '2026-11-16 07:38:00', NULL),
    (171, '2026-11-16 08:08:00', NULL),
    (172, '2026-11-16 13:18:00', NULL),
    (173, '2026-11-17 07:58:00', NULL),
    (174, '2026-11-17 08:28:00', NULL),
    (175, '2026-11-17 09:08:00', NULL),
    (177, '2026-11-18 13:48:00', NULL),
    (178, '2026-11-19 08:23:00', NULL),
    (179, '2026-11-20 13:58:00', NULL),
    (180, '2026-11-20 15:18:00', NULL),
    (181, '2026-11-23 14:28:00', NULL),
    (183, '2026-11-24 08:08:00', NULL),
    (184, '2026-11-24 08:18:00', NULL),
    (185, '2026-11-24 08:48:00', NULL),
    (187, '2026-11-24 13:58:00', NULL),
    (188, '2026-11-24 14:23:00', NULL),
    (191, '2026-11-25 09:18:00', NULL),
    (192, '2026-11-25 13:28:00', NULL),
    (195, '2026-11-25 14:08:00', NULL),
    (196, '2026-11-25 13:58:00', NULL),
    (202, '2026-11-30 09:33:00', NULL),
    (204, '2026-11-30 13:48:00', NULL);

INSERT INTO prescription_items (prescription_id, medication_id, dose, frequency, duration_days) VALUES
    (1, 14, 'aplicación delgada', 'cada 12 horas', 7),
    (1, 11, '10 mg', 'cada 24 horas', 10),
    (2, 11, '10 mg', 'cada 24 horas', 7),
    (2, 14, 'aplicación delgada', 'cada 12 horas', 7),
    (3, 6, '50 mg', 'cada 24 horas', 30),
    (4, 14, 'aplicación delgada', 'cada 12 horas', 7),
    (4, 11, '10 mg', 'cada 24 horas', 10),
    (5, 6, '50 mg', 'cada 24 horas', 30),
    (6, 8, '20 mg', 'cada 24 horas', 14),
    (7, 11, '10 mg', 'cada 24 horas', 7),
    (7, 6, '50 mg', 'cada 24 horas', 30),
    (8, 7, '850 mg', 'cada 12 horas', 30),
    (8, 5, '500 mg', 'cada 8 horas', 3),
    (9, 9, '2 inhalaciones', 'cada 6 horas', 10),
    (10, 6, '50 mg', 'cada 24 horas', 30),
    (11, 6, '50 mg', 'cada 24 horas', 30),
    (12, 12, '250 mg', 'cada 12 horas', 5),
    (12, 3, '400 mg', 'cada 8 horas', 5),
    (12, 6, '50 mg', 'cada 24 horas', 30),
    (13, 6, '50 mg', 'cada 24 horas', 30),
    (13, 12, '250 mg', 'cada 12 horas', 5),
    (13, 3, '400 mg', 'cada 8 horas', 5),
    (14, 11, '10 mg', 'cada 24 horas', 7),
    (15, 2, '500 mg', 'cada 8 horas', 7),
    (16, 5, '500 mg', 'cada 8 horas', 3),
    (16, 2, '500 mg', 'cada 8 horas', 7),
    (17, 6, '50 mg', 'cada 24 horas', 30),
    (17, 16, '100 mg', 'cada 6 horas', 7),
    (17, 13, '1 tableta', 'cada 12 horas', 5),
    (18, 7, '850 mg', 'cada 12 horas', 30),
    (19, 6, '50 mg', 'cada 24 horas', 30),
    (20, 7, '850 mg', 'cada 12 horas', 30),
    (21, 7, '850 mg', 'cada 12 horas', 30),
    (22, 16, '100 mg', 'cada 6 horas', 7),
    (22, 13, '1 tableta', 'cada 12 horas', 5),
    (23, 8, '20 mg', 'cada 24 horas', 14),
    (23, 5, '500 mg', 'cada 8 horas', 3),
    (24, 17, '1 mg', 'cada 24 horas', 90),
    (24, 16, '100 mg', 'cada 6 horas', 7),
    (24, 13, '1 tableta', 'cada 12 horas', 5);

INSERT INTO prescription_items (prescription_id, medication_id, dose, frequency, duration_days) VALUES
    (25, 6, '50 mg', 'cada 24 horas', 30),
    (26, 16, '100 mg', 'cada 6 horas', 7),
    (26, 13, '1 tableta', 'cada 12 horas', 5),
    (27, 17, '1 mg', 'cada 24 horas', 90),
    (28, 11, '10 mg', 'cada 24 horas', 7),
    (28, 14, 'aplicación delgada', 'cada 12 horas', 7),
    (29, 6, '50 mg', 'cada 24 horas', 30),
    (29, 15, '20 mg', 'cada 24 horas', 30),
    (30, 6, '50 mg', 'cada 24 horas', 30),
    (31, 11, '10 mg', 'cada 24 horas', 7),
    (32, 17, '1 mg', 'cada 24 horas', 90),
    (33, 5, '500 mg', 'cada 8 horas', 5),
    (33, 2, '500 mg', 'cada 8 horas', 7),
    (34, 14, 'aplicación delgada', 'cada 12 horas', 7),
    (34, 11, '10 mg', 'cada 24 horas', 10),
    (35, 5, '500 mg', 'cada 8 horas', 5),
    (35, 2, '500 mg', 'cada 8 horas', 7),
    (36, 7, '850 mg', 'cada 12 horas', 30),
    (37, 9, '2 inhalaciones', 'cada 6 horas', 10),
    (37, 5, '500 mg', 'cada 8 horas', 5),
    (37, 2, '500 mg', 'cada 8 horas', 7),
    (38, 11, '10 mg', 'cada 24 horas', 7),
    (38, 14, 'aplicación delgada', 'cada 12 horas', 7),
    (39, 14, 'aplicación delgada', 'cada 12 horas', 7),
    (39, 11, '10 mg', 'cada 24 horas', 10),
    (40, 14, 'aplicación delgada', 'cada 12 horas', 7),
    (40, 11, '10 mg', 'cada 24 horas', 10),
    (41, 6, '50 mg', 'cada 24 horas', 30),
    (42, 7, '850 mg', 'cada 12 horas', 30),
    (43, 7, '850 mg', 'cada 12 horas', 30),
    (44, 14, 'aplicación delgada', 'cada 12 horas', 7),
    (44, 11, '10 mg', 'cada 24 horas', 10),
    (45, 6, '50 mg', 'cada 24 horas', 30),
    (46, 6, '50 mg', 'cada 24 horas', 30),
    (46, 7, '850 mg', 'cada 12 horas', 30),
    (47, 7, '850 mg', 'cada 12 horas', 30),
    (48, 10, '50 mg', 'cada 24 horas', 30),
    (49, 15, '20 mg', 'cada 24 horas', 30),
    (49, 6, '50 mg', 'cada 24 horas', 30),
    (50, 14, 'aplicación delgada', 'cada 12 horas', 7);

INSERT INTO prescription_items (prescription_id, medication_id, dose, frequency, duration_days) VALUES
    (50, 11, '10 mg', 'cada 24 horas', 10),
    (51, 5, '500 mg', 'cada 8 horas', 5),
    (51, 2, '500 mg', 'cada 8 horas', 7),
    (52, 10, '50 mg', 'cada 24 horas', 30),
    (53, 17, '1 mg', 'cada 24 horas', 90),
    (54, 10, '50 mg', 'cada 24 horas', 30),
    (55, 17, '1 mg', 'cada 24 horas', 90),
    (56, 6, '50 mg', 'cada 24 horas', 30),
    (57, 6, '50 mg', 'cada 24 horas', 30),
    (58, 14, 'aplicación delgada', 'cada 12 horas', 7),
    (58, 11, '10 mg', 'cada 24 horas', 10),
    (59, 14, 'aplicación delgada', 'cada 12 horas', 7),
    (59, 11, '10 mg', 'cada 24 horas', 10),
    (59, 7, '850 mg', 'cada 12 horas', 30),
    (60, 7, '850 mg', 'cada 12 horas', 30),
    (61, 11, '10 mg', 'cada 24 horas', 7),
    (62, 5, '500 mg', 'cada 8 horas', 5),
    (62, 2, '500 mg', 'cada 8 horas', 7),
    (63, 6, '50 mg', 'cada 24 horas', 30),
    (64, 6, '50 mg', 'cada 24 horas', 30),
    (65, 5, '500 mg', 'cada 8 horas', 5),
    (65, 2, '500 mg', 'cada 8 horas', 7),
    (66, 11, '10 mg', 'cada 24 horas', 7),
    (67, 6, '50 mg', 'cada 24 horas', 30),
    (67, 7, '850 mg', 'cada 12 horas', 30),
    (68, 6, '50 mg', 'cada 24 horas', 30),
    (69, 16, '100 mg', 'cada 6 horas', 7),
    (69, 13, '1 tableta', 'cada 12 horas', 5),
    (70, 9, '2 inhalaciones', 'cada 6 horas', 10),
    (71, 6, '50 mg', 'cada 24 horas', 30),
    (72, 14, 'aplicación delgada', 'cada 12 horas', 7),
    (72, 11, '10 mg', 'cada 24 horas', 10),
    (73, 12, '250 mg', 'cada 12 horas', 5),
    (73, 3, '400 mg', 'cada 8 horas', 5),
    (73, 5, '500 mg', 'cada 8 horas', 5),
    (74, 8, '20 mg', 'cada 24 horas', 14),
    (74, 12, '250 mg', 'cada 12 horas', 5),
    (74, 3, '400 mg', 'cada 8 horas', 5),
    (75, 10, '50 mg', 'cada 24 horas', 30),
    (76, 7, '850 mg', 'cada 12 horas', 30);

INSERT INTO prescription_items (prescription_id, medication_id, dose, frequency, duration_days) VALUES
    (77, 8, '20 mg', 'cada 24 horas', 14),
    (77, 6, '50 mg', 'cada 24 horas', 30),
    (78, 12, '250 mg', 'cada 12 horas', 5),
    (79, 14, 'aplicación delgada', 'cada 12 horas', 7),
    (79, 11, '10 mg', 'cada 24 horas', 10),
    (80, 6, '50 mg', 'cada 24 horas', 30),
    (81, 15, '20 mg', 'cada 24 horas', 30),
    (82, 5, '500 mg', 'cada 8 horas', 3),
    (82, 2, '500 mg', 'cada 8 horas', 7),
    (83, 6, '50 mg', 'cada 24 horas', 30),
    (84, 6, '50 mg', 'cada 24 horas', 30),
    (85, 14, 'aplicación delgada', 'cada 12 horas', 7),
    (85, 11, '10 mg', 'cada 24 horas', 10),
    (85, 5, '500 mg', 'cada 8 horas', 3),
    (86, 5, '500 mg', 'cada 8 horas', 3),
    (86, 16, '100 mg', 'cada 6 horas', 7),
    (86, 13, '1 tableta', 'cada 12 horas', 5),
    (87, 5, '500 mg', 'cada 8 horas', 3),
    (88, 12, '250 mg', 'cada 12 horas', 5),
    (88, 3, '400 mg', 'cada 8 horas', 5),
    (89, 8, '20 mg', 'cada 24 horas', 14),
    (90, 5, '500 mg', 'cada 8 horas', 5),
    (90, 2, '500 mg', 'cada 8 horas', 7),
    (91, 11, '10 mg', 'cada 24 horas', 7),
    (91, 14, 'aplicación delgada', 'cada 12 horas', 7),
    (92, 8, '20 mg', 'cada 24 horas', 14),
    (93, 10, '50 mg', 'cada 24 horas', 30),
    (94, 10, '50 mg', 'cada 24 horas', 30),
    (95, 7, '850 mg', 'cada 12 horas', 30),
    (96, 17, '1 mg', 'cada 24 horas', 90),
    (97, 17, '1 mg', 'cada 24 horas', 90),
    (98, 5, '500 mg', 'cada 8 horas', 5),
    (98, 2, '500 mg', 'cada 8 horas', 7),
    (99, 10, '50 mg', 'cada 24 horas', 30),
    (100, 11, '10 mg', 'cada 24 horas', 7),
    (100, 14, 'aplicación delgada', 'cada 12 horas', 7),
    (101, 9, '2 inhalaciones', 'cada 6 horas', 10),
    (101, 14, 'aplicación delgada', 'cada 12 horas', 7),
    (101, 11, '10 mg', 'cada 24 horas', 10),
    (102, 8, '20 mg', 'cada 24 horas', 14);

INSERT INTO prescription_items (prescription_id, medication_id, dose, frequency, duration_days) VALUES
    (103, 9, '2 inhalaciones', 'cada 6 horas', 10),
    (104, 5, '500 mg', 'cada 8 horas', 5),
    (104, 2, '500 mg', 'cada 8 horas', 7),
    (105, 10, '50 mg', 'cada 24 horas', 30),
    (106, 5, '500 mg', 'cada 8 horas', 3),
    (107, 6, '50 mg', 'cada 24 horas', 30),
    (107, 8, '20 mg', 'cada 24 horas', 14),
    (108, 15, '20 mg', 'cada 24 horas', 30),
    (109, 5, '500 mg', 'cada 8 horas', 5),
    (109, 2, '500 mg', 'cada 8 horas', 7),
    (110, 8, '20 mg', 'cada 24 horas', 14),
    (111, 6, '50 mg', 'cada 24 horas', 30),
    (112, 11, '10 mg', 'cada 24 horas', 7),
    (112, 14, 'aplicación delgada', 'cada 12 horas', 7),
    (113, 7, '850 mg', 'cada 12 horas', 30),
    (114, 5, '500 mg', 'cada 8 horas', 5),
    (114, 2, '500 mg', 'cada 8 horas', 7),
    (115, 6, '50 mg', 'cada 24 horas', 30),
    (115, 8, '20 mg', 'cada 24 horas', 14),
    (116, 14, 'aplicación delgada', 'cada 12 horas', 7),
    (116, 11, '10 mg', 'cada 24 horas', 10),
    (117, 14, 'aplicación delgada', 'cada 12 horas', 7),
    (117, 11, '10 mg', 'cada 24 horas', 10),
    (118, 5, '500 mg', 'cada 8 horas', 3),
    (119, 10, '50 mg', 'cada 24 horas', 30),
    (120, 16, '100 mg', 'cada 6 horas', 7),
    (120, 13, '1 tableta', 'cada 12 horas', 5),
    (121, 6, '50 mg', 'cada 24 horas', 30),
    (122, 6, '50 mg', 'cada 24 horas', 30),
    (122, 15, '20 mg', 'cada 24 horas', 30),
    (123, 15, '20 mg', 'cada 24 horas', 30),
    (123, 6, '50 mg', 'cada 24 horas', 30),
    (124, 5, '500 mg', 'cada 8 horas', 5),
    (124, 2, '500 mg', 'cada 8 horas', 7),
    (125, 14, 'aplicación delgada', 'cada 12 horas', 7),
    (126, 6, '50 mg', 'cada 24 horas', 30),
    (126, 15, '20 mg', 'cada 24 horas', 30),
    (127, 6, '50 mg', 'cada 24 horas', 30),
    (127, 5, '500 mg', 'cada 8 horas', 5),
    (127, 2, '500 mg', 'cada 8 horas', 7);

INSERT INTO prescription_items (prescription_id, medication_id, dose, frequency, duration_days) VALUES
    (128, 6, '50 mg', 'cada 24 horas', 30),
    (128, 12, '250 mg', 'cada 12 horas', 5),
    (128, 3, '400 mg', 'cada 8 horas', 5),
    (129, 7, '850 mg', 'cada 12 horas', 30),
    (130, 12, '250 mg', 'cada 12 horas', 5),
    (131, 7, '850 mg', 'cada 12 horas', 30),
    (132, 15, '20 mg', 'cada 24 horas', 30),
    (133, 7, '850 mg', 'cada 12 horas', 30),
    (134, 14, 'aplicación delgada', 'cada 12 horas', 7),
    (134, 11, '10 mg', 'cada 24 horas', 10),
    (135, 12, '250 mg', 'cada 12 horas', 5),
    (135, 3, '400 mg', 'cada 8 horas', 5),
    (136, 11, '10 mg', 'cada 24 horas', 7),
    (137, 10, '50 mg', 'cada 24 horas', 30),
    (138, 6, '50 mg', 'cada 24 horas', 30),
    (139, 5, '500 mg', 'cada 8 horas', 3),
    (140, 17, '1 mg', 'cada 24 horas', 90),
    (140, 16, '100 mg', 'cada 6 horas', 7),
    (140, 13, '1 tableta', 'cada 12 horas', 5),
    (141, 16, '100 mg', 'cada 6 horas', 7),
    (141, 13, '1 tableta', 'cada 12 horas', 5),
    (142, 6, '50 mg', 'cada 24 horas', 30),
    (142, 3, '400 mg', 'cada 8 horas', 5),
    (143, 8, '20 mg', 'cada 24 horas', 14),
    (144, 9, '2 inhalaciones', 'cada 6 horas', 10);

-- ---------------------------------------------------------------------
-- Órdenes de laboratorio, exámenes y resultados (dentro y fuera de rango)
-- ---------------------------------------------------------------------
INSERT INTO lab_orders (attendance_id, ordered_at) VALUES
    (1, '2026-09-01 07:30:00'),
    (3, '2026-09-01 08:15:00'),
    (5, '2026-09-02 08:20:00'),
    (6, '2026-09-02 13:45:00'),
    (10, '2026-09-03 07:50:00'),
    (11, '2026-09-03 08:00:00'),
    (14, '2026-09-08 08:10:00'),
    (15, '2026-09-10 07:50:00'),
    (18, '2026-09-11 08:35:00'),
    (20, '2026-09-14 13:25:00'),
    (22, '2026-09-16 08:10:00'),
    (23, '2026-09-16 08:30:00'),
    (24, '2026-09-16 09:30:00'),
    (28, '2026-09-21 15:00:00'),
    (30, '2026-09-22 08:20:00'),
    (33, '2026-09-23 14:20:00'),
    (36, '2026-09-24 08:05:00'),
    (38, '2026-09-24 08:45:00'),
    (39, '2026-09-24 08:55:00'),
    (49, '2026-10-01 07:30:00'),
    (58, '2026-10-05 08:20:00'),
    (61, '2026-10-06 14:05:00'),
    (64, '2026-10-08 07:45:00'),
    (68, '2026-10-12 07:30:00'),
    (74, '2026-10-14 08:10:00'),
    (75, '2026-10-15 07:25:00'),
    (76, '2026-10-15 08:00:00'),
    (81, '2026-10-19 14:05:00'),
    (82, '2026-10-20 07:30:00'),
    (83, '2026-10-20 07:45:00'),
    (84, '2026-10-20 08:10:00'),
    (85, '2026-10-20 08:00:00'),
    (87, '2026-10-20 09:05:00'),
    (88, '2026-10-20 13:30:00'),
    (90, '2026-10-20 14:30:00'),
    (91, '2026-10-21 08:25:00'),
    (92, '2026-10-21 09:20:00'),
    (93, '2026-10-21 09:30:00'),
    (95, '2026-10-21 15:00:00'),
    (98, '2026-10-22 13:40:00');

INSERT INTO lab_orders (attendance_id, ordered_at) VALUES
    (103, '2026-10-23 09:40:00'),
    (105, '2026-10-23 14:45:00'),
    (106, '2026-10-26 07:30:00'),
    (110, '2026-10-27 08:20:00'),
    (115, '2026-10-28 15:00:00'),
    (116, '2026-10-29 13:20:00'),
    (117, '2026-10-29 15:50:00'),
    (119, '2026-10-30 08:45:00'),
    (124, '2026-11-02 08:05:00'),
    (132, '2026-11-03 08:20:00'),
    (133, '2026-11-03 09:00:00'),
    (134, '2026-11-04 07:45:00'),
    (137, '2026-11-04 14:35:00'),
    (141, '2026-11-05 09:00:00'),
    (143, '2026-11-06 14:10:00'),
    (145, '2026-11-09 08:10:00'),
    (148, '2026-11-09 08:25:00'),
    (149, '2026-11-09 09:10:00'),
    (151, '2026-11-09 09:40:00'),
    (153, '2026-11-10 08:05:00'),
    (154, '2026-11-10 08:30:00'),
    (155, '2026-11-10 09:10:00'),
    (163, '2026-11-13 08:20:00'),
    (164, '2026-11-13 08:20:00'),
    (165, '2026-11-13 08:50:00'),
    (167, '2026-11-13 13:25:00'),
    (169, '2026-11-16 07:40:00'),
    (170, '2026-11-16 07:50:00'),
    (174, '2026-11-17 08:30:00'),
    (175, '2026-11-17 09:10:00'),
    (177, '2026-11-18 13:50:00'),
    (179, '2026-11-20 14:00:00'),
    (180, '2026-11-20 15:20:00'),
    (184, '2026-11-24 08:20:00'),
    (188, '2026-11-24 14:25:00'),
    (191, '2026-11-25 09:20:00'),
    (193, '2026-11-25 13:20:00'),
    (194, '2026-11-25 13:40:00'),
    (196, '2026-11-25 14:00:00'),
    (198, '2026-11-26 14:30:00');

INSERT INTO lab_orders (attendance_id, ordered_at) VALUES
    (199, '2026-11-27 07:40:00');

INSERT INTO lab_order_items (lab_order_id, lab_test_id) VALUES
    (1, 3),
    (1, 6),
    (1, 7),
    (1, 8),
    (2, 3),
    (2, 6),
    (2, 7),
    (2, 8),
    (3, 3),
    (3, 6),
    (3, 7),
    (3, 8),
    (4, 3),
    (4, 9),
    (4, 1),
    (5, 3),
    (5, 6),
    (5, 7),
    (5, 8),
    (6, 3),
    (6, 6),
    (6, 7),
    (6, 8),
    (7, 3),
    (7, 6),
    (7, 7),
    (7, 8),
    (8, 3),
    (8, 6),
    (8, 7),
    (8, 8),
    (9, 3),
    (9, 6),
    (9, 7),
    (9, 8),
    (10, 1),
    (10, 2),
    (10, 7),
    (11, 3),
    (11, 4);

INSERT INTO lab_order_items (lab_order_id, lab_test_id) VALUES
    (11, 5),
    (11, 6),
    (12, 1),
    (12, 2),
    (12, 7),
    (13, 1),
    (13, 2),
    (13, 7),
    (14, 1),
    (14, 10),
    (14, 3),
    (15, 3),
    (15, 6),
    (15, 7),
    (15, 8),
    (16, 1),
    (16, 2),
    (16, 7),
    (17, 3),
    (17, 6),
    (17, 7),
    (17, 8),
    (18, 3),
    (18, 6),
    (18, 7),
    (18, 8),
    (19, 3),
    (19, 6),
    (19, 7),
    (19, 8),
    (20, 1),
    (20, 2),
    (20, 7),
    (21, 3),
    (21, 6),
    (21, 7),
    (21, 8),
    (22, 1),
    (22, 2),
    (22, 7);

INSERT INTO lab_order_items (lab_order_id, lab_test_id) VALUES
    (23, 3),
    (23, 4),
    (23, 5),
    (23, 6),
    (24, 9),
    (24, 12),
    (24, 11),
    (25, 3),
    (25, 6),
    (25, 7),
    (25, 8),
    (26, 3),
    (26, 6),
    (26, 7),
    (26, 8),
    (27, 1),
    (27, 2),
    (27, 7),
    (28, 3),
    (28, 6),
    (28, 7),
    (28, 8),
    (29, 3),
    (29, 6),
    (29, 7),
    (29, 8),
    (30, 3),
    (30, 6),
    (30, 7),
    (30, 8),
    (31, 9),
    (31, 11),
    (31, 12),
    (31, 7),
    (32, 3),
    (32, 6),
    (32, 7),
    (32, 8),
    (33, 1),
    (33, 2);

INSERT INTO lab_order_items (lab_order_id, lab_test_id) VALUES
    (33, 7),
    (34, 12),
    (34, 11),
    (34, 9),
    (35, 3),
    (35, 6),
    (35, 7),
    (35, 8),
    (36, 1),
    (36, 2),
    (36, 7),
    (37, 9),
    (37, 12),
    (37, 11),
    (38, 10),
    (38, 12),
    (38, 3),
    (39, 3),
    (39, 6),
    (39, 7),
    (39, 8),
    (40, 12),
    (40, 10),
    (40, 3),
    (41, 3),
    (41, 6),
    (41, 7),
    (41, 8),
    (42, 3),
    (42, 6),
    (42, 7),
    (42, 8),
    (43, 3),
    (43, 6),
    (43, 7),
    (43, 8),
    (44, 3),
    (44, 4),
    (44, 5),
    (44, 6);

INSERT INTO lab_order_items (lab_order_id, lab_test_id) VALUES
    (45, 1),
    (45, 2),
    (45, 7),
    (46, 9),
    (46, 11),
    (46, 1),
    (47, 3),
    (47, 6),
    (47, 7),
    (47, 8),
    (48, 3),
    (48, 6),
    (48, 7),
    (48, 8),
    (49, 3),
    (49, 12),
    (49, 1),
    (50, 3),
    (50, 4),
    (50, 5),
    (50, 6),
    (51, 3),
    (51, 4),
    (51, 5),
    (51, 6),
    (52, 11),
    (52, 10),
    (52, 1),
    (53, 3),
    (53, 9),
    (53, 1),
    (54, 11),
    (54, 9),
    (54, 3),
    (55, 3),
    (55, 1),
    (55, 11),
    (56, 3),
    (56, 4),
    (56, 5);

INSERT INTO lab_order_items (lab_order_id, lab_test_id) VALUES
    (56, 6),
    (57, 3),
    (57, 4),
    (57, 5),
    (57, 6),
    (58, 1),
    (58, 9),
    (58, 10),
    (59, 3),
    (59, 6),
    (59, 7),
    (59, 8),
    (60, 1),
    (60, 2),
    (60, 7),
    (61, 3),
    (61, 10),
    (61, 9),
    (62, 3),
    (62, 6),
    (62, 7),
    (62, 8),
    (63, 1),
    (63, 2),
    (63, 7),
    (64, 11),
    (64, 10),
    (64, 1),
    (65, 1),
    (65, 2),
    (65, 7),
    (66, 3),
    (66, 6),
    (66, 7),
    (66, 8),
    (67, 3),
    (67, 6),
    (67, 7),
    (67, 8),
    (68, 9);

INSERT INTO lab_order_items (lab_order_id, lab_test_id) VALUES
    (68, 12),
    (68, 3),
    (69, 3),
    (69, 6),
    (69, 7),
    (69, 8),
    (70, 3),
    (70, 6),
    (70, 7),
    (70, 8),
    (71, 1),
    (71, 2),
    (71, 7),
    (72, 1),
    (72, 2),
    (72, 7),
    (73, 3),
    (73, 4),
    (73, 5),
    (73, 6),
    (74, 3),
    (74, 12),
    (74, 9),
    (75, 3),
    (75, 6),
    (75, 7),
    (75, 8),
    (76, 1),
    (76, 2),
    (76, 7),
    (77, 1),
    (77, 9),
    (77, 3),
    (78, 1),
    (78, 2),
    (78, 7),
    (79, 3),
    (79, 6),
    (79, 7),
    (79, 8);

INSERT INTO lab_order_items (lab_order_id, lab_test_id) VALUES
    (80, 1),
    (80, 2),
    (80, 7),
    (81, 1),
    (81, 3),
    (81, 11);

INSERT INTO lab_results (lab_order_item_id, result_value, resulted_at) VALUES
    (1, 77.74, '2026-09-02 13:10:00'),
    (2, 74.47, '2026-09-02 08:10:00'),
    (3, 1.00, '2026-09-02 12:10:00'),
    (4, 12.77, '2026-09-02 11:10:00'),
    (5, 161.52, '2026-09-02 08:55:00'),
    (6, 72.09, '2026-09-02 12:55:00'),
    (7, 1.74, '2026-09-02 11:55:00'),
    (8, 13.68, '2026-09-02 12:55:00'),
    (9, 316.88, '2026-09-03 11:00:00'),
    (10, 86.70, '2026-09-03 09:00:00'),
    (11, 1.03, '2026-09-03 13:00:00'),
    (12, 9.25, '2026-09-03 10:00:00'),
    (13, 158.24, '2026-09-03 19:25:00'),
    (14, 14.11, '2026-09-03 15:25:00'),
    (15, 88.71, '2026-09-03 16:25:00'),
    (16, 141.77, '2026-09-04 13:30:00'),
    (17, 132.73, '2026-09-04 13:30:00'),
    (18, 1.46, '2026-09-04 10:30:00'),
    (19, 11.21, '2026-09-04 10:30:00'),
    (20, 258.39, '2026-09-04 08:40:00'),
    (21, 91.92, '2026-09-04 12:40:00'),
    (22, 0.92, '2026-09-04 09:40:00'),
    (23, 10.88, '2026-09-04 11:40:00'),
    (24, 139.40, '2026-09-09 09:50:00'),
    (25, 218.00, '2026-09-09 13:50:00'),
    (26, 0.88, '2026-09-09 10:50:00'),
    (27, 12.18, '2026-09-09 08:50:00'),
    (28, 146.29, '2026-09-11 09:30:00'),
    (29, 115.01, '2026-09-11 13:30:00'),
    (30, 0.92, '2026-09-11 08:30:00'),
    (31, 14.18, '2026-09-11 11:30:00'),
    (32, 129.77, '2026-09-12 10:15:00'),
    (33, 183.47, '2026-09-12 13:15:00'),
    (34, 0.87, '2026-09-12 13:15:00'),
    (35, 11.01, '2026-09-12 13:15:00'),
    (36, 133.95, '2026-09-15 18:05:00'),
    (37, 3.22, '2026-09-15 16:05:00'),
    (38, 0.88, '2026-09-15 18:05:00'),
    (39, 280.87, '2026-09-17 11:50:00'),
    (40, 51.61, '2026-09-17 09:50:00');

INSERT INTO lab_results (lab_order_item_id, result_value, resulted_at) VALUES
    (41, 155.97, '2026-09-17 09:50:00'),
    (42, 196.17, '2026-09-17 12:50:00'),
    (43, 55.91, '2026-09-17 14:10:00'),
    (44, 7.90, '2026-09-17 12:10:00'),
    (45, 0.97, '2026-09-17 14:10:00'),
    (46, 137.09, '2026-09-17 13:10:00'),
    (47, 8.87, '2026-09-17 15:10:00'),
    (48, 0.97, '2026-09-17 12:10:00'),
    (49, 86.91, '2026-09-22 18:40:00'),
    (50, 2.50, '2026-09-22 18:40:00'),
    (51, 165.16, '2026-09-22 17:40:00'),
    (52, 234.75, '2026-09-23 11:00:00'),
    (53, 171.83, '2026-09-23 14:00:00'),
    (54, 1.82, '2026-09-23 11:00:00'),
    (55, 12.42, '2026-09-23 10:00:00'),
    (56, 159.62, '2026-09-24 16:00:00'),
    (57, 7.69, '2026-09-24 16:00:00'),
    (58, 0.76, '2026-09-24 20:00:00'),
    (59, 175.73, '2026-09-25 12:45:00'),
    (60, 82.67, '2026-09-25 11:45:00'),
    (61, 0.83, '2026-09-25 12:45:00'),
    (62, 10.98, '2026-09-25 12:45:00'),
    (63, 149.22, '2026-09-25 10:25:00'),
    (64, 98.53, '2026-09-25 10:25:00'),
    (65, 0.71, '2026-09-25 12:25:00'),
    (66, 9.12, '2026-09-25 14:25:00'),
    (67, 133.45, '2026-09-25 13:35:00'),
    (68, 128.70, '2026-09-25 13:35:00'),
    (69, 0.89, '2026-09-25 12:35:00'),
    (70, 17.28, '2026-09-25 09:35:00'),
    (71, 57.61, '2026-10-02 12:10:00'),
    (72, 7.54, '2026-10-02 09:10:00'),
    (73, 0.89, '2026-10-02 12:10:00'),
    (74, 133.91, '2026-10-06 09:00:00'),
    (75, 75.55, '2026-10-06 14:00:00'),
    (76, 0.71, '2026-10-06 13:00:00'),
    (77, 12.96, '2026-10-06 14:00:00'),
    (78, 115.18, '2026-10-07 15:45:00'),
    (79, 6.70, '2026-10-07 18:45:00'),
    (80, 0.73, '2026-10-07 14:45:00');

INSERT INTO lab_results (lab_order_item_id, result_value, resulted_at) VALUES
    (81, 232.26, '2026-10-09 12:25:00'),
    (82, 42.15, '2026-10-09 10:25:00'),
    (83, 169.99, '2026-10-09 10:25:00'),
    (84, 172.80, '2026-10-09 09:25:00'),
    (85, 16.09, '2026-10-13 09:10:00'),
    (86, 17.03, '2026-10-13 12:10:00'),
    (87, 185.12, '2026-10-13 09:10:00'),
    (88, 171.61, '2026-10-15 09:50:00'),
    (89, 119.39, '2026-10-15 08:50:00'),
    (90, 0.86, '2026-10-15 12:50:00'),
    (91, 12.07, '2026-10-15 11:50:00'),
    (92, 128.77, '2026-10-16 08:05:00'),
    (93, 76.33, '2026-10-16 13:05:00'),
    (94, 0.82, '2026-10-16 08:05:00'),
    (95, 17.44, '2026-10-16 11:05:00'),
    (96, 144.61, '2026-10-16 13:40:00'),
    (97, 7.16, '2026-10-16 12:40:00'),
    (98, 1.01, '2026-10-16 09:40:00'),
    (99, 161.31, '2026-10-20 14:45:00'),
    (100, 121.96, '2026-10-20 19:45:00'),
    (101, 0.68, '2026-10-20 16:45:00'),
    (102, 4.53, '2026-10-20 17:45:00'),
    (103, 183.44, '2026-10-21 08:10:00'),
    (104, 99.42, '2026-10-21 12:10:00'),
    (105, 0.68, '2026-10-21 10:10:00'),
    (106, 13.63, '2026-10-21 12:10:00'),
    (107, 160.13, '2026-10-21 11:25:00'),
    (108, 71.25, '2026-10-21 11:25:00'),
    (109, 0.75, '2026-10-21 11:25:00'),
    (110, 14.83, '2026-10-21 12:25:00'),
    (111, 15.66, '2026-10-21 09:50:00'),
    (112, 260.72, '2026-10-21 13:50:00'),
    (113, 7.76, '2026-10-21 12:50:00'),
    (114, 1.00, '2026-10-21 13:50:00'),
    (115, 182.23, '2026-10-21 10:40:00'),
    (116, 76.72, '2026-10-21 09:40:00'),
    (117, 0.98, '2026-10-21 09:40:00'),
    (118, 15.16, '2026-10-21 09:40:00'),
    (119, 154.26, '2026-10-21 09:45:00'),
    (120, 3.38, '2026-10-21 14:45:00');

INSERT INTO lab_results (lab_order_item_id, result_value, resulted_at) VALUES
    (121, 1.01, '2026-10-21 12:45:00'),
    (122, 6.12, '2026-10-21 17:10:00'),
    (123, 128.74, '2026-10-21 14:10:00'),
    (124, 13.76, '2026-10-21 16:10:00'),
    (125, 179.47, '2026-10-21 17:10:00'),
    (126, 122.95, '2026-10-21 19:10:00'),
    (127, 0.83, '2026-10-21 15:10:00'),
    (128, 13.02, '2026-10-21 18:10:00'),
    (129, 146.03, '2026-10-22 09:05:00'),
    (130, 6.82, '2026-10-22 11:05:00'),
    (131, 0.78, '2026-10-22 10:05:00'),
    (132, 15.15, '2026-10-22 12:00:00'),
    (133, 8.07, '2026-10-22 14:00:00'),
    (134, 400.50, '2026-10-22 14:00:00'),
    (135, 2.97, '2026-10-22 13:10:00'),
    (136, 7.33, '2026-10-22 10:10:00'),
    (137, 92.63, '2026-10-22 14:10:00'),
    (138, 136.51, '2026-10-22 18:40:00'),
    (139, 71.21, '2026-10-22 18:40:00'),
    (140, 0.96, '2026-10-22 16:40:00'),
    (141, 14.91, '2026-10-22 16:40:00'),
    (142, 6.37, '2026-10-23 15:20:00'),
    (143, 3.38, '2026-10-23 14:20:00'),
    (144, 141.40, '2026-10-23 17:20:00'),
    (145, 136.06, '2026-10-24 13:20:00'),
    (146, 116.33, '2026-10-24 13:20:00'),
    (147, 0.87, '2026-10-24 11:20:00'),
    (148, 16.17, '2026-10-24 10:20:00'),
    (149, 268.94, '2026-10-24 19:25:00'),
    (150, 234.22, '2026-10-24 19:25:00'),
    (151, 1.06, '2026-10-24 20:25:00'),
    (152, 17.42, '2026-10-24 20:25:00'),
    (153, 151.53, '2026-10-27 10:10:00'),
    (154, 104.72, '2026-10-27 11:10:00'),
    (155, 0.93, '2026-10-27 10:10:00'),
    (156, 13.08, '2026-10-27 10:10:00'),
    (157, 308.87, '2026-10-28 11:00:00'),
    (158, 55.39, '2026-10-28 13:00:00'),
    (159, 175.78, '2026-10-28 10:00:00'),
    (160, 43.05, '2026-10-28 11:00:00');

INSERT INTO lab_results (lab_order_item_id, result_value, resulted_at) VALUES
    (161, 129.68, '2026-10-29 16:40:00'),
    (162, 8.13, '2026-10-29 19:40:00'),
    (163, 1.01, '2026-10-29 19:40:00'),
    (164, 14.03, '2026-10-30 16:00:00'),
    (165, 385.91, '2026-10-30 18:00:00'),
    (166, 121.82, '2026-10-30 14:00:00'),
    (167, 139.02, '2026-10-30 21:30:00'),
    (168, 131.03, '2026-10-30 16:30:00'),
    (169, 0.76, '2026-10-30 21:30:00'),
    (170, 10.52, '2026-10-30 20:30:00'),
    (171, 252.04, '2026-10-31 12:25:00'),
    (172, 99.11, '2026-10-31 10:25:00'),
    (173, 1.03, '2026-10-31 09:25:00'),
    (174, 14.21, '2026-10-31 09:25:00'),
    (175, 188.91, '2026-11-03 08:45:00'),
    (176, 8.16, '2026-11-03 13:45:00'),
    (177, 62.02, '2026-11-03 10:45:00'),
    (178, 296.45, '2026-11-04 10:00:00'),
    (179, 46.13, '2026-11-04 09:00:00'),
    (180, 201.34, '2026-11-04 11:00:00'),
    (181, 191.64, '2026-11-04 10:00:00'),
    (182, 96.52, '2026-11-04 12:40:00'),
    (183, 53.46, '2026-11-04 10:40:00'),
    (184, 200.48, '2026-11-04 12:40:00'),
    (185, 35.70, '2026-11-04 13:40:00'),
    (186, 390.71, '2026-11-05 12:25:00'),
    (187, 2.83, '2026-11-05 09:25:00'),
    (188, 94.65, '2026-11-05 13:25:00'),
    (189, 185.80, '2026-11-05 18:15:00'),
    (190, 13.49, '2026-11-05 19:15:00'),
    (191, 76.25, '2026-11-05 16:15:00'),
    (192, 222.26, '2026-11-06 09:40:00'),
    (193, 12.79, '2026-11-06 10:40:00'),
    (194, 135.12, '2026-11-06 11:40:00'),
    (195, 141.19, '2026-11-07 19:50:00'),
    (196, 85.11, '2026-11-07 18:50:00'),
    (197, 326.36, '2026-11-07 16:50:00'),
    (198, 78.19, '2026-11-10 11:50:00'),
    (199, 50.84, '2026-11-10 08:50:00'),
    (200, 43.40, '2026-11-10 13:50:00');

INSERT INTO lab_results (lab_order_item_id, result_value, resulted_at) VALUES
    (201, 234.65, '2026-11-10 08:50:00'),
    (202, 312.00, '2026-11-10 10:05:00'),
    (203, 46.52, '2026-11-10 11:05:00'),
    (204, 167.54, '2026-11-10 09:05:00'),
    (205, 37.62, '2026-11-10 09:05:00'),
    (206, 113.07, '2026-11-10 10:50:00'),
    (207, 15.41, '2026-11-10 10:50:00'),
    (208, 0.96, '2026-11-10 09:50:00'),
    (209, 159.53, '2026-11-10 11:20:00'),
    (210, 60.09, '2026-11-10 12:20:00'),
    (211, 1.12, '2026-11-10 12:20:00'),
    (212, 17.49, '2026-11-10 15:20:00'),
    (213, 133.91, '2026-11-11 13:45:00'),
    (214, 8.33, '2026-11-11 12:45:00'),
    (215, 1.07, '2026-11-11 09:45:00'),
    (216, 137.47, '2026-11-11 12:10:00'),
    (217, 2.12, '2026-11-11 11:10:00'),
    (218, 14.12, '2026-11-11 10:10:00'),
    (219, 181.56, '2026-11-11 09:50:00'),
    (220, 91.47, '2026-11-11 09:50:00'),
    (221, 0.68, '2026-11-11 11:50:00'),
    (222, 13.30, '2026-11-11 13:50:00'),
    (223, 154.14, '2026-11-14 09:00:00'),
    (224, 7.12, '2026-11-14 11:00:00'),
    (225, 1.09, '2026-11-14 11:00:00'),
    (226, 238.22, '2026-11-14 10:00:00'),
    (227, 1.63, '2026-11-14 12:00:00'),
    (228, 95.98, '2026-11-14 12:00:00'),
    (229, 146.86, '2026-11-14 12:30:00'),
    (230, 7.04, '2026-11-14 10:30:00'),
    (231, 0.83, '2026-11-14 13:30:00'),
    (232, 154.72, '2026-11-14 18:05:00'),
    (233, 115.79, '2026-11-14 18:05:00'),
    (234, 1.13, '2026-11-14 18:05:00'),
    (235, 14.61, '2026-11-14 17:05:00'),
    (236, 305.60, '2026-11-17 13:20:00'),
    (237, 212.89, '2026-11-17 12:20:00'),
    (238, 0.93, '2026-11-17 11:20:00'),
    (239, 18.09, '2026-11-17 11:20:00'),
    (240, 15.18, '2026-11-17 10:30:00');

INSERT INTO lab_results (lab_order_item_id, result_value, resulted_at) VALUES
    (241, 5.54, '2026-11-17 09:30:00'),
    (242, 135.32, '2026-11-17 09:30:00'),
    (243, 169.67, '2026-11-18 09:10:00'),
    (244, 107.42, '2026-11-18 12:10:00'),
    (245, 0.87, '2026-11-18 10:10:00'),
    (246, 16.92, '2026-11-18 13:10:00'),
    (247, 172.08, '2026-11-18 13:50:00'),
    (248, 198.50, '2026-11-18 14:50:00'),
    (249, 1.05, '2026-11-18 12:50:00'),
    (250, 10.09, '2026-11-18 10:50:00'),
    (251, 126.60, '2026-11-19 14:30:00'),
    (252, 6.83, '2026-11-19 18:30:00'),
    (253, 0.69, '2026-11-19 17:30:00'),
    (254, 154.10, '2026-11-21 14:40:00'),
    (255, 2.56, '2026-11-21 18:40:00'),
    (256, 0.90, '2026-11-21 14:40:00'),
    (257, 239.87, '2026-11-21 18:00:00'),
    (258, 33.66, '2026-11-21 18:00:00'),
    (259, 201.91, '2026-11-21 18:00:00'),
    (260, 227.78, '2026-11-21 19:00:00'),
    (261, 156.01, '2026-11-25 14:00:00'),
    (262, 9.11, '2026-11-25 14:00:00'),
    (263, 21.82, '2026-11-25 14:00:00'),
    (264, 138.46, '2026-11-25 18:05:00'),
    (265, 135.63, '2026-11-25 17:05:00'),
    (266, 0.46, '2026-11-25 16:05:00'),
    (267, 12.23, '2026-11-25 18:05:00'),
    (268, 56.50, '2026-11-26 15:00:00'),
    (269, 7.53, '2026-11-26 15:00:00'),
    (270, 0.68, '2026-11-26 13:00:00'),
    (271, 80.11, '2026-11-26 16:00:00'),
    (272, 16.45, '2026-11-26 19:00:00'),
    (273, 161.60, '2026-11-26 18:00:00'),
    (274, 134.60, '2026-11-26 14:20:00'),
    (275, 8.22, '2026-11-26 15:20:00'),
    (276, 0.70, '2026-11-26 14:20:00'),
    (277, 159.38, '2026-11-26 18:40:00'),
    (278, 125.01, '2026-11-26 17:40:00'),
    (279, 1.06, '2026-11-26 19:40:00'),
    (280, 16.37, '2026-11-26 19:40:00');

INSERT INTO lab_results (lab_order_item_id, result_value, resulted_at) VALUES
    (281, 139.56, '2026-11-27 18:10:00'),
    (282, 7.30, '2026-11-27 15:10:00'),
    (283, 1.00, '2026-11-27 20:10:00'),
    (284, 84.49, '2026-11-28 13:20:00'),
    (285, 165.17, '2026-11-28 08:20:00'),
    (286, 270.23, '2026-11-28 12:20:00');

-- ---------------------------------------------------------------------
-- Encuestas de satisfacción (solo de atenciones)
-- ---------------------------------------------------------------------
INSERT INTO satisfaction_surveys (attendance_id, score, comment, answered_at) VALUES
    (4, 4, 'Buena atención, algo de espera', '2026-09-02 10:30:00'),
    (5, 4, 'Buena atención, algo de espera', '2026-09-03 10:00:00'),
    (7, 5, 'Excelente atención', '2026-09-03 15:45:00'),
    (11, 3, NULL, '2026-09-04 09:40:00'),
    (13, 4, 'Buena atención, algo de espera', '2026-09-08 09:45:00'),
    (16, 4, 'Buena atención, algo de espera', '2026-09-11 10:40:00'),
    (20, 5, 'Excelente atención', '2026-09-15 15:05:00'),
    (21, 5, 'Excelente atención', '2026-09-15 15:35:00'),
    (22, 5, 'Excelente atención', '2026-09-17 09:50:00'),
    (24, 4, NULL, '2026-09-17 11:10:00'),
    (26, 3, NULL, '2026-09-18 15:50:00'),
    (28, 5, 'Excelente atención', '2026-09-22 16:40:00'),
    (30, 4, 'Buena atención, algo de espera', '2026-09-23 10:00:00'),
    (31, 5, NULL, '2026-09-24 15:00:00'),
    (32, 4, NULL, '2026-09-24 15:45:00'),
    (33, 5, 'Excelente atención', '2026-09-24 16:00:00'),
    (34, 3, NULL, '2026-09-24 16:15:00'),
    (35, 2, 'Mucha espera en sala', '2026-09-25 09:25:00'),
    (36, 5, NULL, '2026-09-25 09:45:00'),
    (37, 2, NULL, '2026-09-25 09:50:00'),
    (38, 5, 'Excelente atención', '2026-09-25 10:25:00'),
    (40, 1, 'El médico llegó tarde', '2026-09-25 10:50:00'),
    (42, 5, NULL, '2026-09-25 15:00:00'),
    (43, 5, 'Excelente atención', '2026-09-25 16:15:00'),
    (46, 4, NULL, '2026-09-30 16:00:00'),
    (50, 3, NULL, '2026-10-02 09:10:00'),
    (51, 5, NULL, '2026-10-02 09:40:00'),
    (52, 4, NULL, '2026-10-02 10:00:00'),
    (54, 4, NULL, '2026-10-03 16:20:00'),
    (56, 2, 'Mucha espera en sala', '2026-10-06 09:00:00'),
    (58, 4, 'Buena atención, algo de espera', '2026-10-06 10:00:00'),
    (60, 5, NULL, '2026-10-07 09:25:00'),
    (61, 5, 'Excelente atención', '2026-10-07 15:45:00'),
    (63, 4, 'Buena atención, algo de espera', '2026-10-08 10:30:00'),
    (64, 4, NULL, '2026-10-09 09:25:00'),
    (66, 5, 'Excelente atención', '2026-10-09 16:00:00'),
    (68, 5, 'Excelente atención', '2026-10-13 09:10:00'),
    (69, 5, 'Excelente atención', '2026-10-14 15:20:00'),
    (70, 2, 'Mucha espera en sala', '2026-10-14 16:10:00'),
    (72, 4, NULL, '2026-10-14 16:50:00');

INSERT INTO satisfaction_surveys (attendance_id, score, comment, answered_at) VALUES
    (76, 4, NULL, '2026-10-16 09:40:00'),
    (77, 3, NULL, '2026-10-16 15:05:00'),
    (80, 4, 'Buena atención, algo de espera', '2026-10-17 15:25:00'),
    (81, 5, NULL, '2026-10-20 15:45:00'),
    (82, 4, 'Buena atención, algo de espera', '2026-10-21 09:10:00'),
    (83, 5, 'Excelente atención', '2026-10-21 09:25:00'),
    (84, 5, 'Excelente atención', '2026-10-21 09:50:00'),
    (87, 5, NULL, '2026-10-21 10:45:00'),
    (90, 2, NULL, '2026-10-21 16:10:00'),
    (93, 4, 'Buena atención, algo de espera', '2026-10-22 11:10:00'),
    (96, 3, NULL, '2026-10-22 17:50:00'),
    (97, 2, 'Mucha espera en sala', '2026-10-23 15:05:00'),
    (99, 3, NULL, '2026-10-23 15:40:00'),
    (101, 4, 'Buena atención, algo de espera', '2026-10-24 09:40:00'),
    (102, 5, 'Excelente atención', '2026-10-24 10:15:00'),
    (105, 2, NULL, '2026-10-24 16:25:00'),
    (106, 3, NULL, '2026-10-27 09:10:00'),
    (108, 5, 'Excelente atención', '2026-10-28 09:20:00'),
    (109, 4, 'Buena atención, algo de espera', '2026-10-28 10:05:00'),
    (116, 4, 'Buena atención, algo de espera', '2026-10-30 15:00:00'),
    (118, 3, NULL, '2026-10-31 09:40:00'),
    (122, 4, NULL, '2026-11-03 09:50:00'),
    (123, 3, NULL, '2026-11-03 09:50:00'),
    (128, 2, NULL, '2026-11-03 11:20:00'),
    (129, 4, 'Buena atención, algo de espera', '2026-11-03 15:00:00'),
    (135, 5, 'Excelente atención', '2026-11-05 15:10:00'),
    (136, 5, NULL, '2026-11-05 15:50:00'),
    (137, 5, 'Excelente atención', '2026-11-05 16:15:00'),
    (141, 5, NULL, '2026-11-06 10:40:00'),
    (143, 4, 'Buena atención, algo de espera', '2026-11-07 15:50:00'),
    (144, 5, NULL, '2026-11-10 09:30:00'),
    (146, 2, NULL, '2026-11-10 09:40:00'),
    (149, 4, 'Buena atención, algo de espera', '2026-11-10 10:50:00'),
    (150, 5, NULL, '2026-11-10 10:40:00'),
    (152, 4, 'Buena atención, algo de espera', '2026-11-11 09:45:00'),
    (155, 5, 'Excelente atención', '2026-11-11 10:50:00'),
    (156, 4, NULL, '2026-11-11 10:55:00'),
    (158, 4, 'Buena atención, algo de espera', '2026-11-12 10:00:00'),
    (160, 3, NULL, '2026-11-13 15:10:00'),
    (162, 3, NULL, '2026-11-14 09:30:00');

INSERT INTO satisfaction_surveys (attendance_id, score, comment, answered_at) VALUES
    (163, 4, 'Buena atención, algo de espera', '2026-11-14 10:00:00'),
    (164, 5, 'Excelente atención', '2026-11-14 10:00:00'),
    (165, 4, 'Buena atención, algo de espera', '2026-11-14 10:30:00'),
    (168, 5, NULL, '2026-11-17 09:10:00'),
    (169, 4, NULL, '2026-11-17 09:20:00'),
    (170, 4, 'Buena atención, algo de espera', '2026-11-17 09:30:00'),
    (172, 4, NULL, '2026-11-17 15:00:00'),
    (175, 5, NULL, '2026-11-18 10:50:00'),
    (176, 5, 'Excelente atención', '2026-11-19 10:00:00'),
    (177, 5, 'Excelente atención', '2026-11-19 15:30:00'),
    (180, 5, 'Excelente atención', '2026-11-21 17:00:00'),
    (181, 5, NULL, '2026-11-24 16:10:00'),
    (185, 3, NULL, '2026-11-25 10:30:00'),
    (187, 2, 'Mucha espera en sala', '2026-11-25 15:40:00'),
    (188, 5, NULL, '2026-11-25 16:05:00'),
    (191, 4, 'Buena atención, algo de espera', '2026-11-26 11:00:00'),
    (193, 4, NULL, '2026-11-26 15:00:00'),
    (195, 1, 'El médico llegó tarde', '2026-11-26 15:50:00'),
    (198, 4, NULL, '2026-11-27 16:10:00'),
    (199, 4, 'Buena atención, algo de espera', '2026-11-28 09:20:00'),
    (200, 4, 'Buena atención, algo de espera', '2026-11-28 16:05:00'),
    (203, 5, 'Excelente atención', '2026-12-01 15:05:00');

-- ---------------------------------------------------------------------
-- Facturas. Precio copiado de la tarifa vigente el día de la atención y copago del plan vigente ese día
-- ---------------------------------------------------------------------
-- Las atenciones [201, 202, 203, 204] quedan SIN facturar para probar sp_facturar_atencion.
INSERT INTO invoices (invoice_number, attendance_id, insurer_id, plan_id, copay_percentage, issued_at, total_amount, patient_amount, insurer_amount, status, voided_at, void_reason) VALUES
    ('FV-000001', 1, 5, 2, 5.00, '2026-09-01', 75300.00, 3765.00, 71535.00, 'PAGADA', NULL, NULL),  -- id 1
    ('FV-000002', 2, NULL, 4, 100.00, '2026-09-01', 102300.00, 102300.00, 0.00, 'PAGADA', NULL, NULL),  -- id 2
    ('FV-000003', 3, 1, 1, 15.00, '2026-09-01', 69800.00, 10470.00, 59330.00, 'PARCIAL', NULL, NULL),  -- id 3
    ('FV-000004', 4, 5, 2, 5.00, '2026-09-01', 61400.00, 3070.00, 58330.00, 'PARCIAL', NULL, NULL),  -- id 4
    ('FV-000005', 5, 5, 2, 5.00, '2026-09-02', 30700.00, 1535.00, 29165.00, 'PAGADA', NULL, NULL),  -- id 5
    ('FV-000006', 6, 2, 1, 15.00, '2026-09-02', 38400.00, 5760.00, 32640.00, 'PAGADA', NULL, NULL),  -- id 6
    ('FV-000007', 7, 1, 1, 15.00, '2026-09-02', 94200.00, 14130.00, 80070.00, 'PAGADA', NULL, NULL),  -- id 7
    ('FV-000008', 8, 6, 1, 15.00, '2026-09-02', 51000.00, 7650.00, 43350.00, 'PAGADA', NULL, NULL),  -- id 8
    ('FV-000009', 9, 1, 1, 15.00, '2026-09-02', 115100.00, 17265.00, 97835.00, 'PAGADA', NULL, NULL),  -- id 9
    ('FV-000010', 10, 1, 2, 5.00, '2026-09-03', 61400.00, 3070.00, 58330.00, 'PAGADA', NULL, NULL),  -- id 10
    ('FV-000011', 11, 1, 1, 15.00, '2026-09-03', 94200.00, 14130.00, 80070.00, 'PARCIAL', NULL, NULL),  -- id 11
    ('FV-000012', 12, 5, 2, 5.00, '2026-09-07', 75300.00, 3765.00, 71535.00, 'PAGADA', NULL, NULL),  -- id 12
    ('FV-000013', 13, 5, 2, 5.00, '2026-09-07', 36300.00, 1815.00, 34485.00, 'PAGADA', NULL, NULL),  -- id 13
    ('FV-000014', 14, 5, 2, 5.00, '2026-09-08', 75300.00, 3765.00, 71535.00, 'PAGADA', NULL, NULL),  -- id 14
    ('FV-000015', 15, 10, 3, 20.00, '2026-09-10', 106900.00, 21380.00, 85520.00, 'PAGADA', NULL, NULL),  -- id 15
    ('FV-000016', 16, 1, 2, 5.00, '2026-09-10', 36300.00, 1815.00, 34485.00, 'PAGADA', NULL, NULL),  -- id 16
    ('FV-000017', 17, 8, 3, 20.00, '2026-09-11', 58800.00, 11760.00, 47040.00, 'PAGADA', NULL, NULL),  -- id 17
    ('FV-000018', 18, 10, 3, 20.00, '2026-09-11', 58800.00, 11760.00, 47040.00, 'PAGADA', NULL, NULL),  -- id 18
    ('FV-000019', 19, 2, 1, 15.00, '2026-09-14', 38400.00, 5760.00, 32640.00, 'PAGADA', NULL, NULL),  -- id 19
    ('FV-000020', 20, 6, 1, 15.00, '2026-09-14', 106800.00, 16020.00, 90780.00, 'PAGADA', NULL, NULL),  -- id 20
    ('FV-000021', 21, 1, 1, 15.00, '2026-09-14', 94200.00, 14130.00, 80070.00, 'PAGADA', NULL, NULL),  -- id 21
    ('FV-000022', 22, 9, 3, 20.00, '2026-09-16', 235300.00, 47060.00, 188240.00, 'PAGADA', NULL, NULL),  -- id 22
    ('FV-000023', 23, 3, 1, 15.00, '2026-09-16', 51000.00, 7650.00, 43350.00, 'PAGADA', NULL, NULL),  -- id 23
    ('FV-000024', 24, 6, 1, 15.00, '2026-09-16', 89300.00, 13395.00, 75905.00, 'PARCIAL', NULL, NULL),  -- id 24
    ('FV-000025', 25, 8, 3, 20.00, '2026-09-17', 117600.00, 23520.00, 94080.00, 'PAGADA', NULL, NULL),  -- id 25
    ('FV-000026', 26, 3, 1, 15.00, '2026-09-17', 76700.00, 11505.00, 65195.00, 'PAGADA', NULL, NULL),  -- id 26
    ('FV-000027', 27, 5, 2, 5.00, '2026-09-21', 40700.00, 2035.00, 38665.00, 'PAGADA', NULL, NULL),  -- id 27
    ('FV-000028', 28, 4, 1, 15.00, '2026-09-21', 53700.00, 8055.00, 45645.00, 'PAGADA', NULL, NULL),  -- id 28
    ('FV-000029', 29, 6, 1, 15.00, '2026-09-22', 181300.00, 27195.00, 154105.00, 'PAGADA', NULL, NULL),  -- id 29
    ('FV-000030', 30, 5, 2, 5.00, '2026-09-22', 122700.00, 6135.00, 116565.00, 'PAGADA', NULL, NULL),  -- id 30
    ('FV-000031', 31, 3, 1, 15.00, '2026-09-23', 76700.00, 11505.00, 65195.00, 'PARCIAL', NULL, NULL),  -- id 31
    ('FV-000032', 32, 1, 1, 15.00, '2026-09-23', 69800.00, 10470.00, 59330.00, 'PAGADA', NULL, NULL),  -- id 32
    ('FV-000033', 33, 5, 2, 5.00, '2026-09-23', 61400.00, 3070.00, 58330.00, 'PAGADA', NULL, NULL),  -- id 33
    ('FV-000034', 34, 3, 1, 15.00, '2026-09-23', 76700.00, 11505.00, 65195.00, 'PAGADA', NULL, NULL),  -- id 34
    ('FV-000035', 35, 3, 1, 15.00, '2026-09-24', 181300.00, 27195.00, 154105.00, 'PAGADA', NULL, NULL),  -- id 35
    ('FV-000036', 36, 1, 1, 15.00, '2026-09-24', 153500.00, 23025.00, 130475.00, 'PAGADA', NULL, NULL),  -- id 36
    ('FV-000037', 37, 5, 2, 5.00, '2026-09-24', 122700.00, 6135.00, 116565.00, 'PARCIAL', NULL, NULL),  -- id 37
    ('FV-000038', 38, 1, 1, 15.00, '2026-09-24', 153500.00, 23025.00, 130475.00, 'PAGADA', NULL, NULL),  -- id 38
    ('FV-000039', 39, 5, 2, 5.00, '2026-09-24', 108800.00, 5440.00, 103360.00, 'PAGADA', NULL, NULL),  -- id 39
    ('FV-000040', 40, 5, 2, 5.00, '2026-09-24', 145100.00, 7255.00, 137845.00, 'PAGADA', NULL, NULL);  -- id 40

INSERT INTO invoices (invoice_number, attendance_id, insurer_id, plan_id, copay_percentage, issued_at, total_amount, patient_amount, insurer_amount, status, voided_at, void_reason) VALUES
    ('FV-000041', 41, 5, 2, 5.00, '2026-09-24', 75300.00, 3765.00, 71535.00, 'PAGADA', NULL, NULL),  -- id 41
    ('FV-000042', 42, 3, 1, 15.00, '2026-09-24', 94200.00, 14130.00, 80070.00, 'PAGADA', NULL, NULL),  -- id 42
    ('FV-000043', 43, 3, 1, 15.00, '2026-09-24', 76700.00, 11505.00, 65195.00, 'PAGADA', NULL, NULL),  -- id 43
    ('FV-000044', 44, 5, 2, 5.00, '2026-09-25', 30700.00, 1535.00, 29165.00, 'PAGADA', NULL, NULL),  -- id 44
    ('FV-000045', 45, 3, 1, 15.00, '2026-09-28', 94200.00, 14130.00, 80070.00, 'PAGADA', NULL, NULL),  -- id 45
    ('FV-000046', 46, 3, 1, 15.00, '2026-09-29', 45400.00, 6810.00, 38590.00, 'PAGADA', NULL, NULL),  -- id 46
    ('FV-000047', 47, 5, 2, 5.00, '2026-09-29', 46300.00, 2315.00, 43985.00, 'PAGADA', NULL, NULL),  -- id 47
    ('FV-000048', 48, 1, 1, 15.00, '2026-09-30', 97600.00, 14640.00, 82960.00, 'PAGADA', NULL, NULL),  -- id 48
    ('FV-000049', 49, 5, 2, 5.00, '2026-10-01', 75300.00, 3765.00, 71535.00, 'PAGADA', NULL, NULL),  -- id 49
    ('FV-000050', 50, 5, 2, 5.00, '2026-10-01', 145100.00, 7255.00, 137845.00, 'PAGADA', NULL, NULL),  -- id 50
    ('FV-000051', 51, 2, 1, 15.00, '2026-10-01', 76700.00, 11505.00, 65195.00, 'PAGADA', NULL, NULL),  -- id 51
    ('FV-000052', 52, 10, 3, 20.00, '2026-10-01', 208500.00, 41700.00, 166800.00, 'PAGADA', NULL, NULL),  -- id 52
    ('FV-000053', 53, 5, 2, 5.00, '2026-10-02', 61400.00, 3070.00, 58330.00, 'PAGADA', NULL, NULL),  -- id 53
    ('FV-000054', 54, 10, 3, 20.00, '2026-10-02', 144400.00, 28880.00, 115520.00, 'PARCIAL', NULL, NULL),  -- id 54
    ('FV-000055', 55, 5, 2, 5.00, '2026-10-02', 61400.00, 3070.00, 58330.00, 'PARCIAL', NULL, NULL),  -- id 55
    ('FV-000056', 56, 3, 1, 15.00, '2026-10-05', 76700.00, 11505.00, 65195.00, 'PARCIAL', NULL, NULL),  -- id 56
    ('FV-000057', 57, 1, 1, 15.00, '2026-10-05', 94200.00, 14130.00, 80070.00, 'PAGADA', NULL, NULL),  -- id 57
    ('FV-000058', 58, 1, 1, 15.00, '2026-10-05', 153500.00, 23025.00, 130475.00, 'PAGADA', NULL, NULL),  -- id 58
    ('FV-000059', 59, 5, 2, 5.00, '2026-10-06', 108800.00, 5440.00, 103360.00, 'PAGADA', NULL, NULL),  -- id 59
    ('FV-000060', 60, 5, 2, 5.00, '2026-10-06', 108800.00, 5440.00, 103360.00, 'PARCIAL', NULL, NULL),  -- id 60
    ('FV-000061', 61, 6, 1, 15.00, '2026-10-06', 82400.00, 12360.00, 70040.00, 'PAGADA', NULL, NULL),  -- id 61
    ('FV-000062', 62, 4, 1, 15.00, '2026-10-07', 62800.00, 9420.00, 53380.00, 'PAGADA', NULL, NULL),  -- id 62
    ('FV-000063', 63, 1, 1, 15.00, '2026-10-07', 38400.00, 5760.00, 32640.00, 'PARCIAL', NULL, NULL),  -- id 63
    ('FV-000064', 64, 4, 2, 5.00, '2026-10-08', 108800.00, 5440.00, 103360.00, 'PARCIAL', NULL, NULL),  -- id 64
    ('FV-000065', 65, 3, 1, 15.00, '2026-10-08', 76700.00, 11505.00, 65195.00, 'PAGADA', NULL, NULL),  -- id 65
    ('FV-000066', 66, 5, 2, 5.00, '2026-10-08', 55800.00, 2790.00, 53010.00, 'PAGADA', NULL, NULL),  -- id 66
    ('FV-000067', 67, 3, 1, 15.00, '2026-10-09', 62800.00, 9420.00, 53380.00, 'PAGADA', NULL, NULL),  -- id 67
    ('FV-000068', 68, 7, 1, 15.00, '2026-10-12', 38400.00, 5760.00, 32640.00, 'PAGADA', NULL, NULL),  -- id 68
    ('FV-000069', 69, 3, 1, 15.00, '2026-10-13', 76700.00, 11505.00, 65195.00, 'PAGADA', NULL, NULL),  -- id 69
    ('FV-000070', 70, 6, 1, 15.00, '2026-10-13', 94200.00, 14130.00, 80070.00, 'ANULADA', '2026-10-15 10:30:00', 'Error en el plan del paciente al facturar'),  -- id 70
    ('FV-000071', 71, 3, 1, 15.00, '2026-10-13', 83700.00, 12555.00, 71145.00, 'PAGADA', NULL, NULL),  -- id 71
    ('FV-000072', 72, 3, 1, 15.00, '2026-10-13', 76700.00, 11505.00, 65195.00, 'PAGADA', NULL, NULL),  -- id 72
    ('FV-000073', 73, 1, 2, 5.00, '2026-10-14', 30700.00, 1535.00, 29165.00, 'PAGADA', NULL, NULL),  -- id 73
    ('FV-000074', 74, 1, 1, 15.00, '2026-10-14', 53700.00, 8055.00, 45645.00, 'PAGADA', NULL, NULL),  -- id 74
    ('FV-000075', 75, 1, 1, 15.00, '2026-10-15', 76700.00, 11505.00, 65195.00, 'PAGADA', NULL, NULL),  -- id 75
    ('FV-000076', 76, 3, 1, 15.00, '2026-10-15', 94200.00, 14130.00, 80070.00, 'PAGADA', NULL, NULL),  -- id 76
    ('FV-000077', 77, 9, 3, 20.00, '2026-10-15', 101700.00, 20340.00, 81360.00, 'PAGADA', NULL, NULL),  -- id 77
    ('FV-000078', 78, 6, 1, 15.00, '2026-10-15', 58000.00, 8700.00, 49300.00, 'PAGADA', NULL, NULL),  -- id 78
    ('FV-000079', 79, NULL, 4, 100.00, '2026-10-16', 125600.00, 125600.00, 0.00, 'PAGADA', NULL, NULL),  -- id 79
    ('FV-000080', 80, 1, 1, 15.00, '2026-10-16', 38400.00, 5760.00, 32640.00, 'PAGADA', NULL, NULL);  -- id 80

INSERT INTO invoices (invoice_number, attendance_id, insurer_id, plan_id, copay_percentage, issued_at, total_amount, patient_amount, insurer_amount, status, voided_at, void_reason) VALUES
    ('FV-000081', 81, 5, 2, 5.00, '2026-10-19', 55800.00, 2790.00, 53010.00, 'PAGADA', NULL, NULL),  -- id 81
    ('FV-000082', 82, 1, 2, 5.00, '2026-10-20', 61400.00, 3070.00, 58330.00, 'PAGADA', NULL, NULL),  -- id 82
    ('FV-000083', 83, 5, 2, 5.00, '2026-10-20', 43000.00, 2150.00, 40850.00, 'PAGADA', NULL, NULL),  -- id 83
    ('FV-000084', 84, 9, 3, 20.00, '2026-10-20', 235300.00, 47060.00, 188240.00, 'PARCIAL', NULL, NULL),  -- id 84
    ('FV-000085', 85, 1, 1, 15.00, '2026-10-20', 45400.00, 6810.00, 38590.00, 'PARCIAL', NULL, NULL),  -- id 85
    ('FV-000086', 86, 1, 2, 5.00, '2026-10-20', 61400.00, 3070.00, 58330.00, 'PENDIENTE', NULL, NULL),  -- id 86
    ('FV-000087', 87, 6, 1, 15.00, '2026-10-20', 136000.00, 20400.00, 115600.00, 'PARCIAL', NULL, NULL),  -- id 87
    ('FV-000088', 88, 8, 3, 20.00, '2026-10-20', 82300.00, 16460.00, 65840.00, 'PARCIAL', NULL, NULL),  -- id 88
    ('FV-000089', 89, 10, 3, 20.00, '2026-10-20', 106900.00, 21380.00, 85520.00, 'PENDIENTE', NULL, NULL),  -- id 89
    ('FV-000090', 90, 1, 1, 15.00, '2026-10-20', 38400.00, 5760.00, 32640.00, 'PAGADA', NULL, NULL),  -- id 90
    ('FV-000091', 91, 5, 2, 5.00, '2026-10-21', 65800.00, 3290.00, 62510.00, 'PARCIAL', NULL, NULL),  -- id 91
    ('FV-000092', 92, NULL, 4, 100.00, '2026-10-21', 51200.00, 51200.00, 0.00, 'PAGADA', NULL, NULL),  -- id 92
    ('FV-000093', 93, 9, 3, 20.00, '2026-10-21', 58800.00, 11760.00, 47040.00, 'PAGADA', NULL, NULL),  -- id 93
    ('FV-000094', 94, 9, 3, 20.00, '2026-10-21', 101700.00, 20340.00, 81360.00, 'PAGADA', NULL, NULL),  -- id 94
    ('FV-000095', 95, 5, 2, 5.00, '2026-10-21', 43000.00, 2150.00, 40850.00, 'PAGADA', NULL, NULL),  -- id 95
    ('FV-000096', 96, 2, 1, 15.00, '2026-10-21', 69800.00, 10470.00, 59330.00, 'PAGADA', NULL, NULL),  -- id 96
    ('FV-000097', 97, 5, 2, 5.00, '2026-10-22', 30700.00, 1535.00, 29165.00, 'PAGADA', NULL, NULL),  -- id 97
    ('FV-000098', 98, 7, 1, 15.00, '2026-10-22', 38400.00, 5760.00, 32640.00, 'PARCIAL', NULL, NULL),  -- id 98
    ('FV-000099', 99, 7, 1, 15.00, '2026-10-22', 69800.00, 10470.00, 59330.00, 'PAGADA', NULL, NULL),  -- id 99
    ('FV-000100', 100, 5, 2, 5.00, '2026-10-23', 75300.00, 3765.00, 71535.00, 'PAGADA', NULL, NULL),  -- id 100
    ('FV-000101', 101, 6, 1, 15.00, '2026-10-23', 38400.00, 5760.00, 32640.00, 'PAGADA', NULL, NULL),  -- id 101
    ('FV-000102', 102, 6, 1, 15.00, '2026-10-23', 51000.00, 7650.00, 43350.00, 'PAGADA', NULL, NULL),  -- id 102
    ('FV-000103', 103, 1, 2, 5.00, '2026-10-23', 36300.00, 1815.00, 34485.00, 'PAGADA', NULL, NULL),  -- id 103
    ('FV-000104', 104, 1, 2, 5.00, '2026-10-23', 61400.00, 3070.00, 58330.00, 'PAGADA', NULL, NULL),  -- id 104
    ('FV-000105', 105, 1, 1, 15.00, '2026-10-23', 76700.00, 11505.00, 65195.00, 'PARCIAL', NULL, NULL),  -- id 105
    ('FV-000106', 106, 10, 3, 20.00, '2026-10-26', 82300.00, 16460.00, 65840.00, 'PENDIENTE', NULL, NULL),  -- id 106
    ('FV-000107', 107, 2, 1, 15.00, '2026-10-26', 38400.00, 5760.00, 32640.00, 'PENDIENTE', NULL, NULL),  -- id 107
    ('FV-000108', 108, 4, 1, 15.00, '2026-10-27', 94200.00, 14130.00, 80070.00, 'PAGADA', NULL, NULL),  -- id 108
    ('FV-000109', 109, 5, 2, 5.00, '2026-10-27', 36300.00, 1815.00, 34485.00, 'PAGADA', NULL, NULL),  -- id 109
    ('FV-000110', 110, 4, 1, 15.00, '2026-10-27', 136000.00, 20400.00, 115600.00, 'PARCIAL', NULL, NULL),  -- id 110
    ('FV-000111', 111, 4, 2, 5.00, '2026-10-27', 55800.00, 2790.00, 53010.00, 'PAGADA', NULL, NULL),  -- id 111
    ('FV-000112', 112, 10, 3, 20.00, '2026-10-27', 106900.00, 21380.00, 85520.00, 'PAGADA', NULL, NULL),  -- id 112
    ('FV-000113', 113, 2, 1, 15.00, '2026-10-27', 38400.00, 5760.00, 32640.00, 'PAGADA', NULL, NULL),  -- id 113
    ('FV-000114', 114, 3, 1, 15.00, '2026-10-28', 45400.00, 6810.00, 38590.00, 'PAGADA', NULL, NULL),  -- id 114
    ('FV-000115', 115, 3, 1, 15.00, '2026-10-28', 82400.00, 12360.00, 70040.00, 'PAGADA', NULL, NULL),  -- id 115
    ('FV-000116', 116, 7, 1, 15.00, '2026-10-29', 38400.00, 5760.00, 32640.00, 'PENDIENTE', NULL, NULL),  -- id 116
    ('FV-000117', 117, 1, 2, 5.00, '2026-10-29', 43000.00, 2150.00, 40850.00, 'PARCIAL', NULL, NULL),  -- id 117
    ('FV-000118', 118, 2, 1, 15.00, '2026-10-30', 38400.00, 5760.00, 32640.00, 'PARCIAL', NULL, NULL),  -- id 118
    ('FV-000119', 119, 1, 1, 15.00, '2026-10-30', 53700.00, 8055.00, 45645.00, 'PARCIAL', NULL, NULL),  -- id 119
    ('FV-000120', 120, 3, 1, 15.00, '2026-11-02', 75100.00, 11265.00, 63835.00, 'PAGADA', NULL, NULL);  -- id 120

INSERT INTO invoices (invoice_number, attendance_id, insurer_id, plan_id, copay_percentage, issued_at, total_amount, patient_amount, insurer_amount, status, voided_at, void_reason) VALUES
    ('FV-000121', 121, 3, 1, 15.00, '2026-11-02', 101300.00, 15195.00, 86105.00, 'PAGADA', NULL, NULL),  -- id 121
    ('FV-000122', 122, 4, 2, 5.00, '2026-11-02', 33000.00, 1650.00, 31350.00, 'PENDIENTE', NULL, NULL),  -- id 122
    ('FV-000123', 123, 8, 3, 20.00, '2026-11-02', 63200.00, 12640.00, 50560.00, 'PAGADA', NULL, NULL),  -- id 123
    ('FV-000124', 124, 1, 1, 15.00, '2026-11-02', 41300.00, 6195.00, 35105.00, 'PENDIENTE', NULL, NULL),  -- id 124
    ('FV-000125', 125, 4, 1, 15.00, '2026-11-02', 195000.00, 29250.00, 165750.00, 'PARCIAL', NULL, NULL),  -- id 125
    ('FV-000126', 126, NULL, 4, 100.00, '2026-11-02', 100000.00, 100000.00, 0.00, 'PENDIENTE', NULL, NULL),  -- id 126
    ('FV-000127', 127, 6, 1, 15.00, '2026-11-02', 67500.00, 10125.00, 57375.00, 'PAGADA', NULL, NULL),  -- id 127
    ('FV-000128', 128, 4, 1, 15.00, '2026-11-02', 90000.00, 13500.00, 76500.00, 'PAGADA', NULL, NULL),  -- id 128
    ('FV-000129', 129, 6, 1, 15.00, '2026-11-02', 82500.00, 12375.00, 70125.00, 'PAGADA', NULL, NULL),  -- id 129
    ('FV-000130', 130, 1, 2, 5.00, '2026-11-02', 66000.00, 3300.00, 62700.00, 'PARCIAL', NULL, NULL),  -- id 130
    ('FV-000131', 131, 3, 1, 15.00, '2026-11-02', 82500.00, 12375.00, 70125.00, 'PAGADA', NULL, NULL),  -- id 131
    ('FV-000132', 132, 5, 2, 5.00, '2026-11-03', 132000.00, 6600.00, 125400.00, 'PAGADA', NULL, NULL),  -- id 132
    ('FV-000133', 133, 5, 2, 5.00, '2026-11-03', 132000.00, 6600.00, 125400.00, 'PAGADA', NULL, NULL),  -- id 133
    ('FV-000134', 134, 7, 1, 15.00, '2026-11-04', 41300.00, 6195.00, 35105.00, 'PARCIAL', NULL, NULL),  -- id 134
    ('FV-000135', 135, 3, 1, 15.00, '2026-11-04', 82500.00, 12375.00, 70125.00, 'PENDIENTE', NULL, NULL),  -- id 135
    ('FV-000136', 136, 4, 1, 15.00, '2026-11-04', 41300.00, 6195.00, 35105.00, 'PAGADA', NULL, NULL),  -- id 136
    ('FV-000137', 137, 5, 2, 5.00, '2026-11-04', 33000.00, 1650.00, 31350.00, 'PENDIENTE', NULL, NULL),  -- id 137
    ('FV-000138', 138, 6, 1, 15.00, '2026-11-04', 41300.00, 6195.00, 35105.00, 'PARCIAL', NULL, NULL),  -- id 138
    ('FV-000139', 139, 1, 1, 15.00, '2026-11-05', 82500.00, 12375.00, 70125.00, 'PARCIAL', NULL, NULL),  -- id 139
    ('FV-000140', 140, 7, 1, 15.00, '2026-11-05', 105000.00, 15750.00, 89250.00, 'PAGADA', NULL, NULL),  -- id 140
    ('FV-000141', 141, 1, 2, 5.00, '2026-11-05', 46200.00, 2310.00, 43890.00, 'PENDIENTE', NULL, NULL),  -- id 141
    ('FV-000142', 142, 1, 1, 15.00, '2026-11-06', 71300.00, 10695.00, 60605.00, 'PARCIAL', NULL, NULL),  -- id 142
    ('FV-000143', 143, NULL, 4, 100.00, '2026-11-06', 55000.00, 55000.00, 0.00, 'PARCIAL', NULL, NULL),  -- id 143
    ('FV-000144', 144, 7, 1, 15.00, '2026-11-09', 90000.00, 13500.00, 76500.00, 'PENDIENTE', NULL, NULL),  -- id 144
    ('FV-000145', 145, 9, 3, 20.00, '2026-11-09', 224200.00, 44840.00, 179360.00, 'PARCIAL', NULL, NULL),  -- id 145
    ('FV-000146', 146, 1, 1, 15.00, '2026-11-09', 41300.00, 6195.00, 35105.00, 'PARCIAL', NULL, NULL),  -- id 146
    ('FV-000147', 147, 10, 3, 20.00, '2026-11-09', 63200.00, 12640.00, 50560.00, 'PAGADA', NULL, NULL),  -- id 147
    ('FV-000148', 148, 5, 2, 5.00, '2026-11-09', 132000.00, 6600.00, 125400.00, 'PAGADA', NULL, NULL),  -- id 148
    ('FV-000149', 149, 1, 1, 15.00, '2026-11-09', 57800.00, 8670.00, 49130.00, 'ANULADA', '2026-11-11 10:30:00', 'Error en el plan del paciente al facturar'),  -- id 149
    ('FV-000150', 150, 3, 1, 15.00, '2026-11-09', 41300.00, 6195.00, 35105.00, 'PARCIAL', NULL, NULL),  -- id 150
    ('FV-000151', 151, 5, 2, 5.00, '2026-11-09', 33000.00, 1650.00, 31350.00, 'PENDIENTE', NULL, NULL),  -- id 151
    ('FV-000152', 152, 5, 2, 5.00, '2026-11-10', 81000.00, 4050.00, 76950.00, 'PAGADA', NULL, NULL),  -- id 152
    ('FV-000153', 153, 5, 2, 5.00, '2026-11-10', 43800.00, 2190.00, 41610.00, 'PARCIAL', NULL, NULL),  -- id 153
    ('FV-000154', 154, 8, 3, 20.00, '2026-11-10', 88500.00, 17700.00, 70800.00, 'PARCIAL', NULL, NULL),  -- id 154
    ('FV-000155', 155, 10, 3, 20.00, '2026-11-10', 63200.00, 12640.00, 50560.00, 'PENDIENTE', NULL, NULL),  -- id 155
    ('FV-000156', 156, 3, 1, 15.00, '2026-11-10', 101300.00, 15195.00, 86105.00, 'PENDIENTE', NULL, NULL),  -- id 156
    ('FV-000157', 157, 2, 1, 15.00, '2026-11-10', 82500.00, 12375.00, 70125.00, 'PARCIAL', NULL, NULL),  -- id 157
    ('FV-000158', 158, NULL, 4, 100.00, '2026-11-11', 55000.00, 55000.00, 0.00, 'PAGADA', NULL, NULL),  -- id 158
    ('FV-000159', 159, 3, 1, 15.00, '2026-11-11', 82500.00, 12375.00, 70125.00, 'PAGADA', NULL, NULL),  -- id 159
    ('FV-000160', 160, 3, 1, 15.00, '2026-11-12', 41300.00, 6195.00, 35105.00, 'PARCIAL', NULL, NULL);  -- id 160

INSERT INTO invoices (invoice_number, attendance_id, insurer_id, plan_id, copay_percentage, issued_at, total_amount, patient_amount, insurer_amount, status, voided_at, void_reason) VALUES
    ('FV-000161', 161, 7, 1, 15.00, '2026-11-13', 90000.00, 13500.00, 76500.00, 'PAGADA', NULL, NULL),  -- id 161
    ('FV-000162', 162, 2, 1, 15.00, '2026-11-13', 41300.00, 6195.00, 35105.00, 'PARCIAL', NULL, NULL),  -- id 162
    ('FV-000163', 163, 5, 2, 5.00, '2026-11-13', 43800.00, 2190.00, 41610.00, 'PENDIENTE', NULL, NULL),  -- id 163
    ('FV-000164', 164, 1, 2, 5.00, '2026-11-13', 46200.00, 2310.00, 43890.00, 'PARCIAL', NULL, NULL),  -- id 164
    ('FV-000165', 165, 3, 1, 15.00, '2026-11-13', 54800.00, 8220.00, 46580.00, 'PAGADA', NULL, NULL),  -- id 165
    ('FV-000166', 166, 1, 1, 15.00, '2026-11-13', 63800.00, 9570.00, 54230.00, 'PARCIAL', NULL, NULL),  -- id 166
    ('FV-000167', 167, 1, 1, 15.00, '2026-11-13', 41300.00, 6195.00, 35105.00, 'PARCIAL', NULL, NULL),  -- id 167
    ('FV-000168', 168, 1, 2, 5.00, '2026-11-16', 66000.00, 3300.00, 62700.00, 'PENDIENTE', NULL, NULL),  -- id 168
    ('FV-000169', 169, 5, 2, 5.00, '2026-11-16', 66000.00, 3300.00, 62700.00, 'PENDIENTE', NULL, NULL),  -- id 169
    ('FV-000170', 170, 4, 2, 5.00, '2026-11-16', 46200.00, 2310.00, 43890.00, 'PARCIAL', NULL, NULL),  -- id 170
    ('FV-000171', 171, 8, 3, 20.00, '2026-11-16', 114900.00, 22980.00, 91920.00, 'PARCIAL', NULL, NULL),  -- id 171
    ('FV-000172', 172, 7, 1, 15.00, '2026-11-16', 82500.00, 12375.00, 70125.00, 'PARCIAL', NULL, NULL),  -- id 172
    ('FV-000173', 173, 1, 1, 15.00, '2026-11-17', 101300.00, 15195.00, 86105.00, 'PARCIAL', NULL, NULL),  -- id 173
    ('FV-000174', 174, 1, 2, 5.00, '2026-11-17', 60000.00, 3000.00, 57000.00, 'PENDIENTE', NULL, NULL),  -- id 174
    ('FV-000175', 175, 10, 3, 20.00, '2026-11-17', 63200.00, 12640.00, 50560.00, 'PARCIAL', NULL, NULL),  -- id 175
    ('FV-000176', 176, 7, 1, 15.00, '2026-11-18', 75100.00, 11265.00, 63835.00, 'PARCIAL', NULL, NULL),  -- id 176
    ('FV-000177', 177, 6, 1, 15.00, '2026-11-18', 114800.00, 17220.00, 97580.00, 'PARCIAL', NULL, NULL),  -- id 177
    ('FV-000178', 178, 3, 1, 15.00, '2026-11-19', 41300.00, 6195.00, 35105.00, 'PARCIAL', NULL, NULL),  -- id 178
    ('FV-000179', 179, 5, 2, 5.00, '2026-11-20', 91800.00, 4590.00, 87210.00, 'PARCIAL', NULL, NULL),  -- id 179
    ('FV-000180', 180, 4, 2, 5.00, '2026-11-20', 66000.00, 3300.00, 62700.00, 'PARCIAL', NULL, NULL),  -- id 180
    ('FV-000181', 181, 3, 1, 15.00, '2026-11-23', 114800.00, 17220.00, 97580.00, 'PARCIAL', NULL, NULL),  -- id 181
    ('FV-000182', 182, 5, 2, 5.00, '2026-11-23', 66000.00, 3300.00, 62700.00, 'PENDIENTE', NULL, NULL),  -- id 182
    ('FV-000183', 183, 2, 1, 15.00, '2026-11-24', 82500.00, 12375.00, 70125.00, 'PARCIAL', NULL, NULL),  -- id 183
    ('FV-000184', 184, 1, 1, 15.00, '2026-11-24', 57800.00, 8670.00, 49130.00, 'PENDIENTE', NULL, NULL),  -- id 184
    ('FV-000185', 185, 9, 3, 20.00, '2026-11-24', 299000.00, 59800.00, 239200.00, 'PARCIAL', NULL, NULL),  -- id 185
    ('FV-000186', 186, 2, 1, 15.00, '2026-11-24', 67500.00, 10125.00, 57375.00, 'PARCIAL', NULL, NULL),  -- id 186
    ('FV-000187', 187, 6, 1, 15.00, '2026-11-24', 90000.00, 13500.00, 76500.00, 'PENDIENTE', NULL, NULL),  -- id 187
    ('FV-000188', 188, 1, 1, 15.00, '2026-11-24', 75100.00, 11265.00, 63835.00, 'PARCIAL', NULL, NULL),  -- id 188
    ('FV-000189', 189, 3, 1, 15.00, '2026-11-24', 90000.00, 13500.00, 76500.00, 'PARCIAL', NULL, NULL),  -- id 189
    ('FV-000190', 190, 4, 2, 5.00, '2026-11-24', 33000.00, 1650.00, 31350.00, 'PARCIAL', NULL, NULL),  -- id 190
    ('FV-000191', 191, 5, 2, 5.00, '2026-11-25', 70800.00, 3540.00, 67260.00, 'PARCIAL', NULL, NULL),  -- id 191
    ('FV-000192', 192, 3, 1, 15.00, '2026-11-25', 82500.00, 12375.00, 70125.00, 'PENDIENTE', NULL, NULL),  -- id 192
    ('FV-000193', 193, 7, 1, 15.00, '2026-11-25', 41300.00, 6195.00, 35105.00, 'PARCIAL', NULL, NULL),  -- id 193
    ('FV-000194', 194, 6, 1, 15.00, '2026-11-25', 96000.00, 14400.00, 81600.00, 'PENDIENTE', NULL, NULL),  -- id 194
    ('FV-000195', 195, 4, 1, 15.00, '2026-11-25', 82500.00, 12375.00, 70125.00, 'PARCIAL', NULL, NULL),  -- id 195
    ('FV-000196', 196, 1, 1, 15.00, '2026-11-25', 57800.00, 8670.00, 49130.00, 'PARCIAL', NULL, NULL),  -- id 196
    ('FV-000197', 197, 7, 1, 15.00, '2026-11-26', 82500.00, 12375.00, 70125.00, 'PARCIAL', NULL, NULL),  -- id 197
    ('FV-000198', 198, 3, 1, 15.00, '2026-11-26', 54800.00, 8220.00, 46580.00, 'PARCIAL', NULL, NULL),  -- id 198
    ('FV-000199', 199, 4, 1, 15.00, '2026-11-27', 41300.00, 6195.00, 35105.00, 'PARCIAL', NULL, NULL),  -- id 199
    ('FV-000200', 200, 6, 1, 15.00, '2026-11-27', 54800.00, 8220.00, 46580.00, 'PARCIAL', NULL, NULL);  -- id 200

INSERT INTO invoice_items (invoice_id, service_id, quantity, unit_price) VALUES
    (1, 3, 1, 75300.00),
    (2, 4, 1, 102300.00),
    (3, 2, 1, 38400.00),
    (3, 9, 1, 31400.00),
    (4, 4, 1, 61400.00),
    (5, 2, 1, 30700.00),
    (6, 2, 1, 38400.00),
    (7, 3, 1, 94200.00),
    (8, 2, 1, 38400.00),
    (8, 8, 1, 12600.00),
    (9, 3, 1, 94200.00),
    (9, 12, 1, 20900.00),
    (10, 4, 1, 61400.00),
    (11, 3, 1, 94200.00),
    (12, 3, 1, 75300.00),
    (13, 1, 1, 36300.00),
    (14, 3, 1, 75300.00),
    (15, 2, 1, 58800.00),
    (15, 9, 1, 48100.00),
    (16, 1, 1, 36300.00),
    (17, 2, 1, 58800.00),
    (18, 2, 1, 58800.00),
    (19, 2, 1, 38400.00),
    (20, 3, 1, 94200.00),
    (20, 8, 1, 12600.00),
    (21, 3, 1, 94200.00),
    (22, 3, 1, 144400.00),
    (22, 7, 1, 90900.00),
    (23, 2, 1, 38400.00),
    (23, 8, 1, 12600.00),
    (24, 4, 1, 76700.00),
    (24, 8, 1, 12600.00),
    (25, 4, 1, 117600.00),
    (26, 4, 1, 76700.00),
    (27, 2, 1, 30700.00),
    (27, 8, 1, 10000.00),
    (28, 2, 1, 38400.00),
    (28, 10, 1, 15300.00),
    (29, 4, 1, 76700.00),
    (29, 11, 1, 104600.00);

INSERT INTO invoice_items (invoice_id, service_id, quantity, unit_price) VALUES
    (30, 3, 1, 75300.00),
    (30, 7, 1, 47400.00),
    (31, 4, 1, 76700.00),
    (32, 2, 1, 38400.00),
    (32, 9, 1, 31400.00),
    (33, 4, 1, 61400.00),
    (34, 4, 1, 76700.00),
    (35, 4, 1, 76700.00),
    (35, 11, 1, 104600.00),
    (36, 3, 1, 94200.00),
    (36, 7, 1, 59300.00),
    (37, 3, 1, 75300.00),
    (37, 7, 1, 47400.00),
    (38, 3, 1, 94200.00),
    (38, 7, 1, 59300.00),
    (39, 4, 1, 61400.00),
    (39, 7, 1, 47400.00),
    (40, 4, 1, 61400.00),
    (40, 11, 1, 83700.00),
    (41, 3, 1, 75300.00),
    (42, 3, 1, 94200.00),
    (43, 4, 1, 76700.00),
    (44, 2, 1, 30700.00),
    (45, 3, 1, 94200.00),
    (46, 1, 1, 45400.00),
    (47, 1, 1, 36300.00),
    (47, 8, 1, 10000.00),
    (48, 4, 1, 76700.00),
    (48, 12, 1, 20900.00),
    (49, 3, 1, 75300.00),
    (50, 4, 1, 61400.00),
    (50, 11, 1, 83700.00),
    (51, 4, 1, 76700.00),
    (52, 4, 1, 117600.00),
    (52, 7, 1, 90900.00),
    (53, 4, 1, 61400.00),
    (54, 3, 1, 144400.00),
    (55, 4, 1, 61400.00),
    (56, 4, 1, 76700.00),
    (57, 3, 1, 94200.00);

INSERT INTO invoice_items (invoice_id, service_id, quantity, unit_price) VALUES
    (58, 3, 1, 94200.00),
    (58, 7, 1, 59300.00),
    (59, 4, 1, 61400.00),
    (59, 7, 1, 47400.00),
    (60, 4, 1, 61400.00),
    (60, 7, 1, 47400.00),
    (61, 2, 1, 38400.00),
    (61, 9, 1, 31400.00),
    (61, 8, 1, 12600.00),
    (62, 5, 1, 62800.00),
    (63, 2, 1, 38400.00),
    (64, 4, 1, 61400.00),
    (64, 7, 1, 47400.00),
    (65, 4, 1, 76700.00),
    (66, 2, 1, 30700.00),
    (66, 9, 1, 25100.00),
    (67, 5, 1, 62800.00),
    (68, 2, 1, 38400.00),
    (69, 4, 1, 76700.00),
    (70, 3, 1, 94200.00),
    (71, 6, 1, 83700.00),
    (72, 4, 1, 76700.00),
    (73, 2, 1, 30700.00),
    (74, 2, 1, 38400.00),
    (74, 10, 1, 15300.00),
    (75, 4, 1, 76700.00),
    (76, 3, 1, 94200.00),
    (77, 1, 1, 69600.00),
    (77, 12, 1, 32100.00),
    (78, 1, 1, 45400.00),
    (78, 8, 1, 12600.00),
    (79, 3, 1, 125600.00),
    (80, 2, 1, 38400.00),
    (81, 2, 1, 30700.00),
    (81, 9, 1, 25100.00),
    (82, 4, 1, 61400.00),
    (83, 2, 1, 30700.00),
    (83, 10, 1, 12300.00),
    (84, 3, 1, 144400.00),
    (84, 7, 1, 90900.00);

INSERT INTO invoice_items (invoice_id, service_id, quantity, unit_price) VALUES
    (85, 1, 1, 45400.00),
    (86, 4, 1, 61400.00),
    (87, 4, 1, 76700.00),
    (87, 7, 1, 59300.00),
    (88, 2, 1, 58800.00),
    (88, 10, 1, 23500.00),
    (89, 2, 1, 58800.00),
    (89, 9, 1, 48100.00),
    (90, 2, 1, 38400.00),
    (91, 2, 1, 30700.00),
    (91, 9, 1, 25100.00),
    (91, 8, 1, 10000.00),
    (92, 2, 1, 51200.00),
    (93, 2, 1, 58800.00),
    (94, 1, 1, 69600.00),
    (94, 12, 1, 32100.00),
    (95, 2, 1, 30700.00),
    (95, 10, 1, 12300.00),
    (96, 2, 1, 38400.00),
    (96, 9, 1, 31400.00),
    (97, 2, 1, 30700.00),
    (98, 2, 1, 38400.00),
    (99, 2, 1, 38400.00),
    (99, 9, 1, 31400.00),
    (100, 3, 1, 75300.00),
    (101, 2, 1, 38400.00),
    (102, 2, 1, 38400.00),
    (102, 8, 1, 12600.00),
    (103, 1, 1, 36300.00),
    (104, 4, 1, 61400.00),
    (105, 4, 1, 76700.00),
    (106, 2, 1, 58800.00),
    (106, 10, 1, 23500.00),
    (107, 2, 1, 38400.00),
    (108, 3, 1, 94200.00),
    (109, 1, 1, 36300.00),
    (110, 4, 1, 76700.00),
    (110, 7, 1, 59300.00),
    (111, 2, 1, 30700.00),
    (111, 9, 1, 25100.00);

INSERT INTO invoice_items (invoice_id, service_id, quantity, unit_price) VALUES
    (112, 2, 1, 58800.00),
    (112, 9, 1, 48100.00),
    (113, 2, 1, 38400.00),
    (114, 1, 1, 45400.00),
    (115, 2, 1, 38400.00),
    (115, 9, 1, 31400.00),
    (115, 8, 1, 12600.00),
    (116, 2, 1, 38400.00),
    (117, 2, 1, 30700.00),
    (117, 10, 1, 12300.00),
    (118, 2, 1, 38400.00),
    (119, 2, 1, 38400.00),
    (119, 10, 1, 15300.00),
    (120, 2, 1, 41300.00),
    (120, 9, 1, 33800.00),
    (121, 3, 1, 101300.00),
    (122, 2, 1, 33000.00),
    (123, 2, 1, 63200.00),
    (124, 2, 1, 41300.00),
    (125, 4, 1, 82500.00),
    (125, 11, 1, 112500.00),
    (126, 2, 1, 55000.00),
    (126, 9, 1, 45000.00),
    (127, 5, 1, 67500.00),
    (128, 6, 1, 90000.00),
    (129, 4, 1, 82500.00),
    (130, 4, 1, 66000.00),
    (131, 4, 1, 82500.00),
    (132, 3, 1, 81000.00),
    (132, 7, 1, 51000.00),
    (133, 3, 1, 81000.00),
    (133, 7, 1, 51000.00),
    (134, 2, 1, 41300.00),
    (135, 4, 1, 82500.00),
    (136, 2, 1, 41300.00),
    (137, 2, 1, 33000.00),
    (138, 2, 1, 41300.00),
    (139, 4, 1, 82500.00),
    (140, 4, 1, 82500.00),
    (140, 12, 1, 22500.00);

INSERT INTO invoice_items (invoice_id, service_id, quantity, unit_price) VALUES
    (141, 2, 1, 33000.00),
    (141, 10, 1, 13200.00),
    (142, 1, 1, 48800.00),
    (142, 12, 1, 22500.00),
    (143, 2, 1, 55000.00),
    (144, 6, 1, 90000.00),
    (145, 4, 1, 126500.00),
    (145, 7, 1, 97700.00),
    (146, 2, 1, 41300.00),
    (147, 2, 1, 63200.00),
    (148, 3, 1, 81000.00),
    (148, 7, 1, 51000.00),
    (149, 2, 1, 41300.00),
    (149, 10, 1, 16500.00),
    (150, 2, 1, 41300.00),
    (151, 2, 1, 33000.00),
    (152, 3, 1, 81000.00),
    (153, 2, 1, 33000.00),
    (153, 8, 1, 10800.00),
    (154, 2, 1, 63200.00),
    (154, 10, 1, 25300.00),
    (155, 2, 1, 63200.00),
    (156, 3, 1, 101300.00),
    (157, 4, 1, 82500.00),
    (158, 2, 1, 55000.00),
    (159, 4, 1, 82500.00),
    (160, 2, 1, 41300.00),
    (161, 6, 1, 90000.00),
    (162, 2, 1, 41300.00),
    (163, 2, 1, 33000.00),
    (163, 8, 1, 10800.00),
    (164, 2, 1, 33000.00),
    (164, 10, 1, 13200.00),
    (165, 2, 1, 41300.00),
    (165, 8, 1, 13500.00),
    (166, 2, 1, 41300.00),
    (166, 12, 1, 22500.00),
    (167, 2, 1, 41300.00),
    (168, 4, 1, 66000.00),
    (169, 4, 1, 66000.00);

INSERT INTO invoice_items (invoice_id, service_id, quantity, unit_price) VALUES
    (170, 2, 1, 33000.00),
    (170, 10, 1, 13200.00),
    (171, 2, 1, 63200.00),
    (171, 9, 1, 51700.00),
    (172, 4, 1, 82500.00),
    (173, 3, 1, 101300.00),
    (174, 2, 1, 33000.00),
    (174, 9, 1, 27000.00),
    (175, 2, 1, 63200.00),
    (176, 2, 1, 41300.00),
    (176, 9, 1, 33800.00),
    (177, 3, 1, 101300.00),
    (177, 8, 1, 13500.00),
    (178, 2, 1, 41300.00),
    (179, 3, 1, 81000.00),
    (179, 8, 1, 10800.00),
    (180, 4, 1, 66000.00),
    (181, 3, 1, 101300.00),
    (181, 8, 1, 13500.00),
    (182, 4, 1, 66000.00),
    (183, 4, 1, 82500.00),
    (184, 2, 1, 41300.00),
    (184, 10, 1, 16500.00),
    (185, 4, 1, 126500.00),
    (185, 11, 1, 172500.00),
    (186, 5, 1, 67500.00),
    (187, 6, 1, 90000.00),
    (188, 2, 1, 41300.00),
    (188, 9, 1, 33800.00),
    (189, 6, 1, 90000.00),
    (190, 2, 1, 33000.00),
    (191, 2, 1, 33000.00),
    (191, 9, 1, 27000.00),
    (191, 8, 1, 10800.00),
    (192, 4, 1, 82500.00),
    (193, 2, 1, 41300.00),
    (194, 4, 1, 82500.00),
    (194, 8, 1, 13500.00),
    (195, 4, 1, 82500.00),
    (196, 2, 1, 41300.00);

INSERT INTO invoice_items (invoice_id, service_id, quantity, unit_price) VALUES
    (196, 10, 1, 16500.00),
    (197, 4, 1, 82500.00),
    (198, 2, 1, 41300.00),
    (198, 8, 1, 13500.00),
    (199, 2, 1, 41300.00),
    (200, 2, 1, 41300.00),
    (200, 8, 1, 13500.00);

-- ---------------------------------------------------------------------
-- Abonos (el paciente paga su copago; la aseguradora paga el resto por transferencia)
-- ---------------------------------------------------------------------
INSERT INTO payments (invoice_id, payment_method_id, amount, paid_at, reference) VALUES
    (1, 6, 3765.00, '2026-09-01 07:40:00', 'REF-0001-001'),
    (1, 4, 71535.00, '2026-09-14 15:00:00', 'REF-0001-002'),
    (2, 6, 102300.00, '2026-09-01 08:10:00', 'REF-0002-003'),
    (3, 3, 10470.00, '2026-09-01 08:30:00', 'REF-0003-004'),
    (4, 5, 3070.00, '2026-09-01 09:00:00', 'REF-0004-005'),
    (5, 1, 1535.00, '2026-09-02 08:30:00', NULL),
    (5, 4, 29165.00, '2026-09-28 15:00:00', 'REF-0005-007'),
    (6, 7, 5760.00, '2026-09-02 13:50:00', 'REF-0006-008'),
    (6, 4, 32640.00, '2026-09-15 15:00:00', 'REF-0006-009'),
    (7, 1, 14130.00, '2026-09-02 14:20:00', NULL),
    (7, 4, 80070.00, '2026-09-24 15:00:00', 'REF-0007-011'),
    (8, 7, 7650.00, '2026-09-02 14:30:00', 'REF-0008-012'),
    (8, 4, 43350.00, '2026-09-25 15:00:00', 'REF-0008-013'),
    (9, 5, 17265.00, '2026-09-02 16:00:00', 'REF-0009-014'),
    (9, 4, 97835.00, '2026-09-28 15:00:00', 'REF-0009-015'),
    (10, 2, 3070.00, '2026-09-03 07:50:00', 'REF-0010-016'),
    (10, 4, 58330.00, '2026-09-23 15:00:00', 'REF-0010-017'),
    (11, 7, 14130.00, '2026-09-03 08:20:00', 'REF-0011-018'),
    (12, 7, 3765.00, '2026-09-07 07:40:00', 'REF-0012-019'),
    (12, 4, 71535.00, '2026-10-04 15:00:00', 'REF-0012-020'),
    (13, 6, 1815.00, '2026-09-07 08:20:00', 'REF-0013-021'),
    (13, 4, 34485.00, '2026-09-23 15:00:00', 'REF-0013-022'),
    (14, 7, 3765.00, '2026-09-08 08:20:00', 'REF-0014-023'),
    (14, 4, 71535.00, '2026-10-03 15:00:00', 'REF-0014-024'),
    (15, 7, 21380.00, '2026-09-10 08:00:00', 'REF-0015-025'),
    (15, 4, 85520.00, '2026-10-05 15:00:00', 'REF-0015-026'),
    (16, 3, 1815.00, '2026-09-10 09:10:00', 'REF-0016-027'),
    (16, 4, 34485.00, '2026-09-25 15:00:00', 'REF-0016-028'),
    (17, 3, 11760.00, '2026-09-11 07:30:00', 'REF-0017-029'),
    (17, 4, 47040.00, '2026-09-23 15:00:00', 'REF-0017-030'),
    (18, 1, 11760.00, '2026-09-11 08:40:00', NULL),
    (18, 4, 47040.00, '2026-10-02 15:00:00', 'REF-0018-032'),
    (19, 6, 5760.00, '2026-09-14 08:50:00', 'REF-0019-033'),
    (19, 4, 32640.00, '2026-10-03 15:00:00', 'REF-0019-034'),
    (20, 2, 16020.00, '2026-09-14 13:40:00', 'REF-0020-035'),
    (20, 4, 90780.00, '2026-10-04 15:00:00', 'REF-0020-036'),
    (21, 5, 14130.00, '2026-09-14 14:10:00', 'REF-0021-037'),
    (21, 4, 80070.00, '2026-10-07 15:00:00', 'REF-0021-038'),
    (22, 1, 47060.00, '2026-09-16 08:30:00', NULL),
    (22, 4, 188240.00, '2026-10-05 15:00:00', 'REF-0022-040');

INSERT INTO payments (invoice_id, payment_method_id, amount, paid_at, reference) VALUES
    (23, 5, 7650.00, '2026-09-16 08:30:00', 'REF-0023-041'),
    (23, 4, 43350.00, '2026-10-04 15:00:00', 'REF-0023-042'),
    (24, 7, 13395.00, '2026-09-16 09:30:00', 'REF-0024-043'),
    (25, 7, 23520.00, '2026-09-17 13:50:00', 'REF-0025-044'),
    (25, 4, 94080.00, '2026-10-12 15:00:00', 'REF-0025-045'),
    (26, 2, 11505.00, '2026-09-17 14:20:00', 'REF-0026-046'),
    (26, 4, 65195.00, '2026-10-04 15:00:00', 'REF-0026-047'),
    (27, 1, 2035.00, '2026-09-21 14:10:00', NULL),
    (27, 4, 38665.00, '2026-10-04 15:00:00', 'REF-0027-049'),
    (28, 2, 8055.00, '2026-09-21 15:10:00', 'REF-0028-050'),
    (28, 4, 45645.00, '2026-10-12 15:00:00', 'REF-0028-051'),
    (29, 5, 27195.00, '2026-09-22 08:10:00', 'REF-0029-052'),
    (29, 4, 154105.00, '2026-10-05 15:00:00', 'REF-0029-053'),
    (30, 3, 6135.00, '2026-09-22 08:50:00', 'REF-0030-054'),
    (30, 4, 116565.00, '2026-10-07 15:00:00', 'REF-0030-055'),
    (31, 3, 11505.00, '2026-09-23 13:40:00', 'REF-0031-056'),
    (32, 6, 10470.00, '2026-09-23 14:20:00', 'REF-0032-057'),
    (32, 4, 59330.00, '2026-10-16 15:00:00', 'REF-0032-058'),
    (33, 5, 3070.00, '2026-09-23 14:20:00', 'REF-0033-059'),
    (33, 4, 58330.00, '2026-10-18 15:00:00', 'REF-0033-060'),
    (34, 5, 11505.00, '2026-09-23 14:50:00', 'REF-0034-061'),
    (34, 4, 65195.00, '2026-10-09 15:00:00', 'REF-0034-062'),
    (35, 2, 27195.00, '2026-09-24 08:10:00', 'REF-0035-063'),
    (35, 4, 154105.00, '2026-10-07 15:00:00', 'REF-0035-064'),
    (36, 6, 23025.00, '2026-09-24 08:30:00', 'REF-0036-065'),
    (36, 4, 130475.00, '2026-10-12 15:00:00', 'REF-0036-066'),
    (37, 2, 6135.00, '2026-09-24 08:20:00', 'REF-0037-067'),
    (38, 7, 23025.00, '2026-09-24 09:10:00', 'REF-0038-068'),
    (38, 4, 130475.00, '2026-10-11 15:00:00', 'REF-0038-069'),
    (39, 3, 5440.00, '2026-09-24 09:00:00', 'REF-0039-070'),
    (39, 4, 103360.00, '2026-10-08 15:00:00', 'REF-0039-071'),
    (40, 1, 7255.00, '2026-09-24 09:30:00', NULL),
    (40, 4, 137845.00, '2026-10-08 15:00:00', 'REF-0040-073'),
    (41, 6, 3765.00, '2026-09-24 09:30:00', 'REF-0041-074'),
    (41, 4, 71535.00, '2026-10-12 15:00:00', 'REF-0041-075'),
    (42, 1, 14130.00, '2026-09-24 13:40:00', NULL),
    (42, 4, 80070.00, '2026-10-08 15:00:00', 'REF-0042-077'),
    (43, 5, 11505.00, '2026-09-24 14:50:00', 'REF-0043-078'),
    (43, 4, 65195.00, '2026-10-15 15:00:00', 'REF-0043-079'),
    (44, 6, 1535.00, '2026-09-25 07:50:00', 'REF-0044-080');

INSERT INTO payments (invoice_id, payment_method_id, amount, paid_at, reference) VALUES
    (44, 4, 29165.00, '2026-10-22 15:00:00', 'REF-0044-081'),
    (45, 7, 14130.00, '2026-09-28 14:20:00', 'REF-0045-082'),
    (45, 4, 80070.00, '2026-10-21 15:00:00', 'REF-0045-083'),
    (46, 6, 6810.00, '2026-09-29 14:30:00', 'REF-0046-084'),
    (46, 4, 38590.00, '2026-10-19 15:00:00', 'REF-0046-085'),
    (47, 2, 2315.00, '2026-09-29 15:40:00', 'REF-0047-086'),
    (47, 4, 43985.00, '2026-10-17 15:00:00', 'REF-0047-087'),
    (48, 6, 14640.00, '2026-09-30 13:50:00', 'REF-0048-088'),
    (48, 4, 82960.00, '2026-10-24 15:00:00', 'REF-0048-089'),
    (49, 7, 3765.00, '2026-10-01 07:40:00', 'REF-0049-090'),
    (49, 4, 71535.00, '2026-10-29 15:00:00', 'REF-0049-091'),
    (50, 5, 7255.00, '2026-10-01 07:50:00', 'REF-0050-092'),
    (50, 4, 137845.00, '2026-10-16 15:00:00', 'REF-0050-093'),
    (51, 5, 11505.00, '2026-10-01 08:00:00', 'REF-0051-094'),
    (51, 4, 65195.00, '2026-10-22 15:00:00', 'REF-0051-095'),
    (52, 1, 41700.00, '2026-10-01 08:30:00', NULL),
    (52, 4, 166800.00, '2026-10-28 15:00:00', 'REF-0052-097'),
    (53, 2, 3070.00, '2026-10-02 14:10:00', 'REF-0053-098'),
    (53, 4, 58330.00, '2026-10-14 15:00:00', 'REF-0053-099'),
    (54, 5, 28880.00, '2026-10-02 15:00:00', 'REF-0054-100'),
    (55, 1, 3070.00, '2026-10-02 15:20:00', NULL),
    (56, 6, 11505.00, '2026-10-05 07:30:00', 'REF-0056-102'),
    (57, 6, 14130.00, '2026-10-05 08:00:00', 'REF-0057-103'),
    (57, 4, 80070.00, '2026-10-29 15:00:00', 'REF-0057-104'),
    (58, 3, 23025.00, '2026-10-05 08:50:00', 'REF-0058-105'),
    (58, 4, 130475.00, '2026-10-22 15:00:00', 'REF-0058-106'),
    (59, 7, 5440.00, '2026-10-06 07:30:00', 'REF-0059-107'),
    (59, 4, 103360.00, '2026-10-22 15:00:00', 'REF-0059-108'),
    (60, 7, 5440.00, '2026-10-06 07:50:00', 'REF-0060-109'),
    (61, 1, 12360.00, '2026-10-06 14:20:00', NULL),
    (61, 4, 70040.00, '2026-10-20 15:00:00', 'REF-0061-111'),
    (62, 3, 9420.00, '2026-10-07 07:40:00', 'REF-0062-112'),
    (62, 4, 53380.00, '2026-10-23 15:00:00', 'REF-0062-113'),
    (63, 2, 5760.00, '2026-10-07 09:00:00', 'REF-0063-114'),
    (64, 3, 5440.00, '2026-10-08 07:50:00', 'REF-0064-115'),
    (65, 2, 11505.00, '2026-10-08 08:30:00', 'REF-0065-116'),
    (65, 4, 65195.00, '2026-10-21 15:00:00', 'REF-0065-117'),
    (66, 7, 2790.00, '2026-10-08 14:40:00', 'REF-0066-118'),
    (66, 4, 53010.00, '2026-10-25 15:00:00', 'REF-0066-119'),
    (67, 1, 9420.00, '2026-10-09 08:00:00', NULL);

INSERT INTO payments (invoice_id, payment_method_id, amount, paid_at, reference) VALUES
    (67, 4, 53380.00, '2026-11-05 15:00:00', 'REF-0067-121'),
    (68, 5, 5760.00, '2026-10-12 07:30:00', 'REF-0068-122'),
    (68, 4, 32640.00, '2026-11-08 15:00:00', 'REF-0068-123'),
    (69, 6, 11505.00, '2026-10-13 14:00:00', 'REF-0069-124'),
    (69, 4, 65195.00, '2026-11-04 15:00:00', 'REF-0069-125'),
    (71, 2, 12555.00, '2026-10-13 14:50:00', 'REF-0071-126'),
    (71, 4, 71145.00, '2026-11-07 15:00:00', 'REF-0071-127'),
    (72, 2, 11505.00, '2026-10-13 15:30:00', 'REF-0072-128'),
    (72, 4, 65195.00, '2026-10-27 15:00:00', 'REF-0072-129'),
    (73, 6, 1535.00, '2026-10-14 07:30:00', 'REF-0073-130'),
    (73, 4, 29165.00, '2026-11-04 15:00:00', 'REF-0073-131'),
    (74, 1, 8055.00, '2026-10-14 08:10:00', NULL),
    (74, 4, 45645.00, '2026-10-29 15:00:00', 'REF-0074-133'),
    (75, 6, 11505.00, '2026-10-15 07:30:00', 'REF-0075-134'),
    (75, 4, 65195.00, '2026-11-11 15:00:00', 'REF-0075-135'),
    (76, 1, 14130.00, '2026-10-15 08:10:00', NULL),
    (76, 4, 80070.00, '2026-11-04 15:00:00', 'REF-0076-137'),
    (77, 5, 20340.00, '2026-10-15 13:40:00', 'REF-0077-138'),
    (77, 4, 81360.00, '2026-10-31 15:00:00', 'REF-0077-139'),
    (78, 3, 8700.00, '2026-10-15 14:30:00', 'REF-0078-140'),
    (78, 4, 49300.00, '2026-11-01 15:00:00', 'REF-0078-141'),
    (79, 2, 62800.00, '2026-10-16 08:00:00', 'REF-0079-142'),
    (79, 4, 62800.00, '2026-10-21 08:00:00', 'REF-0079-143'),
    (80, 3, 5760.00, '2026-10-16 13:50:00', 'REF-0080-144'),
    (80, 4, 32640.00, '2026-11-07 15:00:00', 'REF-0080-145'),
    (81, 1, 2790.00, '2026-10-19 14:20:00', NULL),
    (81, 4, 53010.00, '2026-11-03 15:00:00', 'REF-0081-147'),
    (82, 2, 3070.00, '2026-10-20 07:30:00', 'REF-0082-148'),
    (82, 4, 58330.00, '2026-11-06 15:00:00', 'REF-0082-149'),
    (83, 7, 2150.00, '2026-10-20 07:50:00', 'REF-0083-150'),
    (83, 4, 40850.00, '2026-11-09 15:00:00', 'REF-0083-151'),
    (84, 3, 47060.00, '2026-10-20 08:30:00', 'REF-0084-152'),
    (85, 7, 6810.00, '2026-10-20 08:20:00', 'REF-0085-153'),
    (87, 2, 20400.00, '2026-10-20 09:10:00', 'REF-0087-154'),
    (88, 7, 16460.00, '2026-10-20 13:30:00', 'REF-0088-155'),
    (90, 6, 5760.00, '2026-10-20 14:30:00', 'REF-0090-156'),
    (90, 4, 32640.00, '2026-11-15 15:00:00', 'REF-0090-157'),
    (91, 5, 3290.00, '2026-10-21 08:40:00', 'REF-0091-158'),
    (92, 5, 25600.00, '2026-10-21 09:20:00', 'REF-0092-159'),
    (92, 4, 25600.00, '2026-10-26 09:20:00', 'REF-0092-160');

INSERT INTO payments (invoice_id, payment_method_id, amount, paid_at, reference) VALUES
    (93, 1, 11760.00, '2026-10-21 09:40:00', NULL),
    (93, 4, 47040.00, '2026-11-16 15:00:00', 'REF-0093-162'),
    (94, 3, 20340.00, '2026-10-21 14:40:00', 'REF-0094-163'),
    (94, 4, 81360.00, '2026-11-04 15:00:00', 'REF-0094-164'),
    (95, 6, 2150.00, '2026-10-21 15:10:00', 'REF-0095-165'),
    (95, 4, 40850.00, '2026-11-02 15:00:00', 'REF-0095-166'),
    (96, 5, 10470.00, '2026-10-21 16:20:00', 'REF-0096-167'),
    (96, 4, 59330.00, '2026-11-09 15:00:00', 'REF-0096-168'),
    (97, 3, 1535.00, '2026-10-22 13:30:00', 'REF-0097-169'),
    (97, 4, 29165.00, '2026-11-03 15:00:00', 'REF-0097-170'),
    (98, 6, 5760.00, '2026-10-22 13:50:00', 'REF-0098-171'),
    (99, 2, 10470.00, '2026-10-22 14:20:00', 'REF-0099-172'),
    (99, 4, 59330.00, '2026-11-03 15:00:00', 'REF-0099-173'),
    (100, 1, 3765.00, '2026-10-23 08:00:00', NULL),
    (100, 4, 71535.00, '2026-11-04 15:00:00', 'REF-0100-175'),
    (101, 1, 5760.00, '2026-10-23 08:10:00', NULL),
    (101, 4, 32640.00, '2026-11-10 15:00:00', 'REF-0101-177'),
    (102, 7, 7650.00, '2026-10-23 08:40:00', 'REF-0102-178'),
    (102, 4, 43350.00, '2026-11-05 15:00:00', 'REF-0102-179'),
    (103, 5, 1815.00, '2026-10-23 09:50:00', 'REF-0103-180'),
    (103, 4, 34485.00, '2026-11-11 15:00:00', 'REF-0103-181'),
    (104, 1, 3070.00, '2026-10-23 14:30:00', NULL),
    (104, 4, 58330.00, '2026-11-07 15:00:00', 'REF-0104-183'),
    (105, 2, 11505.00, '2026-10-23 14:50:00', 'REF-0105-184'),
    (108, 1, 14130.00, '2026-10-27 08:00:00', NULL),
    (108, 4, 80070.00, '2026-11-17 15:00:00', 'REF-0108-186'),
    (109, 6, 1815.00, '2026-10-27 08:40:00', 'REF-0109-187'),
    (109, 4, 34485.00, '2026-11-18 15:00:00', 'REF-0109-188'),
    (110, 6, 20400.00, '2026-10-27 08:30:00', 'REF-0110-189'),
    (111, 3, 2790.00, '2026-10-27 14:40:00', 'REF-0111-190'),
    (111, 4, 53010.00, '2026-11-15 15:00:00', 'REF-0111-191'),
    (112, 6, 21380.00, '2026-10-27 15:10:00', 'REF-0112-192'),
    (112, 4, 85520.00, '2026-11-22 15:00:00', 'REF-0112-193'),
    (113, 2, 5760.00, '2026-10-27 15:30:00', 'REF-0113-194'),
    (113, 4, 32640.00, '2026-11-12 15:00:00', 'REF-0113-195'),
    (114, 6, 6810.00, '2026-10-28 14:40:00', 'REF-0114-196'),
    (114, 4, 38590.00, '2026-11-22 15:00:00', 'REF-0114-197'),
    (115, 5, 12360.00, '2026-10-28 15:10:00', 'REF-0115-198'),
    (115, 4, 70040.00, '2026-11-10 15:00:00', 'REF-0115-199'),
    (117, 5, 2150.00, '2026-10-29 16:00:00', 'REF-0117-200');

INSERT INTO payments (invoice_id, payment_method_id, amount, paid_at, reference) VALUES
    (118, 5, 5760.00, '2026-10-30 08:10:00', 'REF-0118-201'),
    (119, 3, 8055.00, '2026-10-30 08:50:00', 'REF-0119-202'),
    (120, 1, 11265.00, '2026-11-02 07:40:00', NULL),
    (120, 4, 63835.00, '2026-11-23 15:00:00', 'REF-0120-204'),
    (121, 7, 15195.00, '2026-11-02 08:00:00', 'REF-0121-205'),
    (121, 4, 86105.00, '2026-11-23 15:00:00', 'REF-0121-206'),
    (123, 1, 12640.00, '2026-11-02 08:10:00', NULL),
    (123, 4, 50560.00, '2026-11-25 15:00:00', 'REF-0123-208'),
    (125, 6, 29250.00, '2026-11-02 08:40:00', 'REF-0125-209'),
    (127, 2, 10125.00, '2026-11-02 08:40:00', 'REF-0127-210'),
    (127, 4, 57375.00, '2026-11-17 15:00:00', 'REF-0127-211'),
    (128, 7, 13500.00, '2026-11-02 10:00:00', 'REF-0128-212'),
    (128, 4, 76500.00, '2026-11-22 15:00:00', 'REF-0128-213'),
    (129, 2, 12375.00, '2026-11-02 13:30:00', 'REF-0129-214'),
    (129, 4, 70125.00, '2026-11-29 15:00:00', 'REF-0129-215'),
    (130, 5, 3300.00, '2026-11-02 14:10:00', 'REF-0130-216'),
    (131, 6, 12375.00, '2026-11-02 14:40:00', 'REF-0131-217'),
    (131, 4, 70125.00, '2026-11-18 15:00:00', 'REF-0131-218'),
    (132, 7, 6600.00, '2026-11-03 08:50:00', 'REF-0132-219'),
    (132, 4, 125400.00, '2026-11-15 15:00:00', 'REF-0132-220'),
    (133, 5, 6600.00, '2026-11-03 09:30:00', 'REF-0133-221'),
    (133, 4, 125400.00, '2026-11-24 15:00:00', 'REF-0133-222'),
    (134, 6, 6195.00, '2026-11-04 07:50:00', 'REF-0134-223'),
    (136, 5, 6195.00, '2026-11-04 14:10:00', 'REF-0136-224'),
    (136, 4, 35105.00, '2026-11-20 15:00:00', 'REF-0136-225'),
    (138, 5, 6195.00, '2026-11-04 15:00:00', 'REF-0138-226'),
    (139, 6, 12375.00, '2026-11-05 08:10:00', 'REF-0139-227'),
    (140, 2, 15750.00, '2026-11-05 08:30:00', 'REF-0140-228'),
    (140, 4, 89250.00, '2026-11-24 15:00:00', 'REF-0140-229'),
    (142, 1, 10695.00, '2026-11-06 14:00:00', NULL),
    (143, 1, 22000.00, '2026-11-06 14:20:00', NULL),
    (145, 2, 44840.00, '2026-11-09 08:10:00', 'REF-0145-232'),
    (146, 6, 6195.00, '2026-11-09 08:10:00', 'REF-0146-233'),
    (147, 3, 12640.00, '2026-11-09 08:10:00', 'REF-0147-234'),
    (147, 4, 50560.00, '2026-11-21 15:00:00', 'REF-0147-235'),
    (148, 6, 6600.00, '2026-11-09 08:40:00', 'REF-0148-236'),
    (148, 4, 125400.00, '2026-11-28 15:00:00', 'REF-0148-237'),
    (150, 6, 6195.00, '2026-11-09 09:10:00', 'REF-0150-238'),
    (152, 7, 4050.00, '2026-11-10 08:20:00', 'REF-0152-239'),
    (152, 4, 76950.00, '2026-11-29 15:00:00', 'REF-0152-240');

INSERT INTO payments (invoice_id, payment_method_id, amount, paid_at, reference) VALUES
    (153, 7, 2190.00, '2026-11-10 08:10:00', 'REF-0153-241'),
    (154, 6, 17700.00, '2026-11-10 08:40:00', 'REF-0154-242'),
    (157, 6, 12375.00, '2026-11-10 09:50:00', 'REF-0157-243'),
    (158, 6, 55000.00, '2026-11-11 08:30:00', 'REF-0158-244'),
    (159, 2, 12375.00, '2026-11-11 13:40:00', 'REF-0159-245'),
    (159, 4, 70125.00, '2026-11-24 15:00:00', 'REF-0159-246'),
    (160, 7, 6195.00, '2026-11-12 13:30:00', 'REF-0160-247'),
    (161, 6, 13500.00, '2026-11-13 07:50:00', 'REF-0161-248'),
    (161, 4, 76500.00, '2026-11-28 15:00:00', 'REF-0161-249'),
    (162, 3, 6195.00, '2026-11-13 07:50:00', 'REF-0162-250'),
    (164, 5, 2310.00, '2026-11-13 08:30:00', 'REF-0164-251'),
    (165, 5, 8220.00, '2026-11-13 09:00:00', 'REF-0165-252'),
    (165, 4, 46580.00, '2026-11-28 15:00:00', 'REF-0165-253'),
    (166, 6, 9570.00, '2026-11-13 09:20:00', 'REF-0166-254'),
    (167, 5, 6195.00, '2026-11-13 13:30:00', 'REF-0167-255'),
    (170, 5, 2310.00, '2026-11-16 07:50:00', 'REF-0170-256'),
    (171, 6, 22980.00, '2026-11-16 08:20:00', 'REF-0171-257'),
    (172, 3, 12375.00, '2026-11-16 13:30:00', 'REF-0172-258'),
    (173, 1, 15195.00, '2026-11-17 08:20:00', NULL),
    (175, 3, 12640.00, '2026-11-17 09:20:00', 'REF-0175-260'),
    (176, 7, 11265.00, '2026-11-18 08:40:00', 'REF-0176-261'),
    (177, 6, 17220.00, '2026-11-18 14:10:00', 'REF-0177-262'),
    (178, 1, 6195.00, '2026-11-19 08:30:00', NULL),
    (179, 6, 4590.00, '2026-11-20 14:20:00', 'REF-0179-264'),
    (180, 5, 3300.00, '2026-11-20 15:20:00', 'REF-0180-265'),
    (181, 1, 17220.00, '2026-11-23 14:40:00', NULL),
    (183, 3, 12375.00, '2026-11-24 08:10:00', 'REF-0183-267'),
    (185, 1, 59800.00, '2026-11-24 09:10:00', NULL),
    (186, 6, 10125.00, '2026-11-24 13:40:00', 'REF-0186-269'),
    (188, 5, 11265.00, '2026-11-24 14:40:00', 'REF-0188-270'),
    (189, 6, 13500.00, '2026-11-24 15:10:00', 'REF-0189-271'),
    (190, 2, 1650.00, '2026-11-24 15:00:00', 'REF-0190-272'),
    (191, 2, 3540.00, '2026-11-25 09:30:00', 'REF-0191-273'),
    (193, 6, 6195.00, '2026-11-25 13:30:00', 'REF-0193-274'),
    (195, 5, 12375.00, '2026-11-25 14:10:00', 'REF-0195-275'),
    (196, 6, 8670.00, '2026-11-25 14:10:00', 'REF-0196-276'),
    (197, 2, 12375.00, '2026-11-26 08:10:00', 'REF-0197-277'),
    (198, 1, 8220.00, '2026-11-26 14:40:00', NULL),
    (199, 7, 6195.00, '2026-11-27 07:50:00', 'REF-0199-279'),
    (200, 7, 8220.00, '2026-11-27 14:30:00', 'REF-0200-280');

-- ---------------------------------------------------------------------
-- Resumen de producción de septiembre y octubre (noviembre lo genera el evento E-5)
-- ---------------------------------------------------------------------
INSERT INTO monthly_production_summary (period_year, period_month, doctor_id, attendances_count, billed_amount, generated_at) VALUES
    (2026, 9, 1, 7, 817800.00, '2026-10-01 00:30:00'),
    (2026, 9, 2, 6, 684700.00, '2026-10-01 00:30:00'),
    (2026, 9, 3, 6, 348100.00, '2026-10-01 00:30:00'),
    (2026, 9, 4, 1, 69800.00, '2026-10-01 00:30:00'),
    (2026, 9, 5, 3, 99800.00, '2026-10-01 00:30:00'),
    (2026, 9, 6, 7, 580000.00, '2026-10-01 00:30:00'),
    (2026, 9, 7, 0, 0.00, '2026-10-01 00:30:00'),
    (2026, 9, 8, 7, 345300.00, '2026-10-01 00:30:00'),
    (2026, 9, 9, 5, 538400.00, '2026-10-01 00:30:00'),
    (2026, 9, 10, 2, 201000.00, '2026-10-01 00:30:00'),
    (2026, 9, 11, 3, 398900.00, '2026-10-01 00:30:00'),
    (2026, 9, 12, 1, 75300.00, '2026-10-01 00:30:00'),
    (2026, 10, 1, 3, 524800.00, '2026-11-01 00:30:00'),
    (2026, 10, 2, 2, 152000.00, '2026-11-01 00:30:00'),
    (2026, 10, 3, 3, 122800.00, '2026-11-01 00:30:00'),
    (2026, 10, 4, 7, 288800.00, '2026-11-01 00:30:00'),
    (2026, 10, 5, 16, 956200.00, '2026-11-01 00:30:00'),
    (2026, 10, 6, 3, 153400.00, '2026-11-01 00:30:00'),
    (2026, 10, 7, 3, 209300.00, '2026-11-01 00:30:00'),
    (2026, 10, 8, 13, 815800.00, '2026-11-01 00:30:00'),
    (2026, 10, 9, 11, 981500.00, '2026-11-01 00:30:00'),
    (2026, 10, 10, 5, 405300.00, '2026-11-01 00:30:00'),
    (2026, 10, 11, 5, 670900.00, '2026-11-01 00:30:00'),
    (2026, 10, 12, 0, 0.00, '2026-11-01 00:30:00');

-- =====================================================================
-- UPDATE (3), cada uno con su SELECT previo
-- =====================================================================

-- UPDATE 1 · El paciente #7 no tenía correo y lo registra en recepción.
SELECT id, first_name, last_name, email FROM patients WHERE id = 7;
UPDATE patients SET email = 'pedrojaimes68@gmail.com' WHERE id = 7;
SELECT id, first_name, last_name, email FROM patients WHERE id = 7;

-- UPDATE 2 · La paciente #2 cambia su teléfono principal.
-- Primero se quita el principal actual y luego se marca el nuevo; si se
-- hiciera al revés, UNIQUE(patient_id, main_flag) lo rechazaría (dos principales).
SELECT id, phone_number, is_main, main_flag FROM patient_phones WHERE patient_id = 2;
UPDATE patient_phones SET is_main = FALSE WHERE patient_id = 2 AND is_main = TRUE;
UPDATE patient_phones SET is_main = TRUE  WHERE id = 4;
SELECT id, phone_number, is_main, main_flag FROM patient_phones WHERE patient_id = 2;

-- UPDATE 3 · Se corrige el teléfono del primer contacto de emergencia.
SELECT id, full_name, phone_number FROM emergency_contacts WHERE id = 1;
UPDATE emergency_contacts SET phone_number = '3189990011' WHERE id = 1;
SELECT id, full_name, phone_number FROM emergency_contacts WHERE id = 1;

-- =====================================================================
-- DELETE (2), cada uno con su SELECT previo
-- =====================================================================

-- DELETE 1 · Contacto de emergencia registrado por error en el paciente #5.
SELECT id, patient_id, full_name FROM emergency_contacts WHERE full_name = 'Contacto duplicado por error';
DELETE FROM emergency_contacts WHERE full_name = 'Contacto duplicado por error';

-- DELETE 2 · Recordatorio duplicado de la cita 1 (fallido y nunca enviado).
SELECT id, appointment_id, channel, status FROM reminders WHERE id = 157;
DELETE FROM reminders WHERE id = 157;

-- =====================================================================
-- Errores provocados (deben fallar). Ejecutar el script con
-- SOURCE o con mysql --force para que continúe después de cada error.
-- =====================================================================

-- ⚠️ ESPERADO: ERROR 1062 (23000): Duplicate entry '1-91234567' for key 'patients.document_type_id'
-- Documento repetido dentro del mismo tipo (CC 91234567 ya es el paciente #1).
INSERT INTO patients (document_type_id, document_number, first_name, last_name, birth_date, sex, address, city_id, email, created_at)
VALUES (1, '91234567', 'Luis', 'Copia', '1980-01-01', 'MASCULINO', 'Calle 1', 1, NULL, '2026-11-30 10:00:00');

-- ⚠️ ESPERADO: ERROR 1452 (23000): Cannot add or update a child row: a foreign key constraint fails
-- Cita para un paciente que no existe (FK).
INSERT INTO appointments (patient_id, doctor_id, specialty_id, office_id, appointment_type_id, start_at, status, created_at, created_by)
VALUES (9999, 3, 1, 1, 2, '2026-12-02 07:00:00', 'PROGRAMADA', '2026-11-30 10:00:00', 'recepcion.cabecera');

-- ⚠️ ESPERADO: ERROR 3819 (HY000): Check constraint 'satisfaction_surveys_chk_1' is violated.
-- Calificación por fuera de 1 a 5 (CHECK).
INSERT INTO satisfaction_surveys (attendance_id, score, comment, answered_at)
VALUES (1, 6, 'Calificación imposible', '2026-11-30 10:00:00');

-- ⚠️ ESPERADO: ERROR 1265 (01000): Data truncated for column 'status' at row 1
-- Estado que no existe en el ENUM.
INSERT INTO appointments (patient_id, doctor_id, specialty_id, office_id, appointment_type_id, start_at, status, created_at, created_by)
VALUES (1, 3, 1, 1, 2, '2026-12-02 07:00:00', 'PERDIDA', '2026-11-30 10:00:00', 'recepcion.cabecera');

