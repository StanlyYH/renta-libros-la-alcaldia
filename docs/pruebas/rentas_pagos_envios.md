# Pruebas de rentas, pagos y envíos

## Revisión de archivos

Se comprobaron los nombres, tipos, claves, índices y referencias de las 12 tablas
contra el DDL publicado de Catálogo y el commit 30c563d de Clientes.
Las capturas de la VM MariaDB 11.4.14 del 3 de diciembre de 2026
muestran 36 tablas y 42 claves foráneas tras ejecutar los tres bloques.

## Comprobaciones de estructura

Ejecutar `sql/07_pruebas/03_rentas_pagos_envios.sql`.
La primera consulta corresponde a la creación de tablas y la segunda a la
aplicación de relaciones.

| Caso | Resultado esperado | Resultado real | Estado |
|---|---|---|---|
| Tablas del bloque | 12 | Pendiente | Por ejecutar |
| Motor y colación | Los tres controles devuelven 1 | Pendiente | Por ejecutar |
| Claves foráneas del bloque | 19 y cantidad_correcta igual a 1 | Pendiente | Por ejecutar |
| Total de la base tras integrar estructuras | 36 tablas y 42 FK entre los tres bloques | 36 tablas y 42 FK en las capturas de DBeaver | Comprobado |

## Pruebas de datos y operaciones

Se prepararán los datos y se ejecutarán estos casos al implementar las
operaciones del bloque. Cada error esperado se prueba por separado.

| Caso | Resultado esperado | Estado |
|---|---|---|
| Repetir un nombre de tipo de daño | Rechazo por uq_tipos_dano_nombre | Pendiente |
| Repetir un nombre de empresa | Rechazo por uq_empresas_envio_nombre | Pendiente |
| Crear una empresa omitiendo activo | Valor inicial 1 | Pendiente |
| Registrar activo igual a 2 | Rechazo por el CHECK de la tabla | Pendiente |
| Repetir una copia en la misma renta | Rechazo por uq_detalle_renta_renta_id_copia_id | Pendiente |
| Reutilizar una copia en otra renta histórica | Admitido por la clave única del detalle | Pendiente |
| Devolver dos veces un detalle | Rechazo por uq_devoluciones_detalle_renta_id | Pendiente |
| Crear una multa con ambos orígenes o con ambos en NULL | Rechazo por ck_multas_origen | Pendiente |
| Registrar un pago o multa con monto cero o negativo | Rechazo por el CHECK de monto | Pendiente |
| Registrar un precio aplicado, tarifa o cargo negativo | Rechazo por el CHECK del importe correspondiente | Pendiente |
| Repetir plan y vigencia en tarifas | Rechazo por la clave única de tarifas | Pendiente |
| Repetir empresa y municipio en zonas_cobertura | Rechazo por la clave única de cobertura | Pendiente |
| Referenciar un padre inexistente | Rechazo por la FK correspondiente | Pendiente |
| Registrar renta con membresía vencida | La operación de renta rechaza el registro | Pendiente de procedimiento |
| Rentar una copia que ya está prestada | La operación de renta rechaza el registro, incluso con solicitudes concurrentes | Pendiente de procedimiento |
| Registrar un envío a la dirección de otro titular | La operación de envío rechaza el registro | Pendiente de procedimiento |
| Cambiar el precio del libro | Las rentas anteriores conservan precio_aplicado | Pendiente de datos y operación |
| Devolver parte de una renta | Las copias devueltas y las pendientes se identifican por detalle | Pendiente de datos y operación |
| Calcular el saldo con varios detalles, multas, envíos y pagos | Cada componente se suma por separado para la misma renta | Ejecutadas en MariaDB: consulta real sin filas y prueba aislada con tres filas; componentes comprobados |

## Primera carga de datos

Las capturas del equipo muestran 3 clientes, 3 planes, 2 membresías,
1 usuario y 2 métodos de pago del archivo de Derick.

Se prepararon 3 tipos de daño, 3 empresas y 3 tarifas mensuales en
`sql/03_datos/03_rentas_pagos_envios.sql`. Los IDs de planes son
los publicados por Derick. Se eligió 2025-12-01 como vigencia inicial
de ejemplo, coincidiendo con el inicio más antiguo de sus membresías
de prueba. La captura de DBeaver confirma 3 registros en tipos_dano,
3 en empresas_envio y 3 en tarifas.

