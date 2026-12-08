# Diccionario de clientes, usuarios y membresías

Las tablas usan InnoDB, `utf8mb4` y `utf8mb4_unicode_ci`. MariaDB muestra cada PK como `PRIMARY`. Todas las FK usan `ON DELETE RESTRICT` y `ON UPDATE RESTRICT`. Los valores de ejemplo son ficticios.

## `departamentos`

Catálogo de departamentos para agrupar municipios.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| departamentos | `departamento_id` | PK | `INT UNSIGNED` | No | Sin valor por defecto | Identificador de la fila | — | `AUTO_INCREMENT` | 1 |
| departamentos | `nombre` | UQ | `VARCHAR(80)` | No | Sin valor por defecto | Nombre oficial | — | — | Francisco Morazán |

- `uq_departamentos_nombre (nombre)` garantiza unicidad.

## `municipios`

Catálogo de municipios. Un departamento puede tener varios municipios.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| municipios | `municipio_id` | PK | `INT UNSIGNED` | No | Sin valor por defecto | Identificador de la fila | — | `AUTO_INCREMENT` | 1 |
| municipios | `departamento_id` | FK, UQ | `INT UNSIGNED` | No | Sin valor por defecto | Departamento del municipio | `departamentos.departamento_id` | — | 1 |
| municipios | `nombre` | UQ | `VARCHAR(100)` | No | Sin valor por defecto | Nombre dentro del departamento | — | — | Distrito Central |

- `uq_municipios_departamento_id_nombre (departamento_id, nombre)` garantiza unicidad de la combinación.

## `clientes`

Titular de direcciones y membresías. Puede comprar aunque carezca de membresía vigente.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| clientes | `cliente_id` | PK | `INT UNSIGNED` | No | Sin valor por defecto | Identificador de la fila | — | `AUTO_INCREMENT` | 1 |
| clientes | `nombres` | — | `VARCHAR(100)` | No | Sin valor por defecto | Nombres del cliente | — | — | Ana |
| clientes | `apellidos` | — | `VARCHAR(100)` | No | Sin valor por defecto | Apellidos del cliente | — | — | Pineda |
| clientes | `correo` | — | `VARCHAR(254)` | Sí | `NULL` | Correo de contacto cuando se conoce | — | — | ana@example.test |
| clientes | `telefono` | — | `VARCHAR(25)` | Sí | `NULL` | Teléfono de contacto cuando se conoce | — | — | +504 2000-0000 |
| clientes | `activo` | — | `TINYINT(1)` | No | `1` | Disponibilidad administrativa | — | `activo IN (0, 1)` | 1 |

La PK es el único índice definido.

## `direcciones`

Direcciones guardadas. Cada fila pertenece a un solo cliente y a un solo municipio.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| direcciones | `direccion_id` | PK | `INT UNSIGNED` | No | Sin valor por defecto | Identificador de la fila | — | `AUTO_INCREMENT` | 1 |
| direcciones | `cliente_id` | FK | `INT UNSIGNED` | No | Sin valor por defecto | Titular de la dirección | `clientes.cliente_id` | — | 1 |
| direcciones | `municipio_id` | FK | `INT UNSIGNED` | No | Sin valor por defecto | Municipio de destino | `municipios.municipio_id` | — | 1 |
| direcciones | `detalle` | — | `VARCHAR(255)` | No | Sin valor por defecto | Dirección y referencias de entrega | — | — | Barrio Centro, casa 10 |
| direcciones | `activo` | — | `TINYINT(1)` | No | `1` | Disponibilidad administrativa | — | `activo IN (0, 1)` | 1 |

- `idx_direcciones_cliente_id (cliente_id)` permite buscar por `cliente_id`.
- `idx_direcciones_municipio_id (municipio_id)` permite buscar por `municipio_id`.

## `tipos_membresia`

Catálogo de beneficios de los planes de suscripción.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| tipos_membresia | `tipo_membresia_id` | PK | `INT UNSIGNED` | No | Sin valor por defecto | Identificador de la fila | — | `AUTO_INCREMENT` | 1 |
| tipos_membresia | `codigo` | UQ | `VARCHAR(30)` | No | Sin valor por defecto | Código estable del plan | — | `BINARY codigo IN ('book_basica', 'book_plus', 'book_premium')` | book_basica |
| tipos_membresia | `nombre` | — | `VARCHAR(60)` | No | Sin valor por defecto | Nombre comercial | — | — | BookBásica |
| tipos_membresia | `libros_fisicos_mes` | — | `SMALLINT UNSIGNED` | No | Sin valor por defecto | Cupo mensual nominal de libros físicos | — | `libros_fisicos_mes > 0` | 2 |
| tipos_membresia | `biblioteca_digital` | — | `TINYINT(1)` | No | `0` | El plan incluye acceso a la biblioteca digital | — | `biblioteca_digital IN (0, 1)` | 0 |
| tipos_membresia | `lector_digital` | — | `TINYINT(1)` | No | `0` | El plan incluye lector digital | — | `lector_digital IN (0, 1)` | 0 |
| tipos_membresia | `libros_digitales_mes` | — | `SMALLINT UNSIGNED` | Sí | `NULL` | Cupo digital expresado como cantidad mensual cuando se define | — | — | 10 |
| tipos_membresia | `envio_ida` | — | `TINYINT(1)` | No | `0` | El plan incluye envío de ida | — | `envio_ida IN (0, 1)` | 0 |
| tipos_membresia | `envio_vuelta` | — | `TINYINT(1)` | No | `0` | El plan incluye envío de vuelta | — | `envio_vuelta IN (0, 1)` | 0 |

