# MediCita IPS · Base de datos del nuevo sistema

Proyecto MySQL de CampusLands · Oscar Mora

## 1. Descripción del proyecto

MediCita IPS tiene cuatro sedes en el área metropolitana de Bucaramanga (Cabecera, Cañaveral, Girón Centro y Piedecuesta). Hoy agenda en un Excel por sede, los médicos escriben las atenciones en Word y facturación cruza todo a mano. En octubre eso produjo tres problemas: dos pacientes citados a la misma hora con el mismo médico, un medicamento formulado a una paciente alérgica y una cartera con una aseguradora que no cuadró por más de 3 millones.

Esta base de datos (`medicita_ips`, MySQL 8) resuelve los tres desde el diseño:

| Problema de octubre | Cómo lo evita la base de datos |
|---|---|
| Dos pacientes a la misma hora con el mismo médico | `fn_medico_disponible` + `sp_agendar_cita` revisan horario, novedades, cruces del médico y del consultorio. Recepción solo puede agendar con el procedimiento. |
| Medicamento al que la paciente es alérgica | Las alergias se guardan por **principio activo** y el trigger `trg_prescription_items_before_insert` rechaza cualquier marca que lo contenga. |
| Cartera que no cuadra | Precio y copago **copiados** en la factura, abonos con `CHECK > 0`, estados calculados por trigger y evento (nadie los cambia a mano) y facturas que nunca se borran. |

El modelo tiene **43 tablas** en 9 bloques: ubicación, médicos, pacientes, aseguramiento, agenda, atención clínica, fórmulas y alergias, laboratorio, y facturación.

## 2. Cómo ejecutarlo

Requisitos: MySQL 8.0 (probado en 8.0.46), usuario con permisos de administrador.

Los scripts se ejecutan **en orden** sobre un servidor sin la base. `01_ddl.sql` empieza con `DROP DATABASE IF EXISTS medicita_ips;`.

```
sql/01_ddl.sql            43 tablas
sql/02_dml.sql            datos de prueba + 3 UPDATE, 2 DELETE y 4 errores provocados
sql/03_dql.sql            30 consultas
sql/04_funciones.sql      5 funciones + pruebas
sql/05_procedimientos.sql 5 procedimientos (+1 de apoyo) + pruebas
sql/06_triggers.sql       5 triggers + pruebas
sql/07_eventos.sql        5 eventos + pruebas (tarda unos 20 s por los SLEEP)
sql/08_dcl.sql            sp_anular_factura, roles, usuarios, permisos y evidencia
```

Algunas sentencias **deben fallar** (están marcadas con `-- ⚠️ ESPERADO: ERROR <código>`). En cada archivo van todas juntas en una sección final **"Pruebas que deben fallar"**, después de crear todos los objetos y de las pruebas que funcionan: así, aunque el cliente se detenga en el primer error, todas las funciones, procedimientos, triggers, roles y usuarios quedan creados. Para ejecutar también esas pruebas:

- **Consola de MySQL:** `mysql -u root -p --force < sql/01_ddl.sql` (y así con cada archivo), o dentro de la consola `SOURCE sql/01_ddl.sql;`, que continúa después de un error.
- **Workbench:** en la barra del editor SQL, activar el botón *"Toggle whether execution of SQL script should continue after failed statements"* antes de ejecutar cada archivo, o ejecutar cada prueba de la sección final por separado (cursor encima y Cmd/Ctrl + Enter).

Resultado de la corrida completa sobre un servidor limpio (los errores obtenidos son exactamente los esperados):

| Archivo | Errores esperados | Errores obtenidos |
|---|---|---|
| 01_ddl.sql | 0 | 0 |
| 02_dml.sql | 4 | 4 |
| 03_dql.sql | 0 | 0 |
| 04_funciones.sql | 3 | 3 |
| 05_procedimientos.sql | 14 | 14 |
| 06_triggers.sql | 7 | 7 |
| 07_eventos.sql | 0 | 0 |
| 08_dcl.sql | 4 | 4 |

## 3. Reglas corroboradas contra las entrevistas

Entrevistados: **Dra. Marcela Ortiz** (directora médica), **Hernán Rueda** (agendamiento y atención al usuario) y **Liliana Prada** (facturación y cartera).

