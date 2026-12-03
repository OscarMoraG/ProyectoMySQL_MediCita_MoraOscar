-- =====================================================================
-- MediCita IPS · 04_funciones.sql
-- Fase 5.1: 5 funciones + pruebas
-- Autor: Oscar Mora
--
-- Características (ver README):
--   DETERMINISTIC     = con los mismos parámetros SIEMPRE da lo mismo.
--   NOT DETERMINISTIC = el resultado puede cambiar aunque los parámetros
--                       sean iguales (porque depende de datos de tablas).
--   NO SQL            = no lee ni escribe tablas.
--   READS SQL DATA    = lee tablas pero no las modifica.
-- =====================================================================

USE medicita_ips;

-- ---------------------------------------------------------------------
-- F-1 · fn_edad: edad en años cumplidos a una fecha de referencia.
-- DETERMINISTIC + NO SQL: solo hace cálculo con sus parámetros.
-- TIMESTAMPDIFF(YEAR…) cuenta años completos (si aún no cumple, no suma).
-- ---------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_edad;
DELIMITER $$
CREATE FUNCTION fn_edad(p_fecha_nacimiento DATE, p_fecha_ref DATE)
RETURNS INT
DETERMINISTIC
NO SQL
BEGIN
    IF p_fecha_nacimiento IS NULL OR p_fecha_ref IS NULL THEN
        RETURN NULL;
    END IF;
    IF p_fecha_ref < p_fecha_nacimiento THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La fecha de referencia es anterior a la fecha de nacimiento';
    END IF;
    RETURN TIMESTAMPDIFF(YEAR, p_fecha_nacimiento, p_fecha_ref);
END$$
DELIMITER ;

-- Pruebas F-1
SELECT fn_edad('1955-03-14', '2026-11-30') AS edad_71;           -- 71
SELECT fn_edad('1955-12-01', '2026-11-30') AS edad_70;           -- 70: aún no cumple
SELECT CONCAT(first_name, ' ', last_name) AS paciente,
       fn_edad(birth_date, '2026-11-30') AS edad_al_corte
FROM patients ORDER BY edad_al_corte DESC LIMIT 5;

-- ---------------------------------------------------------------------
-- F-2 · fn_imc: índice de masa corporal = peso / (talla en metros)^2.
-- DETERMINISTIC + NO SQL. Talla 0 o NULL → NULL (evita dividir por 0).
-- ---------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_imc;
DELIMITER $$
CREATE FUNCTION fn_imc(p_peso_kg DECIMAL(5,2), p_talla_cm DECIMAL(5,1))
RETURNS DECIMAL(5,2)
DETERMINISTIC
NO SQL
BEGIN
    DECLARE v_talla_m DECIMAL(6,3);
    IF p_talla_cm IS NULL OR p_talla_cm = 0 OR p_peso_kg IS NULL THEN
        RETURN NULL;
    END IF;
    SET v_talla_m = p_talla_cm / 100;
    RETURN ROUND(p_peso_kg / (v_talla_m * v_talla_m), 2);
END$$
DELIMITER ;

-- Pruebas F-2
SELECT fn_imc(70, 170)   AS imc_24_22;     -- 24.22
SELECT fn_imc(70, 0)     AS imc_null;      -- NULL
SELECT fn_imc(70, NULL)  AS imc_null_2;    -- NULL
SELECT vs.attendance_id, vs.weight_kg, vs.height_cm, fn_imc(vs.weight_kg, vs.height_cm) AS imc
FROM vital_signs vs ORDER BY imc DESC LIMIT 5;