Las zonas de cobertura y las operaciones con rentas se completarán
con los datos de prueba coordinados entre los bloques.

## Auditoría del bloque de Clientes

En la VM se instalaron el trigger y el procedimiento del commit 30c563d.
El usuario confirmó rol_actualizado y auditoria_creada con valor 1.
La captura final muestra rol_restaurado y auditoria_revertida con
valor 1 después de ROLLBACK.

## Vista de cuotas mensuales vigentes

`vw_rentas_tarifas_vigentes` selecciona por plan la tarifa activa
con el inicio de vigencia más reciente hasta la fecha local de Honduras.
La fecha local se obtiene de UTC restando seis horas, como se acordó
para los instantes operativos del proyecto.

La clave única de tarifas sobre (tipo_membresia_id, vigente_desde)
soporta la búsqueda por plan y fecha y evita dos filas con la misma
fecha de inicio para un plan.

| Caso | Resultado esperado | Resultado real | Estado |
|---|---|---|---|
| Consultar cuotas con la primera carga | BookBásica 300.00, BookPlus 600.00 y BookPremium 1000.00 | La captura de DBeaver del 3 de diciembre muestra los tres importes, cupos 2/5/10 y envío 0/0, 1/0, 1/1 | Comprobado |

## Consulta de saldos

La consulta de sql/04_consultas/03_rentas_pagos_envios.sql suma los
movimientos de libros, ambos orígenes de multas, envíos y pagos antes de
unirlos con rentas. Conserva pagos de igual importe, omite multas y pagos
inactivos y envíos inactivos o cancelados. Obtiene cliente_id desde la
membresía y muestra el estado de la renta, incluso si está inactiva.
La cuota mensual queda fuera del saldo de renta. Un saldo negativo se
muestra sin resolver la política pendiente sobre pagos en exceso.

sql/07_pruebas/03_saldos_aislados.sql contiene datos ficticios en CTE,
sin escribir tablas. Espera saldos 270, 0 y -50. La misma consulta pasó
la comprobación de agregación en SQLite en memoria, incluyendo una base
sin rentas. Posteriormente el usuario ejecutó ambos scripts en la VM
MariaDB 11.4.14. La consulta real devolvió cero filas y la prueba aislada,
tres filas. La captura del 3 de diciembre muestra libros/multas/envíos/pagos
200/100/50/80, 0/0/0/0 y 100/0/0/150, respectivamente. Estos componentes
corresponden a saldos 270, 0 y -50; los valores de la última columna quedan
fuera del área legible de la captura. Falta probar con operaciones persistidas
y los datos integrados del catálogo.

## Elegibilidad de membresía para una nueva renta

La consulta de sql/04_consultas/03_rentas_pagos_envios.sql comprueba
cliente y usuario activos, y el intervalo de vigencia [fecha_inicio,
fecha_fin) según el calendario de Honduras. Para dos membresías vigentes
del mismo cliente devuelve MEMBRESIAS_SUPERPUESTAS y evita elegir una
arbitrariamente. Los casos de los datos de Derick esperan dos APTO,
tres SIN_MEMBRESIA_VIGENTE; el último usa la fecha actual de Honduras.
Las comprobaciones de límites y solapamiento pasaron en SQLite en
memoria. La captura de DBeaver del 3 de diciembre muestra dos casos
APTO_PARA_RENTAR y tres SIN_MEMBRESIA_VIGENTE, incluyendo el día exacto
de fin y la fecha actual de Honduras. El caso de solapamiento permanece
comprobado solo en SQLite en memoria. Es un diagnóstico
de elegibilidad: la comprobación atómica con el registro de la renta
sigue pendiente de implementar.

## Cupo mensual por ejemplar

