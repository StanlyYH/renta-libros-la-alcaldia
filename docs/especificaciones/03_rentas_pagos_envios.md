# Especificación: rentas_pagos_envios

Responsable: Stanly. Estado: DDL preparado para las 12 tablas. Ejecución e integración pendientes.

El diccionario del bloque detalla columnas, restricciones e índices. Las relaciones se cotejaron con los contratos publicados de Catálogo y Clientes.
## Diseño de rentas, pagos y envíos

### rentas

Registra los datos generales de una operación de renta.

| Columna | Tipo | Regla |
|---|---|---|
| renta_id | INT UNSIGNED | NOT NULL. PK. AUTO_INCREMENT. Identificador de la renta |
| membresia_id | INT UNSIGNED | NOT NULL. FK a membresias.membresia_id. Membresía utilizada en la operación |
| usuario_id | INT UNSIGNED | NOT NULL. FK a usuarios.usuario_id. Usuario que registra la renta |
| fecha_renta | DATETIME | NOT NULL. Instante de registro en UTC |
| activo | TINYINT(1) | NOT NULL. DEFAULT 1. Indica si el registro está activo |
| fecha_limite_devolucion | DATE | NOT NULL. Último día de devolución según el calendario de Honduras |

Cada renta requiere una membresía vigente al momento de registrarse.
La FK `rentas.membresia_id` referencia `membresias.membresia_id`.
De esa membresía se obtienen `cliente_id` y `tipo_membresia_id`.
El plan identifica el cupo de renta y los tramos de envío incluidos.
Una membresía puede quedar vinculada a varias rentas a lo largo de
su vigencia. El cupo cuenta cada ejemplar físico de las rentas activas
por período mensual anclado en fecha_inicio. La devolución no repone
el cupo; fecha_fin excluye el último día de uso.

### detalle_renta

Registra cada ejemplar físico incluido en una renta.

| Columna | Tipo | Regla |
|---|---|---|
| detalle_renta_id | INT UNSIGNED | NOT NULL. PK. AUTO_INCREMENT. Identificador del detalle |
| renta_id | INT UNSIGNED | NOT NULL. FK a rentas.renta_id. Renta a la que pertenece el detalle |
| copia_id | INT UNSIGNED | NOT NULL. FK a copias_libro.copia_id. Ejemplar físico entregado |
| precio_aplicado | DECIMAL(10,2) | NOT NULL. Precio de renta cobrado por el ejemplar en HNL |

Una renta confirmada tiene uno o más detalles. Cada detalle pertenece
a una sola renta y corresponde a un ejemplar físico. El mismo ejemplar
puede aparecer en distintas rentas a lo largo del tiempo.

`UNIQUE (renta_id, copia_id)` impide repetir el mismo ejemplar dentro
de una renta.

El importe por ejemplar es el precio de renta de su libro vigente
en la fecha local de la operación, consultado en `historial_precios`.
El mismo precio de renta aplica a los tres planes.

### devoluciones

Registra cuándo regresó cada ejemplar de una renta.

| Columna | Tipo | Regla |
|---|---|---|
| devolucion_id | INT UNSIGNED | NOT NULL. PK. AUTO_INCREMENT. Identificador de la devolución |
| detalle_renta_id | INT UNSIGNED | NOT NULL. FK a detalle_renta.detalle_renta_id. UNIQUE. Detalle que se devuelve |
| fecha_devolucion | DATETIME | NOT NULL. Instante de recepción en UTC |

Cada detalle puede tener cero o una devolución. Una renta está
devuelta parcialmente cuando algunos de sus detalles tienen
devolución y otros siguen pendientes. La operación
`sp_devoluciones_registrar` guarda la devolución y cambia la copia a
DISPONIBLE o DANADA si se registra un tipo de daño; ambos cambios
se confirman en la misma transacción. El regreso anticipado no
repone el cupo mensual ya consumido.

### tipos_dano

Catálogo de daños, por ejemplo, portada rota o páginas faltantes.

| Columna | Tipo | Regla |
|---|---|---|
| tipo_dano_id | INT UNSIGNED | NOT NULL. PK. AUTO_INCREMENT. Identificador del tipo de daño |
| nombre | VARCHAR(80) | NOT NULL. UNIQUE. Nombre del tipo de daño |

### danos_reportados

Registra los daños observados al recibir un ejemplar. Una devolución
puede tener varios daños reportados.

| Columna | Tipo | Regla |
|---|---|---|
| dano_reportado_id | INT UNSIGNED | NOT NULL. PK. AUTO_INCREMENT. Identificador del daño reportado |
| devolucion_id | INT UNSIGNED | NOT NULL. FK a devoluciones.devolucion_id. Devolución en la que se observa el daño |
| tipo_dano_id | INT UNSIGNED | NOT NULL. FK a tipos_dano.tipo_dano_id. Clase del daño observado |
| observacion | VARCHAR(255) | NULL. DEFAULT NULL. Descripción adicional del daño |

