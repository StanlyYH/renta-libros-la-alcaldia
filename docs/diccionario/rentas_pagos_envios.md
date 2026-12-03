# Diccionario de rentas, pagos y envíos

Responsable: Stanly. DDL preparado para 12 tablas. Ejecución e integración pendientes de comprobar en la VM.

Todas las tablas usan InnoDB, utf8mb4 y utf8mb4_unicode_ci.
Los importes se expresan en HNL. Los instantes DATETIME se registran en UTC y las fechas DATE corresponden al calendario local de Honduras.
Cada PK es INT UNSIGNED NOT NULL AUTO_INCREMENT y aparece como PRIMARY en MariaDB. Sus índices permiten identificar filas y sirven como destinos de las FK.

## rentas

Registra la cabecera de una renta vinculada a una membresía y al usuario que la atiende.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| rentas | renta_id | PK | INT UNSIGNED | No | Sin valor por defecto | Identificador de la renta | — | AUTO_INCREMENT | 1 |
| rentas | membresia_id | FK | INT UNSIGNED | No | Sin valor por defecto | Membresía utilizada en la operación | membresias.membresia_id | — | 1 |
| rentas | usuario_id | FK | INT UNSIGNED | No | Sin valor por defecto | Usuario que registra la renta | usuarios.usuario_id | — | 1 |
| rentas | fecha_renta | — | DATETIME | No | Sin valor por defecto | Instante de registro en UTC | — | — | 2026-12-03 15:00:00 |
| rentas | activo | — | TINYINT(1) | No | 1 | Indica si el registro está activo | — | ck_rentas_activo | 1 |
| rentas | fecha_limite_devolucion | — | DATE | No | Sin valor por defecto | Último día de devolución según el calendario de Honduras | — | — | 2026-12-10 |

Cada renta pertenece a una membresía y a un usuario. Una membresía o usuario puede tener varias rentas. El cliente se obtiene de la membresía.

Reglas de fila.

- `ck_rentas_activo`. La bandera activo admite 0 y 1.

Índices adicionales y su justificación.

- `idx_rentas_membresia_id` sobre `(membresia_id)`. Permite consultar las rentas de una membresía y soporta su FK.
- `idx_rentas_usuario_id` sobre `(usuario_id)`. Permite consultar las rentas registradas por un usuario y soporta su FK.

## detalle_renta

Identifica cada ejemplar incluido y conserva su precio aplicado.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| detalle_renta | detalle_renta_id | PK | INT UNSIGNED | No | Sin valor por defecto | Identificador del detalle | — | AUTO_INCREMENT | 1 |
| detalle_renta | renta_id | FK/UQ | INT UNSIGNED | No | Sin valor por defecto | Renta a la que pertenece el detalle | rentas.renta_id | uq_detalle_renta_renta_id_copia_id | 1 |
| detalle_renta | copia_id | FK/UQ | INT UNSIGNED | No | Sin valor por defecto | Ejemplar físico entregado | copias_libro.copia_id | uq_detalle_renta_renta_id_copia_id | 1 |
| detalle_renta | precio_aplicado | — | DECIMAL(10,2) | No | Sin valor por defecto | Precio de renta cobrado por el ejemplar en HNL | — | ck_detalle_renta_precio_aplicado | 40.00 |

Una renta confirmada requiere uno o más detalles. Cada detalle referencia una sola copia. La misma copia puede aparecer en otras rentas históricas.

Reglas de fila.

- `ck_detalle_renta_precio_aplicado`. El precio aplicado admite cero y valores positivos.

Índices adicionales y su justificación.

- `uq_detalle_renta_renta_id_copia_id` sobre `(renta_id, copia_id)`. Impide repetir una copia dentro de la misma renta y soporta la FK de renta_id mediante el prefijo del índice.
- `idx_detalle_renta_copia_id` sobre `(copia_id)`. Permite consultar el historial de rentas de un ejemplar y soporta su FK.

## devoluciones

Registra la recepción de un ejemplar incluido en una renta.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| devoluciones | devolucion_id | PK | INT UNSIGNED | No | Sin valor por defecto | Identificador de la devolución | — | AUTO_INCREMENT | 1 |
| devoluciones | detalle_renta_id | FK/UQ | INT UNSIGNED | No | Sin valor por defecto | Detalle que se devuelve | detalle_renta.detalle_renta_id | uq_devoluciones_detalle_renta_id | 1 |
| devoluciones | fecha_devolucion | — | DATETIME | No | Sin valor por defecto | Instante de recepción en UTC | — | — | 2026-12-09 17:30:00 |

Cada detalle puede tener cero o una devolución. Cada devolución corresponde a un detalle.

Índices adicionales y su justificación.