El acuerdo del equipo cuenta cada detalle_renta de rentas activas por
membresia_id. Los períodos mensuales se anclan en fecha_inicio; el último
día de vigencia es fecha_fin excluida. La consulta de diagnósticos en
sql/04_consultas/03_rentas_pagos_envios.sql comprueba el cupo en los dos
períodos históricos de los datos de Derick. Antes de cargar rentas, el
resultado esperado es 0 ejemplares y 2/5 disponibles. La captura del
3 de diciembre en MariaDB 11.4.14 confirma ambas filas, los períodos
[2026-01-01, 2026-02-01) y [2025-12-01, 2026-01-01),
y 0 ejemplares rentados. La validación transaccional de altas nuevas
sigue pendiente.

sql/07_pruebas/03_cupo_mensual_aislado.sql evalúa una membresía
ficticia desde el 31 de enero. Comprueba el reinicio en febrero y marzo,
y excluye una renta inactiva; no escribe en tablas. Esperado para
27/02, 28/02, 30/03, 31/03: 0, 1, 0, 2 disponibles.
La captura de DBeaver del 3 de diciembre muestra los cuatro resultados
esperados: 0, 1, 0 y 2 ejemplares disponibles, con límites mensuales
[31/01, 28/02), [28/02, 31/03) y [31/03, 30/04). La fila
inactiva no se sumó al cupo.

## Procedimiento de registro (preparado)

sp_rentas_registrar(membresia_id, usuario_id, fecha_limite, lista_json)
valida la vigencia local, cuentas activas, copias únicas y disponibles,
cupo del aniversario mensual y precio activo vigente. Bloquea la
membresía y cada copia para registrar cabecera, detalles y cambio a RENTADA
en la misma transacción. El manejador de errores deshace los cambios.
La captura de DBeaver del 3 de diciembre de 2026 muestra una fila de
information_schema.ROUTINES para sp_rentas_registrar; MariaDB 11.4.14
aceptó su definición. La automatización de devoluciones debe
coordinarse con Darlan.
El 3 de diciembre se ejecutaron por separado las dos llamadas de
sql/07_pruebas/03_procedimiento_negativos.sql. La lista vacía devolvió
SQLSTATE 45000 (lista de copias vacía o repetida); la membresía vencida
devolvió SQLSTATE 45000 (membresía no vigente o cuenta inactiva).
El conteo posterior fue 0 rentas y 0 detalles.

El 3 de diciembre se ejecutó sql/07_pruebas/03_procedimiento_positivo.sql
con datos de prueba identificados. El procedimiento creó la renta 1
para la membresía 3 del cliente 4: dos detalles de L 75.00, subtotal
L 150.00 y dos copias en estado RENTADA. El resultado procede de una
consulta de unión de las tablas reales.

La prueba sql/07_pruebas/03_cupo_mensual_bloqueo.sql devolvió
SQLSTATE 45000 (Cupo mensual insuficiente) al intentar una nueva renta
con la misma membresía BookBásica. La consulta posterior mostró 1 renta
y 2 detalles: el intento rechazado no creó registros adicionales.
El 4 de diciembre se instaló sp_devoluciones_registrar y se ejecutó
sql/07_pruebas/03_devolucion_parcial.sql. La copia TEST-STANLY-01 quedó
DISPONIBLE con una devolución; TEST-STANLY-02 siguió RENTADA sin
devolución. Ambos detalles originales se conservaron.

La captura de DBeaver aportada posteriormente confirma la devolución
con daño de TEST-STANLY-02: sp_devoluciones_registrar devolvió
devolucion_id = 2, copia_id = 2 y estado_final = DANADA. Una consulta
posterior de las tablas reales mostró esa copia en DANADA, con
devolucion_id = 2 y dano_reportado_id = 1. El primer intento devolvió
SQLSTATE 45000 (Falta estado de devolucion) porque todavía no existía
el estado DANADA en esa base; se cargó ese estado y se repitió la llamada.
El script
sql/07_pruebas/03_devolucion_con_dano_verificacion.sql permite comprobar
de nuevo el estado final sin repetir la operación.

### Ejecución con la cuenta operativa

En la VM del equipo, `CURRENT_USER()` confirmó la cuenta
`alcaldia_operador@10.0.2.2`. Una segunda devolución del detalle 2 falló
con `45000` y el mensaje `Ejemplar ya devuelto`. Un `UPDATE` directo sobre
`copias_libro` con `WHERE 1 = 0` se rechazó con el error `1142`.

