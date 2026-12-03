-- =====================================================================
-- MediCita IPS · 03_dql.sql
-- Fase 4: 30 consultas
-- Autor: Oscar Mora
--
-- Fecha de corte del proyecto: 2026-11-30. "Hasta el corte" incluye todo
-- el día 30, por eso se compara con  < '2026-12-01'.
-- Montos con 2 decimales (DECIMAL(12,2) o ROUND(…, 2)).
-- =====================================================================

USE medicita_ips;

-- =====================================================================
-- UNA TABLA (1–8)
-- =====================================================================

-- Q1 · Negocio: pacientes nacidos antes de 1960, del mayor al menor.
--      Técnica: WHERE con fecha + CONCAT + ORDER BY ascendente
--      (fecha más antigua = persona mayor).
SELECT document_number                    AS documento,
       CONCAT(first_name, ' ', last_name) AS nombre_completo,
       birth_date                         AS fecha_nacimiento
FROM patients
WHERE birth_date < '1960-01-01'
ORDER BY birth_date ASC;

-- Q2 · Negocio: médicos activos con registro médico y correo, por apellido.
--      Técnica: filtro por booleano + ORDER BY.
SELECT last_name, first_name, medical_license, email
FROM doctors
WHERE is_active = TRUE
ORDER BY last_name, first_name;

-- Q3 · Negocio: citas que empiezan entre el 1 y el 7 de diciembre (todo el 7).
--      Técnica: rango semiabierto [01-dic, 08-dic) para no perder las
--      citas del 7 después de las 00:00 (BETWEEN '…-07' las perdería).
SELECT id, patient_id, doctor_id, office_id, start_at, status
FROM appointments
WHERE start_at >= '2026-12-01'
  AND start_at <  '2026-12-08'
ORDER BY start_at;

-- Q4 · Negocio: exámenes medidos en mg/dL con su rango de referencia.
--      Técnica: igualdad sobre texto.
SELECT code, name, unit, ref_min, ref_max
FROM lab_tests
WHERE unit = 'mg/dL'
ORDER BY name;

-- Q5 · Negocio: cuántas citas hay en cada estado.
--      Técnica: GROUP BY + COUNT + ORDER BY del conteo.
SELECT status, COUNT(*) AS total_citas
FROM appointments
GROUP BY status
ORDER BY total_citas DESC;

-- Q6 · Negocio: facturas de noviembre con total mayor a 150.000.
--      Técnica: rango de fechas + comparación numérica.
SELECT invoice_number, issued_at, total_amount, status
FROM invoices
WHERE issued_at >= '2026-11-01'
  AND issued_at <  '2026-12-01'
  AND total_amount > 150000
ORDER BY total_amount DESC;

-- Q7 · Negocio: pacientes sin correo registrado.
--      Técnica: IS NULL (un "= NULL" nunca es verdadero).
SELECT id, document_number, first_name, last_name
FROM patients
WHERE email IS NULL
ORDER BY last_name;

-- Q8 · Negocio: los 5 servicios con la tarifa PARTICULAR más alta vigente al corte.
--      Técnica: vigencia con BETWEEN sobre fechas + ORDER BY + LIMIT.
--      plan_id = 4 es PARTICULAR (consulta de una sola tabla).
SELECT service_id, price, valid_from, valid_to
FROM tariffs
WHERE plan_id = 4
  AND '2026-11-30' BETWEEN valid_from AND valid_to
ORDER BY price DESC
LIMIT 5;

-- =====================================================================
-- JOINs (9–15)
-- =====================================================================

-- Q9 · Negocio: agenda del martes 1 de diciembre.
--      Técnica: INNER JOIN de cita con paciente, médico, especialidad,
--      consultorio y sede (la sede sale del consultorio).
SELECT TIME(a.start_at)                       AS hora,
       CONCAT(p.first_name, ' ', p.last_name) AS paciente,
       CONCAT(d.first_name, ' ', d.last_name) AS medico,
       sp.name                                AS especialidad,
       o.code                                 AS consultorio,
       s.name                                 AS sede
FROM appointments a
JOIN patients    p  ON p.id  = a.patient_id
JOIN doctors     d  ON d.id  = a.doctor_id
JOIN specialties sp ON sp.id = a.specialty_id
JOIN offices     o  ON o.id  = a.office_id
JOIN sites       s  ON s.id  = o.site_id
WHERE a.start_at >= '2026-12-01' AND a.start_at < '2026-12-02'
ORDER BY a.start_at;