- `uq_tipos_membresia_codigo (codigo)` garantiza unicidad.

## `membresias`

Períodos de suscripción de un cliente a un plan. Un cliente o plan puede aparecer en varios períodos.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| membresias | `membresia_id` | PK | `INT UNSIGNED` | No | Sin valor por defecto | Identificador de la fila | — | `AUTO_INCREMENT` | 1 |
| membresias | `cliente_id` | FK | `INT UNSIGNED` | No | Sin valor por defecto | Titular del período | `clientes.cliente_id` | — | 1 |
| membresias | `tipo_membresia_id` | FK | `INT UNSIGNED` | No | Sin valor por defecto | Plan contratado en el período | `tipos_membresia.tipo_membresia_id` | — | 1 |
| membresias | `fecha_inicio` | — | `DATE` | No | Sin valor por defecto | Primer día de vigencia incluido | — | — | 2026-01-01 |
| membresias | `fecha_fin` | — | `DATE` | No | Sin valor por defecto | Primer día fuera de vigencia | — | `fecha_fin > fecha_inicio` | 2026-02-01 |

- `idx_membresias_cliente_id_fecha_inicio_fecha_fin (cliente_id, fecha_inicio, fecha_fin)` permite buscar por `cliente_id` y ordenar o filtrar por `fecha_inicio` dentro de ese grupo.
- `idx_membresias_tipo_membresia_id (tipo_membresia_id)` permite buscar por `tipo_membresia_id`.

## `roles`

Roles asignables a usuarios.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| roles | `rol_id` | PK | `INT UNSIGNED` | No | Sin valor por defecto | Identificador de la fila | — | `AUTO_INCREMENT` | 1 |
| roles | `codigo` | UQ | `VARCHAR(30)` | No | Sin valor por defecto | Código del rol | — | — | operador |
| roles | `nombre` | — | `VARCHAR(80)` | No | Sin valor por defecto | Nombre visible del rol | — | — | Operador |

- `uq_roles_codigo (codigo)` garantiza unicidad.

## `usuarios`

Cuentas operativas. Cada usuario tiene un rol. La identidad del cliente se administra en su propio catálogo.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| usuarios | `usuario_id` | PK | `INT UNSIGNED` | No | Sin valor por defecto | Identificador de la fila | — | `AUTO_INCREMENT` | 1 |
| usuarios | `rol_id` | FK | `INT UNSIGNED` | No | Sin valor por defecto | Rol asignado | `roles.rol_id` | — | 1 |
| usuarios | `nombre` | — | `VARCHAR(120)` | No | Sin valor por defecto | Nombre visible del usuario | — | — | Elena Soto |
| usuarios | `correo` | UQ | `VARCHAR(254)` | No | Sin valor por defecto | Identificador de acceso | — | — | elena@example.test |
| usuarios | `contrasena_hash` | — | `VARCHAR(255)` | No | Sin valor por defecto | Hash producido por la aplicación | — | — | hash_ficticio_no_utilizable |
| usuarios | `activo` | — | `TINYINT(1)` | No | `1` | Disponibilidad administrativa | — | `activo IN (0, 1)` | 1 |

- `uq_usuarios_correo (correo)` garantiza unicidad.
- `idx_usuarios_rol_id (rol_id)` permite buscar por `rol_id`.

## `bitacora`

Historial de cambios de rol. Cada entrada identifica al usuario modificado y ambos roles.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| bitacora | `bitacora_id` | PK | `INT UNSIGNED` | No | Sin valor por defecto | Identificador de la fila | — | `AUTO_INCREMENT` | 1 |
| bitacora | `usuario_id` | FK | `INT UNSIGNED` | No | Sin valor por defecto | Usuario modificado | `usuarios.usuario_id` | — | 1 |
| bitacora | `rol_anterior_id` | FK | `INT UNSIGNED` | No | Sin valor por defecto | Rol anterior | `roles.rol_id` | — | 1 |
| bitacora | `rol_nuevo_id` | FK | `INT UNSIGNED` | No | Sin valor por defecto | Rol nuevo | `roles.rol_id` | `rol_nuevo_id <> rol_anterior_id` | 2 |
| bitacora | `cuenta_bd` | — | `VARCHAR(512)` | No | Sin valor por defecto | Cuenta de la sesión que ejecutó el cambio | — | — | integracion@localhost |
| bitacora | `registrado_en` | — | `DATETIME` | No | `CURRENT_TIMESTAMP` | Instante UTC del cambio | — | — | 2026-01-10 16:00:00 |