| Regla | ¿Se confirma? | Evidencia (quién lo dijo) | Corrección |
|---|---|---|---|
| RP-01: Un paciente se identifica por tipo y número de documento; el número no se repite dentro del mismo tipo. | ✅ Sí | Hernán: "Un mismo número puede existir con dos tipos distintos, pero no se repite dentro del mismo tipo." | — Se protege con `UNIQUE(document_type_id, document_number)`. |
| RP-02: Cada paciente tiene un único número de teléfono. | ❌ No | Hernán: "Los pacientes tienen varios teléfonos, y uno es el principal para llamarlos." | Un paciente tiene **uno o varios** teléfonos y **exactamente uno es el principal**. Tabla `patient_phones`. |
| RP-03: Cada médico pertenece a una sola especialidad. | ❌ No | Dra. Ortiz: "La doctora Salazar es internista y también cardióloga, y atiende citas de las dos." | Un médico puede tener **varias** especialidades (N:M, tabla `doctor_specialties`). |
| RP-04: Un médico puede atender en varias sedes. | ✅ Sí | Dra. Ortiz: "Un mismo médico atiende en varias sedes, y eso no depende de la especialidad." | Se aclara que sede y especialidad son **independientes** (4FN): `doctor_sites` separada de `doctor_specialties`. |
| RP-05: La duración de una cita depende del tipo de cita. | ✅ Sí | Hernán: "El tipo de cita… define cuánto dura: 20, 30 o 40 minutos." | — `appointment_types.duration_min` con `CHECK IN (20,30,40)`. |
| RP-06: Un médico no puede tener dos citas que se crucen en el tiempo. | ⚠️ Incompleta | Hernán: "Un médico no puede tener dos citas que se crucen, y **un consultorio tampoco**." | Tampoco se pueden cruzar dos citas del **mismo consultorio**. Las canceladas no cuentan. |
| RP-07: No se puede agendar fuera del horario del médico ni durante sus novedades. | ✅ Sí | Dra. Ortiz: "En esas fechas no se le puede agendar nada." Hernán: "…y dentro de su horario." | — La cita debe caber **completa** en una franja de su horario de ese día. |
| RP-08: Una cita se puede cancelar sin indicar el motivo. | ❌ No | Hernán: "Toda cancelación lleva un motivo de nuestra lista… Sin motivo no se cancela." | Toda cancelación **exige un motivo del catálogo** `cancellation_reasons`. |
| RP-09: Cada cambio de estado de una cita queda en un historial. | ✅ Sí | Hernán: "Necesito saber cada cambio de estado: de cuál a cuál pasó, cuándo y quién lo hizo." | — Se precisa que el historial guarda estado anterior, nuevo, fecha y responsable. |
| RP-10: Un paciente puede tener varias afiliaciones vigentes al mismo tiempo. | ❌ No | Hernán: "Guardamos el historial, pero solo puede haber una afiliación vigente. Si no tiene ninguna vigente, se atiende como particular." | Muchas afiliaciones en el **historial**, pero **solo una vigente**. Sin vigente = **PARTICULAR**. |
| RP-11: Una atención registra uno o varios diagnósticos, y uno de ellos es el principal. | ✅ Sí | Dra. Ortiz: "Uno o varios diagnósticos con el código CIE-10 y uno de ellos marcado como principal." | — Además, el mismo diagnóstico no se repite en una atención. |
| RP-12: No se formula un medicamento cuyo principio activo cause alergia al paciente. | ✅ Sí | Dra. Ortiz: "Las alergias se registran contra el principio activo… no contra la marca." | — La alergia apunta a `active_ingredients`, no a `medications`. |
| RP-13: El precio de un servicio es el mismo para todos los pacientes. | ❌ No | Liliana: "El precio no es el mismo para todos: depende del plan del paciente… las tarifas cambian." | El precio depende del **servicio, el plan y la vigencia**. Se usa la tarifa vigente **el día de la atención**. |
| RP-14: Si hay un error en una factura, se borra y se vuelve a hacer. | ❌ No | Liliana: "Las facturas nunca se borran: si hay un error se anulan, y la DIAN y la auditoría las piden." | Las facturas **no se borran: se anulan** con fecha y motivo. Una atención anulada no se vuelve a facturar en este sistema. |
| RP-15: Una factura queda PAGADA cuando sus abonos completan el total. | ✅ Sí | Liliana: "PAGADA cuando los abonos completan el total." | — Se completa el ciclo: PENDIENTE → PARCIAL (con abonos) → PAGADA; VENCIDA a los 30 días sin pagar completa; ANULADA. |

### Reglas que faltaban