-- Q10 · Negocio: afiliación vigente de cada paciente al corte.
--       Técnica: JOIN + condición de vigencia por fechas (fin NULL = abierta).
SELECT CONCAT(p.first_name, ' ', p.last_name) AS paciente,
       i.name   AS aseguradora,
       pl.name  AS plan,
       af.start_date, af.end_date
FROM affiliations af
JOIN patients p  ON p.id  = af.patient_id
JOIN insurers i  ON i.id  = af.insurer_id
JOIN plans    pl ON pl.id = af.plan_id
WHERE af.start_date <= '2026-11-30'
  AND (af.end_date IS NULL OR af.end_date >= '2026-11-30')
ORDER BY p.last_name;

-- Q11 · Negocio: cada médico con sus especialidades y sus sedes.
--       Técnica: dos JOIN independientes contra el médico. Así se
--       "reconstruye" la combinación que la 4FN separó en dos tablas.
SELECT CONCAT(d.first_name, ' ', d.last_name) AS medico,
       sp.name AS especialidad,
       s.name  AS sede
FROM doctors d
JOIN doctor_specialties ds ON ds.doctor_id = d.id
JOIN specialties        sp ON sp.id = ds.specialty_id
JOIN doctor_sites       dsi ON dsi.doctor_id = d.id
JOIN sites              s  ON s.id = dsi.site_id
ORDER BY d.last_name, sp.name, s.name;

-- Q12 · Negocio: diagnósticos principales de las atenciones de noviembre.
--       Técnica: JOIN atención → cita → paciente/médico y atención → diagnóstico.
SELECT DATE(t.attended_at)                    AS fecha,
       CONCAT(p.first_name, ' ', p.last_name) AS paciente,
       CONCAT(d.first_name, ' ', d.last_name) AS medico,
       dx.code AS cie10, dx.name AS diagnostico
FROM attendances t
JOIN appointments a          ON a.id = t.appointment_id
JOIN patients p              ON p.id = a.patient_id
JOIN doctors d               ON d.id = a.doctor_id
JOIN attendance_diagnoses ad ON ad.attendance_id = t.id AND ad.is_main = TRUE
JOIN diagnoses dx            ON dx.id = ad.diagnosis_id
WHERE t.attended_at >= '2026-11-01' AND t.attended_at < '2026-12-01'
ORDER BY t.attended_at;

-- Q13 · Negocio: fórmulas emitidas con su detalle.
--       Técnica: cadena de JOIN fórmula → renglón → medicamento → principio activo.
SELECT DATE(rx.issued_at)                     AS fecha,
       CONCAT(p.first_name, ' ', p.last_name) AS paciente,
       CONCAT(d.first_name, ' ', d.last_name) AS medico,
       m.commercial_name AS medicamento,
       ai.name           AS principio_activo,
       ri.dose, ri.frequency, ri.duration_days AS dias
FROM prescriptions rx
JOIN prescription_items ri ON ri.prescription_id = rx.id
JOIN medications m         ON m.id = ri.medication_id
JOIN active_ingredients ai ON ai.id = m.active_ingredient_id
JOIN attendances t         ON t.id = rx.attendance_id
JOIN appointments a        ON a.id = t.appointment_id
JOIN patients p            ON p.id = a.patient_id
JOIN doctors d             ON d.id = a.doctor_id
ORDER BY rx.issued_at, m.commercial_name;

-- Q14 · Negocio: resultados de laboratorio fuera del rango de referencia.
--       Técnica: JOIN + NOT BETWEEN contra el rango del examen.
SELECT CONCAT(p.first_name, ' ', p.last_name) AS paciente,
       lt.name AS examen, r.result_value AS valor, lt.unit AS unidad,
       lt.ref_min AS minimo, lt.ref_max AS maximo
FROM lab_results r
JOIN lab_order_items li ON li.id = r.lab_order_item_id
JOIN lab_tests lt       ON lt.id = li.lab_test_id
JOIN lab_orders lo      ON lo.id = li.lab_order_id
JOIN attendances t      ON t.id = lo.attendance_id
JOIN appointments a     ON a.id = t.appointment_id
JOIN patients p         ON p.id = a.patient_id
WHERE r.result_value NOT BETWEEN lt.ref_min AND lt.ref_max
ORDER BY paciente, examen;

