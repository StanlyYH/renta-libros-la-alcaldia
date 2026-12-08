# Pruebas de clientes, usuarios y membresías

## Preparación

Usar MariaDB 11.4 y una instalación de prueba vacía. Antes del DDL, registrar `SELECT VERSION(), @@sql_mode, @@time_zone, @@character_set_server, @@collation_server;`. Aplicar la secuencia de [orden de ejecución](../orden_ejecucion.md). La fase de FK necesita que Catálogo haya creado `libros.libro_id INT UNSIGNED`. Las pruebas de este bloque usan los datos de `sql/03_datos/02_clientes_membresias.sql`.

| IDs de prueba | Filas |
|---|---|
| Clientes 1, 2 y 3 | Ana, Luis y Sara. Sara carece de membresía. |
| Municipios y direcciones 1 y 2 | Dirección 1 de Ana en Distrito Central. Dirección 2 de Luis en San Pedro Sula. |
| Planes 1, 2 y 3 | book_basica, book_plus y book_premium. |
| Membresías 1 y 2 | Ana del 1 de enero al 1 de febrero de 2026. Luis del 1 de diciembre de 2025 al 1 de enero de 2026. |
| Usuario 1 y roles 1 y 2 | Elena. Operador y Administrador. |
| Métodos de pago 1 y 2 | Efectivo y Tarjeta. |

## Casos automatizados del bloque

Ejecutar `sql/07_pruebas/02_clientes_membresias.sql` tras instalar el trigger y el procedimiento. Cada columna de control debe devolver `1`. Ejecutar sobre los datos de ejemplo sin modificaciones previas.

| Caso | Resultado esperado |
|---|---|
| Vigencia el 15 de enero de 2026 | Membresía 1 vigente, membresía 2 vencida. |
| Límites y hora local | Inicio incluido, fin excluido. El 1 de febrero a las 02:00 UTC la membresía 1 sigue vigente porque en Honduras aún es 31 de enero. |
| Cliente sin membresía | El cliente 3 existe y puede vincularse al futuro flujo de compra. |
| Titularidad | La dirección 1 corresponde al titular de la membresía 1 y la dirección 2 corresponde a otro cliente. |
| Cambio de rol | `CALL sp_clientes_actualizar_rol(1, 2)` devuelve `filas_actualizadas = 1`. El usuario queda en rol 2 y la bitácora gana una fila con roles 1 y 2, cuenta SQL e instante UTC. |
| Repetición y cambio de nombre | La misma llamada devuelve `0`. Actualizar el nombre conserva la cantidad de entradas de auditoría. |
| Reversión | `ROLLBACK` restaura el usuario y la cantidad de filas de bitácora. |

## Casos negativos individuales

Ejecutar cada sentencia por separado tras la instalación. Los errores esperados son de la restricción indicada.

| Sentencia | Resultado esperado |
|---|---|
| `INSERT INTO membresias (cliente_id, tipo_membresia_id, fecha_inicio, fecha_fin) VALUES (1, 1, '2026-02-01', '2026-02-01');` | CHECK `ck_membresias_fecha_fin`. |
| `INSERT INTO direcciones (cliente_id, municipio_id, detalle) VALUES (1, 4294967295, 'Prueba');` | FK `fk_direcciones_municipio_id`. |
| `CALL sp_clientes_actualizar_rol(1, 4294967295);` | FK `fk_usuarios_rol_id`. El rol y la bitácora conservan su estado. |
| `INSERT INTO comentarios (libro_id, contenido) VALUES (4294967295, 'Prueba');` | FK `fk_comentarios_libro_id` si ese ID no existe en el catálogo de prueba. |

Para probar un comentario válido, usar el ID de un título real de los datos de Catálogo dentro de una transacción y ejecutar `ROLLBACK`.

## Ejecución local

Se ejecutó en MariaDB 11.4.10 para Windows con una base desechable. Antes de aplicar los scripts, el servidor informó modo SQL `STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION`, zona `SYSTEM`, charset `latin1` y collation `latin1_swedish_ci`. La base del proyecto se creó con `utf8mb4_unicode_ci` y los scripts configuraron UTF-8 y UTC en la sesión.

- Se crearon las 12 tablas y sus 12 FK. Para validar la relación externa se usó una tabla de apoyo con la estructura mínima de `libros` y un título de prueba, en la base desechable.
- Los controles de vigencia, límites, fecha local y titularidad devolvieron `1`. Una membresía creada para el día local apareció en la vista.
- El cambio de rol devolvió `1` y creó exactamente una auditoría. Repetirlo devolvió `0` y actualizar el nombre no añadió auditorías. El rollback restauró el rol inicial y dejó la bitácora vacía.
- El período inválido devolvió el error 4025. Las tres FK inválidas devolvieron el error 1452 en las restricciones esperadas. Un comentario con un título existente se insertó y se revirtió correctamente.

## Integración pendiente

En la VM del equipo, la auditoría inicial no devolvió períodos que se
cruzaran. Con `uq_membresias_cliente_vigencia` instalada, un alta directa con
las mismas fechas y otro plan falló con `1062`. Una prueba de alta con
inicio posterior dejó la renta 2 vinculada a la membresía 4 original.
Se revirtió la fila temporal después de la consulta.

`sp_membresias_renovar` rechazó el inicio `2027-01-07` para el cliente 5
con `45000`, porque coincide con el fin anterior. Para el inicio
`2027-01-08` devolvió la membresía nueva 6 y la anterior 4. Se ejecutó
`ROLLBACK` al terminar la prueba. La cuenta operativa de Rentas tiene
permiso para las rutinas de renta y devolución. La renovación se probó con
la cuenta de desarrollo.

La integración con Catálogo y Rentas depende del DDL de esos bloques. Las pruebas de vigencia y titularidad verifican los datos que consumen Rentas y Envíos. Las verificaciones de alta de renta, dirección y cobertura sobre sus tablas se ejecutan cuando estén implementadas.