La misma cuenta registró la renta 2 para `TEST-OPERADOR-01` con un ejemplar
y luego ejecutó la devolución 3 sin daño. El detalle 3 siguió asociado a
la renta 2 y una consulta desde la conexión de desarrollo confirmó que
la copia 3 volvió a `DISPONIBLE`. Los dos procedimientos usaban
`SQL SECURITY DEFINER` con `la_alcaldia_rutinas@localhost`.

### Instalación y prueba con el Catálogo integrado

El 7 de diciembre de 2026, la salida de MariaDB en la VM confirmó la
instalación de los tres bloques desde `f83f1b4` en la base vacía
`renta_libros_la_alcaldia_prueba`. Se obtuvieron 36 tablas base, 42 claves
foráneas, 30 libros, 60 copias y 30 precios de Catálogo. Se verificaron la
clave temporal de membresías y las dos rutinas con el definidor de prueba.

La prueba registró la renta 1 con un ejemplar del catálogo de Darlan,
`INV-0001`. Una consulta mostró el estado `RENTADA` y el precio aplicado
de la renta fue L 67.88. La devolución 1 dejó la copia en `DANADA`. La
consulta final confirmó ese estado y el daño reportado 1.

Esta prueba se ejecutó desde la consola administrativa de MariaDB, con
las rutinas instaladas bajo la cuenta definidora de prueba. El rechazo
de escritura directa de la cuenta operativa se verificó en la ejecución
descrita en la sección anterior. La carga a la base poblada requiere
adaptar las referencias del catálogo a los IDs de esa instancia.

### Procedimientos de consulta y baja

`sql/09_procedimientos/03_consulta_y_baja.sql` añade dos procedimientos
con `SQL SECURITY INVOKER`. La consulta usa el código único del ejemplar.
La baja utiliza la PK del tipo de daño y la FK
`fk_danos_reportados_tipo_dano_id` protege los registros históricos.

La instalación y estos casos se verificaron en una instancia aislada de
MariaDB 11.4.14 con las 36 tablas y 42 FK del proyecto. Tras registrar una
renta y su devolución con daño, `sp_rentas_consultar_ejemplar('INV-0001')`
devolvió `DANADA`. Un código inexistente devolvió cero filas. Un código
en blanco y una baja con ID cero se rechazaron con SQLSTATE `45000`.
La baja de un tipo de prueba sin referencias devolvió una fila eliminada y,
al repetirla, cero. La baja del tipo usado en la devolución fue rechazada
con el error `1451` y el daño reportado siguió asociado al tipo original.

El 7 de diciembre de 2026, la prueba en la VM `la-alcaldia-servidor`
confirmó la instalación en `renta_libros_la_alcaldia_prueba`. Los scripts
`INSTALAR.SQL` y `PRUEBA.SQL` se ejecutaron desde la ISO montada en
`/mnt/alcaldia-crud`. La consulta devolvió `INV-0001` con estado `DANADA`.
La baja del tipo de daño de prueba devolvió `filas_antes = 1`,
`filas_eliminadas = 1` y `filas_despues = 0`.

Para repetir la demostración en la VM, adaptar el `USE` del archivo de
instalación a `renta_libros_la_alcaldia_prueba`. La prueba de baja se
ejecuta con la cuenta administrativa en una misma sesión y termina con
`ROLLBACK` para cerrar la transacción de prueba.

```sql
USE renta_libros_la_alcaldia_prueba;
CALL sp_rentas_consultar_ejemplar('INV-0001');

START TRANSACTION;
INSERT INTO tipos_dano (nombre) VALUES (CONCAT('PRUEBA CRUD ', UUID()));
SET @tipo_prueba = LAST_INSERT_ID();
SELECT tipo_dano_id, nombre FROM tipos_dano WHERE tipo_dano_id = @tipo_prueba;
CALL sp_rentas_eliminar_tipo_dano(@tipo_prueba);
SELECT tipo_dano_id, nombre FROM tipos_dano WHERE tipo_dano_id = @tipo_prueba;
ROLLBACK;
```