-- Q15 · Negocio: citas canceladas con motivo, quién y cuándo (según historial).
--       Técnica: JOIN con el historial filtrando el cambio a CANCELADA.
SELECT a.id AS cita, a.start_at AS fecha_cita,
       cr.name AS motivo,
       h.changed_by AS cancelada_por,
       h.changed_at AS cancelada_el
FROM appointments a
JOIN cancellation_reasons cr        ON cr.id = a.cancellation_reason_id
JOIN appointment_status_history h   ON h.appointment_id = a.id AND h.new_status = 'CANCELADA'
WHERE a.status = 'CANCELADA'
ORDER BY h.changed_at;

-- =====================================================================
-- AGREGACIÓN Y LEFT JOIN (16–20)
-- =====================================================================

-- Q16 · Negocio: atenciones por especialidad y mes, solo con 3 o más.
--       Técnica: GROUP BY de dos columnas + HAVING (filtra grupos, no filas).
SELECT sp.name AS especialidad,
       DATE_FORMAT(t.attended_at, '%Y-%m') AS mes,
       COUNT(*) AS atenciones
FROM attendances t
JOIN appointments a ON a.id = t.appointment_id
JOIN specialties sp ON sp.id = a.specialty_id
GROUP BY sp.name, DATE_FORMAT(t.attended_at, '%Y-%m')
HAVING COUNT(*) >= 3
ORDER BY mes, atenciones DESC;

-- Q17 · Negocio: médicos activos sin ninguna cita en diciembre de 2026.
--       Técnica: anti-join con LEFT JOIN. El filtro de diciembre va en el
--       ON; si fuera en el WHERE, el LEFT JOIN se volvería INNER JOIN.
SELECT d.id, CONCAT(d.first_name, ' ', d.last_name) AS medico
FROM doctors d
LEFT JOIN appointments a
       ON a.doctor_id = d.id
      AND a.start_at >= '2026-12-01' AND a.start_at < '2027-01-01'
WHERE d.is_active = TRUE
  AND a.id IS NULL;

-- Q18 · Negocio: % de inasistencia por sede (NO_ASISTIO / todas las citas
--       que empezaron antes del corte, incluidas las canceladas).
--       Técnica: SUM de una condición (vale 1 o 0) / COUNT(*).
SELECT s.name AS sede,
       SUM(a.status = 'NO_ASISTIO') AS inasistencias,
       COUNT(*)                     AS citas,
       ROUND(100 * SUM(a.status = 'NO_ASISTIO') / COUNT(*), 2) AS porcentaje_inasistencia
FROM appointments a
JOIN offices o ON o.id = a.office_id
JOIN sites s   ON s.id = o.site_id
WHERE a.start_at < '2026-12-01'
GROUP BY s.name
ORDER BY porcentaje_inasistencia DESC;

-- Q19 · Negocio: por aseguradora, total facturado (sin anuladas), abonado y saldo.
--       Técnica: LEFT JOIN + pre-agregar los abonos por factura en una
--       tabla derivada. Si se uniera payments directo, una factura con 2
--       abonos aparecería 2 veces y su total se sumaría doble.
SELECT i.name AS aseguradora,
       ROUND(COALESCE(SUM(f.total_amount), 0), 2)                        AS total_facturado,
       ROUND(COALESCE(SUM(pg.abonado), 0), 2)                            AS total_abonado,
       ROUND(COALESCE(SUM(f.total_amount), 0) - COALESCE(SUM(pg.abonado), 0), 2) AS saldo
FROM insurers i
LEFT JOIN invoices f
       ON f.insurer_id = i.id AND f.status <> 'ANULADA'
LEFT JOIN (SELECT invoice_id, SUM(amount) AS abonado
           FROM payments
           GROUP BY invoice_id) pg
       ON pg.invoice_id = f.id
GROUP BY i.id, i.name
ORDER BY total_facturado DESC;

-- Q20 · Negocio: satisfacción promedio por médico (solo con 2+ encuestas).
--       Técnica: AVG + COUNT + HAVING.
SELECT CONCAT(d.first_name, ' ', d.last_name) AS medico,
       ROUND(AVG(sv.score), 2) AS promedio,
       COUNT(*)                AS encuestas
FROM satisfaction_surveys sv
JOIN attendances t  ON t.id = sv.attendance_id
JOIN appointments a ON a.id = t.appointment_id
JOIN doctors d      ON d.id = a.doctor_id
GROUP BY d.id, medico
HAVING COUNT(*) >= 2
ORDER BY promedio DESC, encuestas DESC;

-- =====================================================================
-- SUBCONSULTAS (21–30)
-- =====================================================================