| Regla | Evidencia (quién lo dijo) |
|---|---|
| RN-16: Un médico atiende **cualquiera** de sus especialidades en **cualquiera** de sus sedes. | Dra. Ortiz (ejemplo del Dr. Pabón). |
| RN-17: La cita es en una especialidad que el médico tenga y en un consultorio de una sede donde el médico atienda. | Hernán. |
| RN-18: Registro médico y correo institucional únicos por médico. | Dra. Ortiz: "Cada médico tiene su registro médico y su correo institucional." |
| RN-19: Los signos vitales absurdos se rechazan (presión 1200, temperatura 5 °C). | Dra. Ortiz. |
| RN-20: Una fórmula tiene varios medicamentos, cada uno con dosis, frecuencia y número de días. | Dra. Ortiz. |
| RN-21: Una orden de laboratorio tiene varios exámenes; cada examen tiene unidad y rango; hay que saber si el resultado quedó fuera de rango. | Dra. Ortiz. |
| RN-22: El correo del paciente es opcional; uno o más contactos de emergencia. | Hernán: "…y correo, que no todos tienen… uno o más contactos de emergencia." |
| RN-23: La cita nace PROGRAMADA y pasa a CONFIRMADA, ATENDIDA, CANCELADA o NO_ASISTIO. | Hernán. |
| RN-24: Recordatorio el día anterior por SMS, correo o WhatsApp, guardando si se envió o falló. | Hernán. |
| RN-25: Encuesta de 1 a 5 con comentario opcional, solo a citas atendidas y una vez por cita. | Hernán. |
| RN-26: Una factura por atención, con renglones (uno por servicio) y precio **copiado** del día. | Liliana: "Si mañana cambia la tarifa, la factura vieja no debe cambiar." |
| RN-27: Cada plan tiene un porcentaje de copago que paga el paciente; el resto va a la aseguradora; particular = 100 %. | Liliana. |
| RN-28: Varios abonos por factura, con distintos medios de pago, siempre mayores que 0. | Liliana. |
| RN-29: Una tarifa tiene inicio y fin de vigencia, y el fin es posterior al inicio. | Liliana. |
| RN-30: Resumen mensual de producción por médico (atenciones y valor facturado) generado automáticamente. | Liliana: "Que el sistema lo arme solo." |

## 4. Normalización

**1FN · atributos multivaluados.** En la entrevista de Hernán, el paciente "tiene varios teléfonos". Guardarlos en una columna `telefonos = '300…, 315…, 607…'` rompe la 1FN (un valor por celda). Se crearon `patient_phones` (una fila por teléfono, con `is_main`) y `emergency_contacts`. Lo mismo pasa con las especialidades del médico (Dra. Salazar: internista y cardióloga): no van en una columna `especialidades`, van en `doctor_specialties`.

**2FN · dependencia de una parte de la clave.** Si los diagnósticos de una atención se guardaran como `attendance_diagnoses(attendance_id, diagnosis_code, diagnosis_name, is_main)` con clave `(attendance_id, diagnosis_code)`, el nombre "Hipertensión esencial" depende solo de `diagnosis_code`, no de la atención. Se repetiría en cada atención y podría escribirse distinto. Se movió a `diagnoses(code, name)` y la tabla puente solo guarda `attendance_id`, `diagnosis_id` e `is_main`. Igual con los renglones de factura: el nombre del servicio vive en `services`, no en `invoice_items`.

**3FN · dependencias transitivas.** En la cita, `appointment → appointment_type → duration_min`: la duración depende del tipo, no de la cita. Por eso `appointments` no guarda la duración ni la hora de fin; se calcula `start_at + duration_min`. Otros casos eliminados:
- `appointment → office → site`: la cita no guarda la sede, sale del consultorio.
- `patient → city → department`: la ciudad y su departamento viven en `cities`.
- `attendance → appointment → doctor/patient`: la atención no repite médico ni paciente.

**4FN · especialidades y sedes del médico.** Son dos hechos multivaluados **independientes** del médico (médico ↠ especialidad y médico ↠ sede). Una sola tabla `(médico, especialidad, sede)` obliga a guardar todas las combinaciones. El Dr. Pabón (pediatría y dermatología; Cabecera y Girón) necesita 4 filas:

| médico | especialidad | sede |
|---|---|---|
| Pabón | Pediatría | Cabecera |
| Pabón | Pediatría | Girón |
| Pabón | Dermatología | Cabecera |
| Pabón | Dermatología | Girón |

Si empieza a atender en Piedecuesta hay que insertar 2 filas (una por especialidad); si se inserta solo una, la tabla "dice" que en Piedecuesta solo atiende pediatría, lo cual es falso (anomalía de inserción). Con 3 especialidades y 3 sedes serían 9 filas. Se descompuso en `doctor_specialties(doctor_id, specialty_id)` y `doctor_sites(doctor_id, site_id)`: 2 + 2 filas, y agregar una sede es 1 fila. La consulta Q11 reconstruye las combinaciones con dos JOIN.

**Desnormalizaciones conscientes.** `invoice_items.unit_price` y `invoices.total_amount / insurer_id / plan_id / copay_percentage` repiten datos que se podrían calcular. Es intencional: la factura es un documento legal y debe quedar **congelada** como se emitió (Liliana: "la factura vieja no debe cambiar"). `invoice_items.line_total` es una columna generada (`quantity * unit_price`), así que no puede quedar inconsistente.

## 5. Diagramas