### multas

Registra el monto aplicado por un atraso o por un daño.

| Columna | Tipo | Regla |
|---|---|---|
| multa_id | INT UNSIGNED | NOT NULL. PK. AUTO_INCREMENT. Identificador de la multa |
| detalle_renta_id | INT UNSIGNED | NULL. FK a detalle_renta.detalle_renta_id. DEFAULT NULL. Detalle al que se aplica una multa por atraso |
| dano_reportado_id | INT UNSIGNED | NULL. FK a danos_reportados.dano_reportado_id. DEFAULT NULL. Daño que origina la multa |
| monto | DECIMAL(10,2) | NOT NULL. Monto de la multa en HNL |
| activo | TINYINT(1) | NOT NULL. DEFAULT 1. Indica si el registro está activo |

Cada multa debe tener exactamente uno de sus dos vínculos informado.

### pagos

Registra cada abono recibido para una renta. Una renta puede tener
cero o varios pagos y cada pago pertenece a una sola renta. La cuota
mensual de suscripción se cobra por separado.

| Columna | Tipo | Regla |
|---|---|---|
| pago_id | INT UNSIGNED | NOT NULL. PK. AUTO_INCREMENT. Identificador del pago |
| renta_id | INT UNSIGNED | NOT NULL. FK a rentas.renta_id. Renta a la que se abona |
| metodo_pago_id | INT UNSIGNED | NOT NULL. FK a metodos_pago.metodo_pago_id. Método utilizado |
| fecha_pago | DATETIME | NOT NULL. Instante de recepción del abono en UTC |
| monto | DECIMAL(10,2) | NOT NULL. Monto recibido en HNL |
| activo | TINYINT(1) | NOT NULL. DEFAULT 1. Indica si el registro está activo |

**Saldo pendiente** = subtotal de libros + multas activas
+ cargos de envíos activos y no cancelados − pagos activos.

- El subtotal de libros es la suma de `detalle_renta.precio_aplicado`.
- Solo se incluyen las multas y los pagos con `activo = 1`.
- Los cargos de envío se toman de `envios.cargo_aplicado` cuando
  `activo = 1` y `estado <> 'CANCELADO'`.

Cada importe se suma por separado para la misma renta antes de combinar
los resultados. Así se evita contar montos varias veces al unir las
tablas. Si no hay registros para alguno de los componentes, su suma
se considera cero.

### tarifas

Registra la cuota mensual de suscripción por tipo de membresía y
fecha de inicio de vigencia. Los tres planes son `book_basica`,
`book_plus` y `book_premium`.

| Columna | Tipo | Regla |
|---|---|---|
| tarifa_id | INT UNSIGNED | NOT NULL. PK. AUTO_INCREMENT. Identificador de la tarifa |
| tipo_membresia_id | INT UNSIGNED | NOT NULL. FK a tipos_membresia.tipo_membresia_id. Plan al que corresponde la cuota |
| importe | DECIMAL(10,2) | NOT NULL. Cuota mensual de suscripción en HNL |
| vigente_desde | DATE | NOT NULL. Primer día de vigencia según el calendario de Honduras |
| activo | TINYINT(1) | NOT NULL. DEFAULT 1. Indica si el registro está activo |

`UNIQUE (tipo_membresia_id, vigente_desde)`.

Para consultar la cuota vigente de un plan en una fecha local de
Honduras, se selecciona su tarifa activa con la fecha de inicio más
reciente que sea igual o anterior a esa fecha. Cada cambio de cuota
se registra con una nueva vigencia.

### reservas

Registra la solicitud de un cliente para rentar un título del catálogo.
Al atenderla, la copia física que se entrega se registra en detalle_renta.

| Columna | Tipo | Regla |
|---|---|---|
| reserva_id | INT UNSIGNED | NOT NULL. PK. AUTO_INCREMENT. Identificador de la reserva |
| cliente_id | INT UNSIGNED | NOT NULL. FK a clientes.cliente_id. Cliente que solicita la reserva |
| libro_id | INT UNSIGNED | NOT NULL. FK a libros.libro_id. Título reservado |
| fecha_reserva | DATETIME | NOT NULL. Instante de solicitud en UTC |
| fecha_vencimiento | DATETIME | NULL. DEFAULT NULL. Límite de la reserva en UTC, cuando se establezca |
| estado | VARCHAR(12) | NOT NULL. DEFAULT 'PENDIENTE'. Estado de la solicitud |

Un cliente puede hacer varias reservas y un título puede recibir
reservas de varios clientes.

### empresas_envio

Catálogo de empresas que realizan entregas y recolecciones.