-- Q21 · Negocio: pacientes con más citas que el promedio por paciente.
--       Técnica: subconsulta escalar en el HAVING. El promedio es
--       total de citas / total de pacientes (incluye a quien no tiene citas).
SELECT p.id, CONCAT(p.first_name, ' ', p.last_name) AS paciente,
       COUNT(*) AS citas
FROM patients p
JOIN appointments a ON a.patient_id = p.id
GROUP BY p.id, paciente
HAVING COUNT(*) > (SELECT COUNT(*) / (SELECT COUNT(*) FROM patients) FROM appointments)
ORDER BY citas DESC;

-- Q22 · Negocio: médicos que han atendido al paciente con más atenciones
--       (si hay empate, todos los empatados).
--       Técnica: subconsultas anidadas: el máximo de un conteo y luego
--       los pacientes que lo alcanzan (IN, no "=", por los empates).
SELECT DISTINCT CONCAT(d.first_name, ' ', d.last_name) AS medico
FROM attendances t
JOIN appointments a ON a.id = t.appointment_id
JOIN doctors d      ON d.id = a.doctor_id
WHERE a.patient_id IN (
        SELECT a2.patient_id
        FROM attendances t2
        JOIN appointments a2 ON a2.id = t2.appointment_id
        GROUP BY a2.patient_id
        HAVING COUNT(*) = (SELECT MAX(c)
                           FROM (SELECT COUNT(*) AS c
                                 FROM attendances t3
                                 JOIN appointments a3 ON a3.id = t3.appointment_id
                                 GROUP BY a3.patient_id) AS conteos))
ORDER BY medico;

-- Q23 · Negocio: consultorios que nunca han tenido una cita.
--       Técnica: NOT EXISTS (subconsulta correlacionada).
SELECT s.name AS sede, o.code AS consultorio
FROM offices o
JOIN sites s ON s.id = o.site_id
WHERE NOT EXISTS (SELECT 1 FROM appointments a WHERE a.office_id = o.id);

-- Q24 · Negocio: pacientes con alergias que sí tienen fórmulas (para revisar).
--       Técnica: dos EXISTS correlacionados.
SELECT p.id, CONCAT(p.first_name, ' ', p.last_name) AS paciente
FROM patients p
WHERE EXISTS (SELECT 1 FROM patient_allergies pa WHERE pa.patient_id = p.id)
  AND EXISTS (SELECT 1
              FROM prescriptions rx
              JOIN attendances t  ON t.id = rx.attendance_id
              JOIN appointments a ON a.id = t.appointment_id
              WHERE a.patient_id = p.id)
ORDER BY p.id;

-- Q25 · Negocio: por especialidad, el médico con más atenciones (empates incluidos).
--       Técnica: tabla derivada con el conteo y subconsulta correlacionada
--       que busca el máximo de la misma especialidad.
SELECT x.especialidad, x.medico, x.atenciones
FROM (SELECT sp.id AS sp_id, sp.name AS especialidad,
             CONCAT(d.first_name, ' ', d.last_name) AS medico,
             COUNT(*) AS atenciones
      FROM attendances t
      JOIN appointments a ON a.id = t.appointment_id
      JOIN specialties sp ON sp.id = a.specialty_id
      JOIN doctors d      ON d.id = a.doctor_id
      GROUP BY sp.id, sp.name, d.id, medico) AS x
WHERE x.atenciones = (SELECT MAX(y.c)
                      FROM (SELECT a2.specialty_id, a2.doctor_id, COUNT(*) AS c
                            FROM attendances t2
                            JOIN appointments a2 ON a2.id = t2.appointment_id
                            GROUP BY a2.specialty_id, a2.doctor_id) AS y
                      WHERE y.specialty_id = x.sp_id)
ORDER BY x.especialidad, x.medico;

-- Q26 · Negocio: facturas con total mayor al promedio de su misma aseguradora.
--       Técnica: subconsulta correlacionada. <=> (igualdad segura con NULL)
--       agrupa también a los particulares (insurer_id NULL) entre sí.
SELECT f.invoice_number, COALESCE(i.name, 'PARTICULAR') AS aseguradora, f.total_amount
FROM invoices f
LEFT JOIN insurers i ON i.id = f.insurer_id
WHERE f.status <> 'ANULADA'
  AND f.total_amount > (SELECT AVG(f2.total_amount)
                        FROM invoices f2
                        WHERE f2.insurer_id <=> f.insurer_id
                          AND f2.status <> 'ANULADA')