- `uq_devoluciones_detalle_renta_id` sobre `(detalle_renta_id)`. Permite como máximo una devolución por detalle y soporta su FK.

## tipos_dano

Catálogo de los daños que se pueden reportar al recibir una copia.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| tipos_dano | tipo_dano_id | PK | INT UNSIGNED | No | Sin valor por defecto | Identificador del tipo de daño | — | AUTO_INCREMENT | 1 |
| tipos_dano | nombre | UQ | VARCHAR(80) | No | Sin valor por defecto | Nombre del tipo de daño | — | uq_tipos_dano_nombre | Portada rota |

Un tipo de daño puede aparecer en varios daños reportados.

Índices adicionales y su justificación.

- `uq_tipos_dano_nombre` sobre `(nombre)`. Evita repetir nombres de tipos de daño y permite buscarlos por nombre.

## danos_reportados

Registra cada daño observado en una devolución.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| danos_reportados | dano_reportado_id | PK | INT UNSIGNED | No | Sin valor por defecto | Identificador del daño reportado | — | AUTO_INCREMENT | 1 |
| danos_reportados | devolucion_id | FK | INT UNSIGNED | No | Sin valor por defecto | Devolución en la que se observa el daño | devoluciones.devolucion_id | — | 1 |
| danos_reportados | tipo_dano_id | FK | INT UNSIGNED | No | Sin valor por defecto | Clase del daño observado | tipos_dano.tipo_dano_id | — | 1 |
| danos_reportados | observacion | — | VARCHAR(255) | Sí | NULL | Descripción adicional del daño | — | — | Esquina de la portada doblada |

Una devolución puede tener varios daños. Cada reporte pertenece a una devolución y a un tipo de daño.

Índices adicionales y su justificación.

- `idx_danos_reportados_devolucion_id` sobre `(devolucion_id)`. Permite consultar los daños de una devolución y soporta su FK.
- `idx_danos_reportados_tipo_dano_id` sobre `(tipo_dano_id)`. Permite consultar los reportes de un tipo de daño y soporta su FK.

## multas

Registra un importe por atraso o daño, asociado a su origen.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| multas | multa_id | PK | INT UNSIGNED | No | Sin valor por defecto | Identificador de la multa | — | AUTO_INCREMENT | 1 |
| multas | detalle_renta_id | FK | INT UNSIGNED | Sí | NULL | Detalle al que se aplica una multa por atraso | detalle_renta.detalle_renta_id | ck_multas_origen | NULL |
| multas | dano_reportado_id | FK | INT UNSIGNED | Sí | NULL | Daño que origina la multa | danos_reportados.dano_reportado_id | ck_multas_origen | NULL |
| multas | monto | — | DECIMAL(10,2) | No | Sin valor por defecto | Monto de la multa en HNL | — | ck_multas_monto | 20.00 |
| multas | activo | — | TINYINT(1) | No | 1 | Indica si el registro está activo | — | ck_multas_activo | 1 |

Cada multa corresponde a un detalle por atraso o a un daño reportado. El origen permite obtener la renta mediante las relaciones del bloque.

Reglas de fila.

- `ck_multas_origen`. Cada multa identifica exactamente uno de los dos orígenes.
- `ck_multas_monto`. El monto de la multa debe ser positivo.
- `ck_multas_activo`. La bandera activo admite 0 y 1.

Índices adicionales y su justificación.

- `idx_multas_detalle_renta_id` sobre `(detalle_renta_id)`. Permite consultar las multas de atraso de un detalle y soporta su FK.
- `idx_multas_dano_reportado_id` sobre `(dano_reportado_id)`. Permite consultar las multas de un daño reportado y soporta su FK.

## pagos

Registra cada abono recibido para una renta.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| pagos | pago_id | PK | INT UNSIGNED | No | Sin valor por defecto | Identificador del pago | — | AUTO_INCREMENT | 1 |
| pagos | renta_id | FK | INT UNSIGNED | No | Sin valor por defecto | Renta a la que se abona | rentas.renta_id | — | 1 |
| pagos | metodo_pago_id | FK | INT UNSIGNED | No | Sin valor por defecto | Método utilizado | metodos_pago.metodo_pago_id | — | 1 |
| pagos | fecha_pago | — | DATETIME | No | Sin valor por defecto | Instante de recepción del abono en UTC | — | — | 2026-12-03 15:05:00 |
| pagos | monto | — | DECIMAL(10,2) | No | Sin valor por defecto | Monto recibido en HNL | — | ck_pagos_monto | 40.00 |
| pagos | activo | — | TINYINT(1) | No | 1 | Indica si el registro está activo | — | ck_pagos_activo | 1 |

Una renta puede tener varios pagos. Cada pago pertenece a una renta y utiliza un método de pago. La suscripción mensual se cobra por separado.

Reglas de fila.