- `idx_bitacora_usuario_id_registrado_en (usuario_id, registrado_en)` permite buscar por `usuario_id` y ordenar o filtrar por `registrado_en` dentro de ese grupo.
- `idx_bitacora_rol_anterior_id (rol_anterior_id)` permite buscar por `rol_anterior_id`.
- `idx_bitacora_rol_nuevo_id (rol_nuevo_id)` permite buscar por `rol_nuevo_id`.

## `comentarios`

Comentarios sobre títulos del catálogo.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| comentarios | `comentario_id` | PK | `INT UNSIGNED` | No | Sin valor por defecto | Identificador de la fila | — | `AUTO_INCREMENT` | 1 |
| comentarios | `libro_id` | FK | `INT UNSIGNED` | No | Sin valor por defecto | Título comentado | `libros.libro_id` | — | ID del libro de prueba |
| comentarios | `cliente_id` | FK | `INT UNSIGNED` | Sí | `NULL` | Cliente autor cuando se identifica | `clientes.cliente_id` | — | 1 |
| comentarios | `contenido` | — | `VARCHAR(1000)` | No | Sin valor por defecto | Texto del comentario | — | — | Excelente lectura |
| comentarios | `registrado_en` | — | `DATETIME` | No | `CURRENT_TIMESTAMP` | Instante UTC de registro | — | — | 2026-01-10 16:00:00 |

- `idx_comentarios_libro_id_registrado_en (libro_id, registrado_en)` permite buscar por `libro_id` y ordenar o filtrar por `registrado_en` dentro de ese grupo.
- `idx_comentarios_cliente_id (cliente_id)` permite buscar por `cliente_id`.

## `incidencias_cliente`

Registro de incidencias de atención de un cliente.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| incidencias_cliente | `incidencia_cliente_id` | PK | `INT UNSIGNED` | No | Sin valor por defecto | Identificador de la fila | — | `AUTO_INCREMENT` | 1 |
| incidencias_cliente | `cliente_id` | FK | `INT UNSIGNED` | No | Sin valor por defecto | Cliente al que concierne | `clientes.cliente_id` | — | 1 |
| incidencias_cliente | `descripcion` | — | `VARCHAR(1000)` | No | Sin valor por defecto | Descripción de la incidencia | — | — | Solicitó corregir su teléfono |
| incidencias_cliente | `registrado_en` | — | `DATETIME` | No | `CURRENT_TIMESTAMP` | Instante UTC de registro | — | — | 2026-01-10 16:00:00 |

- `idx_incidencias_cliente_cliente_id_registrado_en (cliente_id, registrado_en)` permite buscar por `cliente_id` y ordenar o filtrar por `registrado_en` dentro de ese grupo.

## `metodos_pago`

Catálogo de métodos disponibles para registrar pagos.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| metodos_pago | `metodo_pago_id` | PK | `INT UNSIGNED` | No | Sin valor por defecto | Identificador de la fila | — | `AUTO_INCREMENT` | 1 |
| metodos_pago | `codigo` | UQ | `VARCHAR(30)` | No | Sin valor por defecto | Código del método | — | — | efectivo |
| metodos_pago | `nombre` | — | `VARCHAR(80)` | No | Sin valor por defecto | Nombre visible | — | — | Efectivo |
| metodos_pago | `activo` | — | `TINYINT(1)` | No | `1` | Disponibilidad administrativa | — | `activo IN (0, 1)` | 1 |

- `uq_metodos_pago_codigo (codigo)` garantiza unicidad.

## Reglas de integración

- La clave de municipios es única por departamento. El índice de esa combinación también cubre su FK.
- El período de membresía incluye `fecha_inicio` y excluye `fecha_fin`. Ver la [especificación](../especificaciones/02_clientes_membresias.md) para las decisiones abiertas y la fecha local de Honduras.
- `libros_digitales_mes = NULL` indica que el catálogo carece de una cantidad definida para ese plan. El campo de biblioteca digital identifica el acceso.
- `comentarios.libro_id` requiere `libros.libro_id` del bloque Catálogo. Las FK de rentas, reservas, tarifas, pagos y envíos hacia este bloque las declara Stanly.
- La aplicación proporciona el hash de la contraseña. El trigger de auditoría registra el cambio real de rol y la cuenta de la conexión SQL. Si varias personas comparten la misma conexión lógica, ese dato identifica la cuenta técnica.