-- ---------------------------------------------------------------------
-- F-3 · fn_tarifa_vigente: precio de un servicio para un plan en una fecha.
-- NOT DETERMINISTIC + READS SQL DATA: lee la tabla tariffs, y el mismo
-- (servicio, plan, fecha) puede dar otro precio si alguien cambia tarifas.
-- Si no hay tarifa (o hay dos vigencias que se cruzan) lanza error.
-- ---------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_tarifa_vigente;
DELIMITER $$
CREATE FUNCTION fn_tarifa_vigente(p_servicio BIGINT, p_plan BIGINT, p_fecha DATE)
RETURNS DECIMAL(12,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_precio    DECIMAL(12,2);
    DECLARE v_cantidad  INT;
    DECLARE v_mensaje   VARCHAR(255);

    SELECT COUNT(*), MAX(price)
      INTO v_cantidad, v_precio
    FROM tariffs
    WHERE service_id = p_servicio
      AND plan_id    = p_plan
      AND p_fecha BETWEEN valid_from AND valid_to;

    IF v_cantidad = 0 THEN
        SET v_mensaje = CONCAT('No hay tarifa vigente para el servicio ', p_servicio,
                               ' y el plan ', p_plan, ' en la fecha ', p_fecha);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
    END IF;
    IF v_cantidad > 1 THEN
        SET v_mensaje = CONCAT('Hay vigencias cruzadas para el servicio ', p_servicio,
                               ' y el plan ', p_plan, ' en la fecha ', p_fecha);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
    END IF;
    RETURN v_precio;
END$$
DELIMITER ;

-- Pruebas F-3: la misma consulta de medicina general (servicio 1) para
-- PARTICULAR (plan 4) cambia de precio según la fecha de la atención.
SELECT fn_tarifa_vigente(1, 4, '2026-10-15') AS tarifa_antigua;   -- 60500.00
SELECT fn_tarifa_vigente(1, 4, '2026-11-15') AS tarifa_actual;    -- 65000.00
SELECT fn_tarifa_vigente(1, 2, '2026-11-15') AS tarifa_subsidiado; -- 39000.00

-- ---------------------------------------------------------------------
-- F-4 · fn_saldo_factura: total − suma de abonos. Anulada → 0.
-- NOT DETERMINISTIC + READS SQL DATA: el saldo cambia con cada abono.
-- ---------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_saldo_factura;
DELIMITER $$
CREATE FUNCTION fn_saldo_factura(p_factura BIGINT)
RETURNS DECIMAL(12,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total   DECIMAL(12,2);
    DECLARE v_estado  VARCHAR(10);
    DECLARE v_abonado DECIMAL(12,2);

    SELECT total_amount, status INTO v_total, v_estado
    FROM invoices WHERE id = p_factura;

    IF v_total IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La factura no existe';
    END IF;
    IF v_estado = 'ANULADA' THEN
        RETURN 0;
    END IF;

    SELECT COALESCE(SUM(amount), 0) INTO v_abonado
    FROM payments WHERE invoice_id = p_factura;

    RETURN v_total - v_abonado;
END$$
DELIMITER ;

-- Pruebas F-4
SELECT id, invoice_number, status, total_amount, fn_saldo_factura(id) AS saldo
FROM invoices WHERE id IN (1, 3, 70);    -- PAGADA → 0, PARCIAL → saldo, ANULADA → 0

-- ---------------------------------------------------------------------
-- F-5 · fn_medico_disponible: 1 si el médico puede atender en el
-- intervalo [p_inicio, p_inicio + p_duracion_min) y 0 si no.
-- Revisa, en este orden: médico activo, que el intervalo quepa completo
-- en una franja de su horario de ese día, que no tenga novedad ese día y
-- que no se cruce con otra cita suya que no esté CANCELADA.
-- NOT DETERMINISTIC + READS SQL DATA.
--
-- Dos intervalos [a1, b1) y [a2, b2) se cruzan si  a1 < b2  y  a2 < b1.
-- ---------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_medico_disponible;
DELIMITER $$
CREATE FUNCTION fn_medico_disponible(p_medico BIGINT, p_inicio DATETIME, p_duracion_min INT)
RETURNS TINYINT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_fin DATETIME;
    SET v_fin = p_inicio + INTERVAL p_duracion_min MINUTE;

    -- 0. el intervalo debe terminar el mismo día
    IF DATE(v_fin) <> DATE(p_inicio) THEN
        RETURN 0;
    END IF;

    -- 1. médico activo
    IF NOT EXISTS (SELECT 1 FROM doctors WHERE id = p_medico AND is_active = TRUE) THEN
        RETURN 0;
    END IF;

    -- 2. dentro de su horario (WEEKDAY: 0 = lunes, por eso + 1)
    IF NOT EXISTS (SELECT 1
                   FROM doctor_schedules
                   WHERE doctor_id   = p_medico
                     AND day_of_week = WEEKDAY(p_inicio) + 1
                     AND start_time <= TIME(p_inicio)
                     AND end_time   >= TIME(v_fin)) THEN
        RETURN 0;
    END IF;

    -- 3. sin novedad ese día
    IF EXISTS (SELECT 1
               FROM doctor_absences
               WHERE doctor_id = p_medico
                 AND DATE(p_inicio) BETWEEN start_date AND end_date) THEN
        RETURN 0;
    END IF;

    -- 4. sin cruce con otra cita del médico que no esté cancelada
    IF EXISTS (SELECT 1
               FROM appointments a
               JOIN appointment_types t ON t.id = a.appointment_type_id
               WHERE a.doctor_id = p_medico
                 AND a.status <> 'CANCELADA'
                 AND a.start_at < v_fin
                 AND p_inicio   < a.start_at + INTERVAL t.duration_min MINUTE) THEN
        RETURN 0;
    END IF;

    RETURN 1;
END$$
DELIMITER ;

-- Pruebas F-5 (Rincón = médico 3, atiende lunes a viernes 07:00–12:00)
SELECT fn_medico_disponible(3, '2026-12-03 09:00:00', 30) AS disponible_1;     -- 1: libre
SELECT fn_medico_disponible(3, '2026-12-01 07:10:00', 20) AS cruce_0;          -- 0: cruza con la cita 257 (07:00–07:30)
SELECT fn_medico_disponible(3, '2026-12-03 11:50:00', 30) AS fuera_horario_0;  -- 0: termina 12:20
SELECT fn_medico_disponible(3, '2026-12-05 08:00:00', 20) AS sabado_0;         -- 0: no atiende sábados
SELECT fn_medico_disponible(8, '2026-12-02 14:00:00', 20) AS vacaciones_0;     -- 0: Gómez está de vacaciones
SELECT fn_medico_disponible(12, '2026-12-07 08:00:00', 20) AS inactivo_0;      -- 0: Serrano está inactiva

-- =====================================================================
-- PRUEBAS QUE DEBEN FALLAR
-- Van todas al final para que Workbench cree primero todos los objetos.
-- Workbench se detiene en el primer error: ejecuta cada una con el
-- cursor encima y Cmd + Enter, o activa "continue on SQL script error".
-- El error que aparece ES el resultado correcto de la prueba.
-- =====================================================================

-- ⚠️ ESPERADO: ERROR 1644 (45000): La fecha de referencia es anterior a la fecha de nacimiento
SELECT fn_edad('2026-11-30', '2000-01-01');

-- ⚠️ ESPERADO: ERROR 1644 (45000): No hay tarifa vigente para el servicio 1 y el plan 4 en la fecha 2027-02-01
SELECT fn_tarifa_vigente(1, 4, '2027-02-01');

-- ⚠️ ESPERADO: ERROR 1644 (45000): La factura no existe
SELECT fn_saldo_factura(99999);