- `ck_pagos_monto`. Cada abono tiene un monto positivo.
- `ck_pagos_activo`. La bandera activo admite 0 y 1.

Índices adicionales y su justificación.

- `idx_pagos_renta_id` sobre `(renta_id)`. Permite consultar y sumar los pagos de una renta y soporta su FK.
- `idx_pagos_metodo_pago_id` sobre `(metodo_pago_id)`. Permite consultar los pagos por método y soporta su FK.

## tarifas

Conserva las cuotas mensuales de suscripción por plan y vigencia.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| tarifas | tarifa_id | PK | INT UNSIGNED | No | Sin valor por defecto | Identificador de la tarifa | — | AUTO_INCREMENT | 1 |
| tarifas | tipo_membresia_id | FK/UQ | INT UNSIGNED | No | Sin valor por defecto | Plan al que corresponde la cuota | tipos_membresia.tipo_membresia_id | uq_tarifas_tipo_membresia_id_vigente_desde | 1 |
| tarifas | importe | — | DECIMAL(10,2) | No | Sin valor por defecto | Cuota mensual de suscripción en HNL | — | ck_tarifas_importe | 300.00 |
| tarifas | vigente_desde | UQ | DATE | No | Sin valor por defecto | Primer día de vigencia según el calendario de Honduras | — | uq_tarifas_tipo_membresia_id_vigente_desde | 2026-12-01 |
| tarifas | activo | — | TINYINT(1) | No | 1 | Indica si el registro está activo | — | ck_tarifas_activo | 1 |

Cada plan puede tener varias tarifas históricas. Cada tarifa corresponde a un plan.

Reglas de fila.

- `ck_tarifas_importe`. El importe admite cero y valores positivos.
- `ck_tarifas_activo`. La bandera activo admite 0 y 1.

Índices adicionales y su justificación.

- `uq_tarifas_tipo_membresia_id_vigente_desde` sobre `(tipo_membresia_id, vigente_desde)`. Evita dos cuotas del mismo plan con igual fecha de inicio, facilita buscar la última tarifa aplicable y soporta la FK del plan.

## reservas

Registra la solicitud de un cliente para rentar un título.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| reservas | reserva_id | PK | INT UNSIGNED | No | Sin valor por defecto | Identificador de la reserva | — | AUTO_INCREMENT | 1 |
| reservas | cliente_id | FK | INT UNSIGNED | No | Sin valor por defecto | Cliente que solicita la reserva | clientes.cliente_id | — | 1 |
| reservas | libro_id | FK | INT UNSIGNED | No | Sin valor por defecto | Título reservado | libros.libro_id | — | 1 |
| reservas | fecha_reserva | — | DATETIME | No | Sin valor por defecto | Instante de solicitud en UTC | — | — | 2026-12-03 14:00:00 |
| reservas | fecha_vencimiento | — | DATETIME | Sí | NULL | Límite de la reserva en UTC, cuando se establezca | — | — | 2026-12-04 14:00:00 |
| reservas | estado | — | VARCHAR(12) | No | 'PENDIENTE' | Estado de la solicitud | — | ck_reservas_estado | PENDIENTE |

Un cliente puede reservar varios títulos y cada título puede tener solicitudes de varios clientes.

Reglas de fila.

- `ck_reservas_estado`. Admite los cuatro estados documentados de reserva.

Índices adicionales y su justificación.

- `idx_reservas_cliente_id` sobre `(cliente_id)`. Permite consultar las reservas de un cliente y soporta su FK.
- `idx_reservas_libro_id` sobre `(libro_id)`. Permite consultar las solicitudes de un título y soporta su FK.

## empresas_envio

Catálogo de empresas de entrega y recolección.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| empresas_envio | empresa_envio_id | PK | INT UNSIGNED | No | Sin valor por defecto | Identificador de la empresa | — | AUTO_INCREMENT | 1 |
| empresas_envio | nombre | UQ | VARCHAR(100) | No | Sin valor por defecto | Nombre de la empresa | — | uq_empresas_envio_nombre | Mensajería Copán |
| empresas_envio | activo | — | TINYINT(1) | No | 1 | Indica si el registro está activo | — | ck_empresas_envio_activo | 1 |

Una empresa puede tener varias zonas de cobertura.

Reglas de fila.

- `ck_empresas_envio_activo`. La bandera activo admite 0 y 1.

Índices adicionales y su justificación.

- `uq_empresas_envio_nombre` sobre `(nombre)`. Evita repetir nombres de empresa y permite buscarlos por nombre.

## zonas_cobertura