ORDER BY aseguradora, f.total_amount DESC;

-- Q27 · Negocio: producción por sede en noviembre y % sobre el total de la IPS.
--       Técnica: subconsulta en el FROM (tabla derivada) + subconsulta escalar.
SELECT x.sede,
       x.total_facturado,
       ROUND(100 * x.total_facturado / (SELECT SUM(total_amount)
                                        FROM invoices
                                        WHERE status <> 'ANULADA'
                                          AND issued_at >= '2026-11-01'
                                          AND issued_at <  '2026-12-01'), 2) AS participacion_pct
FROM (SELECT s.name AS sede, SUM(f.total_amount) AS total_facturado
      FROM invoices f
      JOIN attendances t  ON t.id = f.attendance_id
      JOIN appointments a ON a.id = t.appointment_id
      JOIN offices o      ON o.id = a.office_id
      JOIN sites s        ON s.id = o.site_id
      WHERE f.status <> 'ANULADA'
        AND f.issued_at >= '2026-11-01' AND f.issued_at < '2026-12-01'
      GROUP BY s.name) AS x
ORDER BY x.total_facturado DESC;

-- Q28 · Negocio: última cita de cada paciente hasta el corte y días transcurridos.
--       Técnica: subconsulta correlacionada con MAX por paciente.
SELECT CONCAT(p.first_name, ' ', p.last_name) AS paciente,
       a.start_at AS ultima_cita, a.status,
       DATEDIFF('2026-11-30', DATE(a.start_at)) AS dias_hasta_corte
FROM appointments a
JOIN patients p ON p.id = a.patient_id
WHERE a.start_at = (SELECT MAX(a2.start_at)
                    FROM appointments a2
                    WHERE a2.patient_id = a.patient_id
                      AND a2.start_at < '2026-12-01')
ORDER BY dias_hasta_corte DESC;

-- Q29 · Negocio: hipertensos (I10) cuya ÚLTIMA presión sistólica es 140 o más.
--       Técnica: IN para los hipertensos + subconsulta correlacionada que
--       trae la sistólica de la toma más reciente (ORDER BY … LIMIT 1),
--       envueltas en una tabla derivada para poder filtrar por ese valor.
SELECT x.id, x.paciente, x.ultima_sistolica
FROM (SELECT p.id, CONCAT(p.first_name, ' ', p.last_name) AS paciente,
             (SELECT vs.systolic_bp
              FROM vital_signs vs
              JOIN attendances t  ON t.id = vs.attendance_id
              JOIN appointments a ON a.id = t.appointment_id
              WHERE a.patient_id = p.id
              ORDER BY vs.measured_at DESC
              LIMIT 1) AS ultima_sistolica
      FROM patients p
      WHERE p.id IN (SELECT a.patient_id
                     FROM attendance_diagnoses ad
                     JOIN diagnoses dx   ON dx.id = ad.diagnosis_id
                     JOIN attendances t  ON t.id = ad.attendance_id
                     JOIN appointments a ON a.id = t.appointment_id
                     WHERE dx.code = 'I10')) AS x
WHERE x.ultima_sistolica >= 140
ORDER BY x.ultima_sistolica DESC;

-- Q30 · Negocio: los 3 diagnósticos más frecuentes de cada sede, con posición.
--       Empate: primero el código CIE-10 menor.
--       Técnica: CTE + función de ventana ROW_NUMBER() particionada por sede.
--       Se usa ROW_NUMBER (no RANK) porque el desempate por código ya
--       deja un orden único y se necesitan exactamente 3 por sede.
WITH conteo AS (
    SELECT s.name AS sede, dx.code, dx.name AS diagnostico, COUNT(*) AS veces
    FROM attendance_diagnoses ad
    JOIN diagnoses dx   ON dx.id = ad.diagnosis_id
    JOIN attendances t  ON t.id = ad.attendance_id
    JOIN appointments a ON a.id = t.appointment_id
    JOIN offices o      ON o.id = a.office_id
    JOIN sites s        ON s.id = o.site_id
    GROUP BY s.name, dx.code, dx.name
),
ranking AS (
    SELECT conteo.*,
           ROW_NUMBER() OVER (PARTITION BY sede ORDER BY veces DESC, code ASC) AS posicion
    FROM conteo
)
SELECT sede, posicion, code AS cie10, diagnostico, veces
FROM ranking
WHERE posicion <= 3
ORDER BY sede, posicion;