### 5.1 Diagrama entidad-relación

![Diagrama ER](diagramas/00_diagrama_er.png)

**Nota:** este diagrama **no se hizo a mano**. Se generó digitalmente desde `sql/01_ddl.sql` con Graphviz. Muestra las 26 tablas principales del modelo (pacientes, médicos, agenda, atención, fórmulas, alergias, aseguramiento y facturación), solo con sus llaves y columnas clave, para que se lean las relaciones con notación pata de gallo (| uno, O cero, < muchos).

### 5.2 Diagrama lógico por ingeniería inversa

![Diagrama lógico](diagramas/00_diagrama_logico.png)

**Nota sobre cómo se obtuvo:** la versión de MySQL Workbench instalada (26.10) ya no trae la opción *Database → Reverse Engineer*. Por eso este diagrama lógico no se sacó de Workbench: se generó automáticamente leyendo `sql/01_ddl.sql` (todas las `CREATE TABLE`, sus `PRIMARY KEY`, `FOREIGN KEY` y `UNIQUE`) y dibujándolo con Graphviz. Igual que la ingeniería inversa, sale de lo que realmente está en el código y no de lo que se planeó en papel. Muestra las 43 tablas agrupadas en los 9 bloques (y, desde el Examen #1, las 5 tablas del programa de crónicos en el bloque 10; ver la sección "Programa de crónicos"), con la PK subrayada, las marcas FK/UQ y la notación pata de gallo (| uno, O cero, < muchos).

**Diferencias entre los dos diagramas:** los dos salen del mismo `01_ddl.sql`, así que no hay contradicciones entre ellos. El 5.1 es una vista resumida (26 tablas principales, solo llaves y columnas clave) para leer las relaciones del negocio. El 5.2 es el modelo completo: las 43 tablas con todas sus columnas y tipos, incluidos los catálogos (ciudades, tipos de documento, motivos de cancelación, medios de pago) y los bloques de laboratorio, recordatorios y encuestas.

## 6. Reglas que la estructura no puede proteger

Lo que se valida dentro de **una fila** se hizo con `CHECK`, `UNIQUE`, `FK`, `ENUM` y columnas generadas. Estas reglas comparan **varias filas o varias tablas**, así que se resolvieron en la fase 5:

| Regla | Por qué no alcanza la estructura | Dónde se resolvió |
|---|---|---|
| El médico no tiene dos citas que se crucen (RP-06) | Compara la cita nueva con las existentes | `fn_medico_disponible` (F-5), usada por `sp_agendar_cita` (P-3) |
| El consultorio no tiene dos citas que se crucen (RP-06) | Igual | `sp_agendar_cita` (P-3) |
| Cita dentro del horario y fuera de novedades (RP-07) | Compara con `doctor_schedules` y `doctor_absences` | `fn_medico_disponible` (F-5) |
| Especialidad del médico y sede del consultorio (RN-17) | Compara con `doctor_specialties` y `doctor_sites` | `sp_agendar_cita` (P-3) |
| Solo se cancelan citas PROGRAMADA/CONFIRMADA con motivo del catálogo (RP-08) | Depende del estado actual | `sp_cancelar_cita` (P-2). Además el `CHECK` obliga a tener motivo si está CANCELADA. |
| Historial de estados (RP-09) | Hay que escribir en otra tabla | `trg_appointments_after_update` (T-3) |
| Signos vitales con mensaje claro (RN-19) | Los rangos sí están en `CHECK`; el trigger da el mensaje en español | `trg_vital_signs_before_insert` (T-1) |
| Alergia por principio activo (RP-12) | Compara con las alergias del paciente de la fórmula | `trg_prescription_items_before_insert` (T-5) |
| Las facturas no se borran (RP-14) | `DELETE` no tiene `CHECK` | `trg_invoices_before_delete` (T-2) + sin `DELETE` en los roles + `sp_anular_factura` |
| Tarifa vigente del día (RP-13) y vigencias que no se cruzan | Hay que buscar entre varias vigencias | `fn_tarifa_vigente` (F-3) lanza error si no hay o si hay dos |
| Factura con la tarifa y el copago del día, todo o nada (RN-26, RN-27) | Varias tablas en una transacción | `sp_facturar_atencion` (P-4) |
| PARCIAL / PAGADA (RP-15) | Suma de varios abonos | `trg_payments_after_insert` (T-4), con `fn_saldo_factura` (F-4) |
| VENCIDA a los 30 días | Depende del paso del tiempo | `evt_marcar_facturas_vencidas_diario` (E-4) |
| Una sola afiliación vigente en el tiempo (RP-10) | Las fechas comparan filas | `UNIQUE(patient_id, active_flag)` evita dos activas; `evt_vencer_afiliaciones_diario` (E-3) inactiva las que vencieron |
| Recordatorio del día anterior (RN-24) | Depende del paso del tiempo | `evt_generar_recordatorios_diario` (E-2) |
| Inasistencias | Depende del paso del tiempo | `evt_marcar_inasistencias_diario` (E-1) |
| Resumen mensual automático (RN-30) | Agrega muchas filas | `evt_resumen_produccion_mensual` (E-5) y `sp_reporte_produccion` (P-5) |

**Reglas que sí quedaron en la estructura** (exigidas por el enunciado):

| Regla | Cómo |
|---|---|
| Documento único por tipo | `UNIQUE(document_type_id, document_number)` |
| Un solo teléfono principal | Columna generada `main_flag = IF(is_main, 1, NULL)` + `UNIQUE(patient_id, main_flag)`. Un índice UNIQUE permite muchos NULL pero un solo 1. |
| Diagnóstico sin repetir y un solo principal | `UNIQUE(attendance_id, diagnosis_id)` y la misma técnica `main_flag` |
| Una encuesta por cita, calificación 1–5 | `satisfaction_surveys.attendance_id UNIQUE` + `CHECK (score BETWEEN 1 AND 5)`. Como cuelga de la **atención**, solo las citas atendidas pueden tener encuesta. |
| Una sola factura por atención | `invoices.attendance_id UNIQUE` |
| Abonos mayores que 0 | `CHECK (amount > 0)` |
| Rangos de signos vitales | `CHECK` por columna y `CHECK (diastolic_bp < systolic_bp)` |
| Fin de tarifa posterior al inicio | `CHECK (valid_to > valid_from)` |
| Cancelada ⇒ con motivo | `CHECK (status <> 'CANCELADA' OR cancellation_reason_id IS NOT NULL)` |
| Anulada ⇒ con fecha y motivo | `CHECK (status <> 'ANULADA' OR (voided_at IS NOT NULL AND void_reason IS NOT NULL))` |

## 7. Características de las funciones

| Función | Características | Por qué |
|---|---|---|
| `fn_edad(p_fecha_nacimiento, p_fecha_ref)` | `DETERMINISTIC`, `NO SQL` | Solo calcula con sus dos parámetros; con las mismas fechas siempre da la misma edad y no lee tablas. |
| `fn_imc(p_peso_kg, p_talla_cm)` | `DETERMINISTIC`, `NO SQL` | Fórmula pura: peso / talla². No consulta nada. |
| `fn_tarifa_vigente(p_servicio, p_plan, p_fecha)` | `NOT DETERMINISTIC`, `READS SQL DATA` | Lee `tariffs`. Con los mismos parámetros puede devolver otro precio si alguien corrige una tarifa. No escribe. |
| `fn_saldo_factura(p_factura)` | `NOT DETERMINISTIC`, `READS SQL DATA` | Lee `invoices` y `payments`; el saldo de la misma factura cambia con cada abono. |
| `fn_medico_disponible(p_medico, p_inicio, p_duracion_min)` | `NOT DETERMINISTIC`, `READS SQL DATA` | Lee horarios, novedades y citas; la respuesta cambia cuando se agenda o cancela. |

Declarar `DETERMINISTIC` una función que lee tablas sería mentirle a MySQL: el optimizador o la replicación podrían reutilizar un resultado viejo.

## 8. Roles y permisos

| Rol | Puede | No puede | Usuario de prueba |
|---|---|---|---|
| `rol_recepcion` | `SELECT` en pacientes, teléfonos, contactos, médicos, horarios, novedades, agenda y catálogos. `EXECUTE` en `sp_registrar_paciente`, `sp_agendar_cita`, `sp_cancelar_cita`. | Ver datos clínicos o de facturación. `INSERT/UPDATE` directo en citas. | `usr_recepcion` |
| `rol_medico` | `SELECT` en pacientes, agenda y catálogos clínicos. `SELECT, INSERT, UPDATE` en atenciones, signos vitales, diagnósticos, procedimientos, fórmulas, laboratorio y alergias. `EXECUTE` en `sp_registrar_atencion` (marca la cita ATENDIDA). | Ver facturación. `DELETE` de datos clínicos. | `usr_medico` |
| `rol_facturacion` | `SELECT` en atenciones, procedimientos, tarifas, planes, aseguradoras y facturas. `INSERT` en `payments`. `EXECUTE` en `sp_facturar_atencion`, `sp_anular_factura`, `sp_reporte_produccion`. | Ver diagnósticos, fórmulas o laboratorio. `UPDATE` o `DELETE` sobre `invoices`. | `usr_facturacion` |
| `rol_auditor` | `SELECT` en todas las tablas; en `patients` solo por columnas (sin documento, dirección ni correo). | Ver `patient_phones`, `emergency_contacts` ni las columnas de contacto. Modificar algo. | `usr_auditor` |
| `rol_admin_bd` | `ALL PRIVILEGES ON medicita_ips.*` | Nada fuera de `medicita_ips`. | `usr_admin_bd` |

¿Por qué recepción puede agendar sin tener `INSERT` en `appointments`? Los procedimientos son `SQL SECURITY DEFINER` (por defecto): se ejecutan con los permisos de quien los creó. El rol solo necesita `EXECUTE`. Así la única forma de crear o cancelar una cita es pasando por las validaciones.

La evidencia (`SHOW GRANTS`, una acción permitida y una denegada por rol con el error real 1142, 1143 o 1370) está en `sql/08_dcl.sql`.

## 9. Capturas

Todas las capturas están en la carpeta `capturas/` y se tomaron en MySQL Workbench sobre la base `medicita_ips` ya cargada.

### 9.1 Consulta Q1 · pacientes nacidos antes de 1960

Filtro por fecha, `CONCAT` para armar el nombre y orden del mayor al menor.

![Q1](capturas/01_consulta_q1_pacientes_antes_1960.png)

### 9.2 Consulta Q11 · médico, especialidad y sede

Reconstruye con dos JOIN las combinaciones que la 4FN separó en `doctor_specialties` y `doctor_sites`. El Dr. Pabón aparece 4 veces (2 especialidades × 2 sedes) aunque en la base solo tiene 2 + 2 filas.

![Q11](capturas/02_consulta_q11_medico_especialidad_sede.png)

### 9.3 Consulta Q30 · los 3 diagnósticos más frecuentes por sede

CTE + función de ventana `ROW_NUMBER() OVER (PARTITION BY sede …)`. Se usa `ROW_NUMBER` y no `RANK` para que salgan exactamente 3 por sede; el empate se rompe por código CIE-10.

![Q30](capturas/03_consulta_q30_top3_diagnosticos_sede.png)

### 9.4 Procedimiento `sp_agendar_cita`

Agenda una cita revisando especialidad, sede, horario, novedades y cruces del médico y del consultorio. La cita queda **PROGRAMADA** y su primer estado queda en el historial.

![sp_agendar_cita](capturas/04_procedimiento_sp_agendar_cita.png)

### 9.5 Trigger T-5 · alergia por principio activo

Se intenta formular Motrin a la paciente alérgica al **ibuprofeno**. El trigger `BEFORE INSERT` de `prescription_items` busca el principio activo del medicamento en sus alergias y lanza el error 1644. El error es la prueba de que funciona: la fila no se inserta.

![Trigger alergia](capturas/05_trigger_alergia_ibuprofeno.png)

### 9.6 Evento E-4 · facturas vencidas

Lista de los 5 eventos de la base y conteo de facturas por estado. `evt_marcar_facturas_vencidas_diario` pasó a **VENCIDA** las facturas con más de 30 días sin pagar completas; nadie cambió ese estado a mano.

![Eventos](capturas/06a_evento_lista_eventos.png)

![Facturas por estado](capturas/06b_evento_facturas_por_estado.png)

## 10. Decisiones de diseño

- **Fecha de corte** `2026-11-30`. "Hasta el corte" incluye todo el día 30 (`< '2026-12-01'`). Los eventos usan esa fecha y no `CURDATE()`.
- **Hora de fin de la cita** no se guarda (3FN): `start_at + duration_min` del tipo.
- **Encuesta colgada de la atención** y no de la cita: así "solo citas atendidas" queda garantizado por la estructura.
- **Columna `updated_by` y `status_changed_at` en `appointments`**: T-3 las lee para saber quién y cuándo cambió el estado. Los procedimientos y eventos las llenan.
- **Afiliación activa única**: misma técnica del teléfono principal (`active_flag` + `UNIQUE`).
- **T-4 y el error 1442**: el trigger está en `payments` y actualiza `invoices`. Nunca modifica su propia tabla.
- **Medicamento con un solo principio activo**: simplificación; los combinados (como trimetoprima/sulfametoxazol) se registran como un principio activo propio.
- **Sedes y planes** tienen 4 filas cada uno: son catálogos fijados por el negocio. Todas las demás tablas tienen 10 o más filas.
- **Los nombres de los triggers no cambiaron**: las tablas se llaman igual que en el enunciado (`vital_signs`, `invoices`, `appointments`, `payments`, `prescription_items`).
- **Eventos**: se crean recurrentes (`EVERY 1 DAY` / `EVERY 1 MONTH`) con primera ejecución a los 2 segundos para probarlos. Después de la prueba se reprograman a su hora real y se dejan en `DISABLE` para que no vuelvan a tocar los datos de prueba.
- **Códigos CUPS** de los servicios son ilustrativos.

## 11. Conclusiones

1. **Corroborar las reglas antes de diseñar cambió el modelo.** De las 15 reglas preliminares, 6 estaban mal (RP-02, 03, 08, 10, 13 y 14) y 1 estaba incompleta (RP-06). Si hubiera diseñado con la lista original, la base tendría un solo teléfono por paciente, una sola especialidad por médico, un precio único por servicio y facturas que se borran. Las entrevistas además dieron 15 reglas nuevas (RN-16 a RN-30) que no estaban en ninguna lista.

2. **La estructura protege todo lo que puede.** Llaves primarias y foráneas, `UNIQUE`, `CHECK`, `NOT NULL` y columnas generadas resuelven la mayoría de las reglas sin una línea de código: documento único por tipo, un solo teléfono principal y una sola afiliación vigente (`main_flag` / `active_flag` + `UNIQUE`), motivo obligatorio al cancelar, abonos mayores que 0, la encuesta solo para citas atendidas porque cuelga de `attendances`. Lo que depende de otras filas o del tiempo (cruces de horario, alergias, saldos, vencimientos) no lo puede revisar un `CHECK`, y para eso se usaron triggers, procedimientos y eventos.

3. **Los tres incidentes de octubre ya no pueden repetirse.**
   - **Doble cita:** `sp_agendar_cita` usa `fn_medico_disponible` y revisa también el consultorio. Recepción solo tiene permiso de ejecutar el procedimiento, no de insertar directo en la tabla.
   - **Alergia:** la alergia se guarda contra el principio activo y no contra la marca, así el trigger T-5 rechaza Motrin, Advil o cualquier marca con ibuprofeno (captura 9.5).
   - **Cartera:** la factura copia precio y copago del día, las facturas no se borran (trigger T-2), el estado lo calculan el trigger T-4 y el evento E-4, y la consulta de cartera suma los abonos en una subconsulta para no duplicar valores.

4. **Normalizar y desnormalizar son decisiones, no reglas fijas.** Llevé el modelo a 4FN (especialidades y sedes del médico en tablas separadas) y no guardé la hora de fin de la cita porque se calcula. Pero la factura sí repite precio y copago a propósito, porque es un documento legal que no debe cambiar cuando cambian las tarifas.

5. **Lo más difícil** fue la validación de la agenda: que la cita quepa completa en el horario, que no caiga en novedades y que no se cruce con otra del médico ni del consultorio, sin contar las canceladas. También aprendí que el orden de los scripts importa: Workbench se detiene en el primer error, así que las pruebas que deben fallar las dejé al final de cada archivo. Y que un evento hay que probarlo con datos controlados y luego desactivarlo para que no modifique los datos de prueba.

## Programa de crónicos

Examen #1 · rama `examen/MoraOscar` · archivo `sql/09_examen_cronicos.sql`.

### 1. Problema que resuelve

Los pacientes con hipertensión o diabetes solo aparecían en el sistema cuando se sentían mal y pedían una cita. Este módulo permite **inscribirlos** en un programa, **fijar metas** por indicador, **programar controles** periódicos, **registrar mediciones** y **generar alertas** cuando una medición se sale de la meta o cuando el paciente lleva demasiado tiempo sin control.

### 2. Cómo ejecutarlo

Primero se ejecutan `01` a `08` (ver sección 2) y luego el `09`. El archivo tiene sentencias marcadas `⚠️ ESPERADO` que deben fallar, así que se recomienda la terminal con `--force` para que continúe después de cada error:

```
mysql -u root -p --force medicita_ips < sql/09_examen_cronicos.sql
```

El archivo tiene 5 secciones: **1. DDL**, **2. DML**, **3. DQL**, **4. DQL avanzado** (función, procedimiento, trigger y evento) y **5. DCL**. Al final borra el usuario y el rol de prueba (limpieza).

### 3. Tablas nuevas

| Tabla | Para qué sirve | FK hacia tablas existentes | FK internas |
|---|---|---|---|
| `program_goals` | Metas por programa e indicador | — | — |
| `program_enrollments` | Inscripción de un paciente en un programa | `patient_id` → `patients`, `doctor_id` → `doctors` | — |
| `program_controls` | Controles programados y realizados | `attendance_id` → `attendances` (opcional) | `enrollment_id` → `program_enrollments` |
| `control_measurements` | Mediciones tomadas en un control | — | `control_id` → `program_controls` |
| `program_alerts` | Alertas FUERA_DE_META y SIN_CONTROL | — | `enrollment_id` → `program_enrollments`, `measurement_id` → `control_measurements` |

### 4. Reglas y cómo se protegen

| Regla | Cómo se protege |
|---|---|
| RC-02 · Inscribir solo con el diagnóstico del programa confirmado a esa fecha | Procedimiento `sp_inscribir_paciente_cronico` |
| RC-03 · Un paciente no se inscribe dos veces en el mismo programa | `UNIQUE (patient_id, program)` |
| RC-04 · Intervalo de control de 30, 60 o 90 días | `CHECK (interval_days IN (30,60,90))` y validación en el procedimiento |
| RC-05 · Egresada si y solo si tiene fecha y motivo de egreso | `CHECK` "si y solo si" en `program_enrollments` |
| RC-06 · Una meta por programa e indicador, con al menos un límite y máximo mayor que mínimo | `UNIQUE (program, indicator)` y dos `CHECK` |
| RC-07 · Control REALIZADO si y solo si tiene fecha de realización | `CHECK` "si y solo si" en `program_controls` |
| RC-08 · Una atención se enlaza a un solo control; un control por inscripción y fecha | `UNIQUE` en `attendance_id` y `UNIQUE (enrollment_id, scheduled_on)` |
| RC-09 · Un valor por indicador en cada control, siempre positivo | `UNIQUE (control_id, indicator)` y `CHECK (measured_value > 0)` |
| Medición solo en un control realizado | Trigger `trg_control_measurements_after_insert` (error 1644) |
| RC-10 · Medición fuera de meta genera alerta | Trigger `trg_control_measurements_after_insert` |
| RC-11 · Alerta por paciente sin control | Evento `evt_alertar_sin_control_diario` |
| RC-12 · Alerta GESTIONADA si y solo si tiene fecha de gestión | `CHECK` "si y solo si" en `program_alerts` |

**Decisiones de diseño:**

- `patients` no tiene una columna de "activo". Por eso, **paciente activo** = existe y no tiene una inscripción egresada por FALLECIMIENTO.
- "Fuera de meta" **no se guarda** en la medición: se calcula comparando contra `program_goals`. Guardarlo sería un dato derivado que puede quedar desactualizado si cambia la meta (3FN).
- En `program_goals` un límite en `NULL` significa "sin límite" (por ejemplo, una meta que solo tiene máximo).

### 5. Función `fn_dias_sin_control`

Devuelve los días que lleva una inscripción sin control realizado, hasta una fecha dada. Si nunca ha tenido control, cuenta desde la fecha de inscripción.

| Característica | Valor | Por qué |
|---|---|---|
| `READS SQL DATA` | Sí | Lee `program_enrollments` y `program_controls`, no los modifica |
| `DETERMINISTIC` | No | Con los mismos parámetros puede dar otro resultado si cambian los datos |
| Fecha | Parámetro `p_fecha` | No usa `CURDATE()`, para que el resultado sea reproducible con la fecha de corte |

### 6. Rol `rol_enfermeria_cronicos` (privilegio mínimo)

Usuario de prueba: `enfermera_medicita`.

| Puede | No puede |
|---|---|
| Consultar las 5 tablas del programa | Borrar nada |
| Programar controles y actualizar solo `status`, `performed_at` y `notes` | Cambiar metas |
| Registrar mediciones | Inscribir con un `INSERT` directo |
| Gestionar alertas: solo `status`, `managed_at` y `management_note` | Ver documento, dirección ni correo de los pacientes |
| Ver nombres de pacientes y médicos, y teléfonos | Ver la facturación |
| Inscribir solo con `sp_inscribir_paciente_cronico` y usar `fn_dias_sin_control` | |

**Evidencia** (sección 5 del archivo, iniciando sesión como `enfermera_medicita`): consultar nombres funciona y el procedimiento inscribe al paciente 26; consultar `email` da **ERROR 1143**; `DELETE` en `program_alerts`, `UPDATE` en `program_goals` e `INSERT` directo en `program_enrollments` dan **ERROR 1142**.

### 7. Diagrama lógico actualizado

![Diagrama lógico](diagramas/00_diagrama_logico.png)

El diagrama de la sección 5.2 se actualizó con las 5 tablas nuevas (bloque 10). Igual que antes, se **generó digitalmente desde el DDL** (`01_ddl.sql` más las `CREATE TABLE` de `09_examen_cronicos.sql`) con Graphviz, porque MySQL Workbench 26.10 no tiene ingeniería inversa.

### 8. Evidencias del trigger y del evento

| Objeto | Prueba | Resultado esperado |
|---|---|---|
| Trigger | Medición en un control PROGRAMADO | Rechazada con **ERROR 1644** |
| Trigger | LDL 140 (meta máx. 129), diastólica 80 y glucosa 100 en un control de hipertensión | Solo se crea **una** alerta FUERA_DE_META (la del LDL) |
| Evento | Se dispara una vez | El control vencido pasa a **INCUMPLIDO** y se crea una alerta **SIN_CONTROL** nueva |
| Evento | Se dispara otra vez | **No duplica** la alerta (sigue abierta la anterior) |