| Columna | Tipo | Regla |
|---|---|---|
| empresa_envio_id | INT UNSIGNED | NOT NULL. PK. AUTO_INCREMENT. Identificador de la empresa |
| nombre | VARCHAR(100) | NOT NULL. UNIQUE. Nombre de la empresa |
| activo | TINYINT(1) | NOT NULL. DEFAULT 1. Indica si el registro está activo |

### zonas_cobertura

Identifica los municipios atendidos por cada empresa de envío.

| Columna | Tipo | Regla |
|---|---|---|
| zona_cobertura_id | INT UNSIGNED | NOT NULL. PK. AUTO_INCREMENT. Identificador de la cobertura |
| empresa_envio_id | INT UNSIGNED | NOT NULL. FK a empresas_envio.empresa_envio_id. Empresa que presta el servicio |
| municipio_id | INT UNSIGNED | NOT NULL. FK a municipios.municipio_id. Municipio atendido |
| activo | TINYINT(1) | NOT NULL. DEFAULT 1. Indica si el registro está activo |

UNIQUE (empresa_envio_id, municipio_id). Una empresa puede cubrir
varios municipios y un municipio puede tener varias empresas.

### envios

Registra cada entrega o recolección asociada a una renta. Una renta
puede tener cero o varios envíos.

| Columna | Tipo | Regla |
|---|---|---|
| envio_id | INT UNSIGNED | NOT NULL. PK. AUTO_INCREMENT. Identificador del envío |
| renta_id | INT UNSIGNED | NOT NULL. FK a rentas.renta_id. Renta atendida |
| direccion_id | INT UNSIGNED | NOT NULL. FK a direcciones.direccion_id. Dirección guardada del cliente |
| zona_cobertura_id | INT UNSIGNED | NOT NULL. FK a zonas_cobertura.zona_cobertura_id. Empresa y municipio de cobertura |
| tipo_envio | VARCHAR(12) | NOT NULL. Tipo de traslado |
| fecha_registro | DATETIME | NOT NULL. Instante de registro en UTC |
| estado | VARCHAR(14) | NOT NULL. DEFAULT 'PENDIENTE'. Estado del traslado |
| cargo_aplicado | DECIMAL(10,2) | NOT NULL. Cargo al cliente en HNL, conservado para esa operación |
| activo | TINYINT(1) | NOT NULL. DEFAULT 1. Indica si el registro está activo |

Al registrar un envío, se debe verificar que la dirección pertenece
al titular de la membresía vinculada a la renta y que el municipio
de la dirección coincide con el de la zona de cobertura activa. La
empresa se obtiene de la zona de cobertura.

#### Reglas de cobro y dirección

- Los tramos se determinan con el plan de la membresía vinculada a
  la renta, según el [acuerdo del equipo](../acuerdos.md#membresías-y-precios-de-renta).
  BookPlus incluye la entrega y BookPremium incluye la entrega y la
  recolección. Cada tramo incluido se registra con cargo cero.
- Para tramos adicionales, queda por confirmar si se ofrecerán con
  cargo y si se aplica el 25 % propuesto sobre el subtotal de los
  libros de la renta.
- El monto calculado se guarda en envios.cargo_aplicado, redondeado
  a dos decimales, para conservar lo que se cobró en esa operación.
- El cliente puede reutilizar una dirección guardada. El envío
  registra su `direccion_id`.

### Pendientes de acordar

- **Membresías:** la decisión está en docs/acuerdos.md. Falta impedir
  vigencias superpuestas en altas y cambios directos, y probar que una
  renovación anticipada conserva el historial de rentas anterior.
- **Plazos y devoluciones:** validar un plazo común por renta y definir
  qué estados se guardarán para las devoluciones parciales y completas.
- **Reservas y multas:** definir cuándo vence una reserva, cómo se
  prioriza y cómo se cobran atrasos, daños o ejemplares no devueltos.
- **Envíos adicionales:** decidir si se cobran, cómo se calcula el
  importe y si corresponde por renta o por traslado.
- **Direcciones:** decidir cómo se conservará la dirección original
  de un envío si el cliente modifica la dirección guardada.
- **Pagos:** definir cómo manejar abonos que excedan el saldo y anulaciones.

## Reglas de operación por implementar

El DDL establece tipos, claves, nulabilidad, índices y CHECK de fila.
La operación de renta deberá comprobar la membresía vigente en la fecha
local de Honduras, la disponibilidad de las copias y el precio vigente
de cada libro. El registro de una renta confirmada incluirá su cabecera
y sus detalles de forma atómica.

La operación de envío comprobará titularidad de la dirección, cobertura
activa y tramos incluidos en el plan. Procedimientos y triggers aplicarán
los cambios de disponibilidad y las reglas acordadas de cada operación.