Identifica los municipios que atiende cada empresa de envío.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| zonas_cobertura | zona_cobertura_id | PK | INT UNSIGNED | No | Sin valor por defecto | Identificador de la cobertura | — | AUTO_INCREMENT | 1 |
| zonas_cobertura | empresa_envio_id | FK/UQ | INT UNSIGNED | No | Sin valor por defecto | Empresa que presta el servicio | empresas_envio.empresa_envio_id | uq_zonas_cobertura_empresa_envio_id_municipio_id | 1 |
| zonas_cobertura | municipio_id | FK/UQ | INT UNSIGNED | No | Sin valor por defecto | Municipio atendido | municipios.municipio_id | uq_zonas_cobertura_empresa_envio_id_municipio_id | 1 |
| zonas_cobertura | activo | — | TINYINT(1) | No | 1 | Indica si el registro está activo | — | ck_zonas_cobertura_activo | 1 |

Una empresa cubre varios municipios y un municipio puede tener varias empresas.

Reglas de fila.

- `ck_zonas_cobertura_activo`. La bandera activo admite 0 y 1.

Índices adicionales y su justificación.

- `uq_zonas_cobertura_empresa_envio_id_municipio_id` sobre `(empresa_envio_id, municipio_id)`. Evita repetir la cobertura de una empresa en el mismo municipio y soporta la FK de empresa_envio_id.
- `idx_zonas_cobertura_municipio_id` sobre `(municipio_id)`. Permite buscar las empresas que cubren un municipio y soporta su FK.

## envios

Registra cada entrega o recolección asociada a una renta.

| Tabla | Columna | PK/FK/UQ | Tipo completo | NULL | DEFAULT | Descripción | Referencia | Restricciones | Ejemplo ficticio |
|---|---|---|---|---|---|---|---|---|---|
| envios | envio_id | PK | INT UNSIGNED | No | Sin valor por defecto | Identificador del envío | — | AUTO_INCREMENT | 1 |
| envios | renta_id | FK | INT UNSIGNED | No | Sin valor por defecto | Renta atendida | rentas.renta_id | — | 1 |
| envios | direccion_id | FK | INT UNSIGNED | No | Sin valor por defecto | Dirección guardada del cliente | direcciones.direccion_id | — | 1 |
| envios | zona_cobertura_id | FK | INT UNSIGNED | No | Sin valor por defecto | Empresa y municipio de cobertura | zonas_cobertura.zona_cobertura_id | — | 1 |
| envios | tipo_envio | — | VARCHAR(12) | No | Sin valor por defecto | Tipo de traslado | — | ck_envios_tipo_envio | ENTREGA |
| envios | fecha_registro | — | DATETIME | No | Sin valor por defecto | Instante de registro en UTC | — | — | 2026-12-03 15:10:00 |
| envios | estado | — | VARCHAR(14) | No | 'PENDIENTE' | Estado del traslado | — | ck_envios_estado | PENDIENTE |
| envios | cargo_aplicado | — | DECIMAL(10,2) | No | Sin valor por defecto | Cargo al cliente en HNL, conservado para esa operación | — | ck_envios_cargo_aplicado | 0.00 |
| envios | activo | — | TINYINT(1) | No | 1 | Indica si el registro está activo | — | ck_envios_activo | 1 |

Una renta puede tener varios envíos. Cada envío utiliza una dirección y una zona de cobertura.

Reglas de fila.

- `ck_envios_tipo_envio`. Admite entrega y recolección.
- `ck_envios_estado`. Admite los cuatro estados documentados de envío.
- `ck_envios_cargo_aplicado`. El cargo admite cero y valores positivos.
- `ck_envios_activo`. La bandera activo admite 0 y 1.

Índices adicionales y su justificación.

- `idx_envios_renta_id` sobre `(renta_id)`. Permite consultar y sumar los cargos de envío de una renta y soporta su FK.
- `idx_envios_direccion_id` sobre `(direccion_id)`. Permite consultar los envíos a una dirección y soporta su FK.
- `idx_envios_zona_cobertura_id` sobre `(zona_cobertura_id)`. Permite consultar los envíos atendidos por una cobertura y soporta su FK.

## Dependencias y reglas de operación

Las 19 FK se crean en `sql/02_relaciones/03_rentas_pagos_envios.sql` y usan ON DELETE RESTRICT y ON UPDATE RESTRICT.

Las relaciones externas requieren `membresias`, `usuarios`, `copias_libro`, `metodos_pago`, `tipos_membresia`, `clientes`, `libros`, `municipios` y `direcciones`.

La operación de registro de renta deberá comprobar la vigencia de la membresía, el cupo acordado, la disponibilidad de cada copia y el precio aplicable. La confirmación de una renta deberá guardar su cabecera y al menos un detalle de forma atómica.
El envío deberá comprobar titularidad de la dirección, cobertura activa y beneficio del plan. Los cambios de disponibilidad, los cobros y las transiciones de estado se verifican al implementar procedimientos y triggers.
