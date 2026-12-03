# Especificación: rentas_pagos_envios

Responsable: stanly. Estado: borrador para revision del equipo.

Para cada tabla: propósito, columnas, PK, FK, NULL, DEFAULT, UQ/CHECK, índices, cardinalidad, ejemplo y dependencias. Marcar preguntas abiertas. No iniciar DDL definitivo hasta revisar las interfaces del acuerdo común.
## Borrador de diseño: rentas y detalle_renta

### rentas

Registra los datos generales de una operación de renta.

| Columna | Tipo | Regla propuesta |
|---|---|---|
| renta_id | INT UNSIGNED | PK, AUTO_INCREMENT |
| membresia_id | INT UNSIGNED | NOT NULL, FK a membresias.membresia_id. Identifica la membresía utilizada |
| usuario_id | INT UNSIGNED | FK a usuarios.usuario_id |
| fecha_renta | DATETIME | Fecha y hora de la operación en UTC |
| activo | TINYINT(1) | DEFAULT 1. Permite desactivar el registro conservando el historial |
| fecha_limite_devolucion | DATE | NOT NULL. Último día para devolver las copias, según la fecha local de Honduras |

Cada renta requiere una membresía vigente al momento de registrarse.
La FK `rentas.membresia_id` referencia `membresias.membresia_id`.
De esa membresía se obtienen `cliente_id` y `tipo_membresia_id`.
El plan identifica el cupo de renta y los tramos de envío incluidos.
Una membresía puede quedar vinculada a varias rentas a lo largo de
su vigencia.

### detalle_renta

Registra cada ejemplar físico incluido en una renta.

| Columna | Tipo | Regla propuesta |
|---|---|---|
| detalle_renta_id | INT UNSIGNED | PK, AUTO_INCREMENT |
| renta_id | INT UNSIGNED | FK a rentas.renta_id |
| copia_id | INT UNSIGNED | FK a copias_libro.copia_id |
| precio_aplicado | DECIMAL(10,2) | Importe cobrado en HNL por esa copia, mayor o igual a cero. Se conserva ante cambios posteriores de precio |

Una renta confirmada tiene uno o más detalles. Cada detalle pertenece
a una sola renta y corresponde a un ejemplar físico. El mismo ejemplar
puede aparecer en distintas rentas a lo largo del tiempo.

El importe por ejemplar es el precio de renta de su libro vigente
en la fecha local de la operación, consultado en `historial_precios`.
El mismo precio de renta aplica a los tres planes.

### devoluciones

Registra cuándo regresó cada ejemplar de una renta.

| Columna | Tipo | Regla propuesta |
|---|---|---|
| devolucion_id | INT UNSIGNED | PK, AUTO_INCREMENT |
| detalle_renta_id | INT UNSIGNED | NOT NULL, FK a detalle_renta.detalle_renta_id, UNIQUE |
| fecha_devolucion | DATETIME | NOT NULL. Fecha y hora real de recepción en UTC |

Cada detalle puede tener cero o una devolución. Una renta está
devuelta parcialmente cuando algunos de sus detalles tienen
devolución y otros siguen pendientes.

### tipos_dano

Catálogo de daños, por ejemplo, portada rota o páginas faltantes.

| Columna | Tipo | Regla propuesta |
|---|---|---|
| tipo_dano_id | INT UNSIGNED | PK, AUTO_INCREMENT |
| nombre | VARCHAR(80) | NOT NULL, UNIQUE |

### danos_reportados

Registra los daños observados al recibir un ejemplar. Una devolución
puede tener varios daños reportados.

| Columna | Tipo | Regla propuesta |
|---|---|---|
| dano_reportado_id | INT UNSIGNED | PK, AUTO_INCREMENT |
| devolucion_id | INT UNSIGNED | NOT NULL, FK a devoluciones.devolucion_id |
| tipo_dano_id | INT UNSIGNED | NOT NULL, FK a tipos_dano.tipo_dano_id |
| observacion | VARCHAR(255) | NULL |

### multas

Registra el monto aplicado por un atraso o por un daño.

| Columna | Tipo | Regla propuesta |
|---|---|---|
| multa_id | INT UNSIGNED | PK, AUTO_INCREMENT |
| detalle_renta_id | INT UNSIGNED | NULL, FK a detalle_renta.detalle_renta_id. Se usa para atrasos |
| dano_reportado_id | INT UNSIGNED | NULL, FK a danos_reportados.dano_reportado_id. Se usa para daños |
| monto | DECIMAL(10,2) | NOT NULL, mayor que cero, en HNL |
| activo | TINYINT(1) | NOT NULL, DEFAULT 1, valores permitidos 0 y 1 |

Cada multa debe tener exactamente uno de sus dos vínculos informado.

### pagos

Registra cada abono recibido para una renta. Una renta puede tener
cero o varios pagos y cada pago pertenece a una sola renta. La cuota
mensual de suscripción se cobra por separado.

| Columna | Tipo | Regla propuesta |
|---|---|---|
| pago_id | INT UNSIGNED | PK, AUTO_INCREMENT |
| renta_id | INT UNSIGNED | NOT NULL, FK a rentas.renta_id |
| metodo_pago_id | INT UNSIGNED | NOT NULL, FK a metodos_pago.metodo_pago_id |
| fecha_pago | DATETIME | NOT NULL. Fecha y hora de recepción en UTC |
| monto | DECIMAL(10,2) | NOT NULL, mayor que cero, en HNL |
| activo | TINYINT(1) | NOT NULL, DEFAULT 1. Valores permitidos: 0 y 1 |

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

| Columna | Tipo | Regla propuesta |
|---|---|---|
| tarifa_id | INT UNSIGNED | PK, AUTO_INCREMENT |
| tipo_membresia_id | INT UNSIGNED | NOT NULL, FK a tipos_membresia.tipo_membresia_id |
| importe | DECIMAL(10,2) | NOT NULL, cuota mensual en HNL, mayor o igual a cero |
| vigente_desde | DATE | NOT NULL. Fecha local de inicio en Honduras |
| activo | TINYINT(1) | NOT NULL, DEFAULT 1. Valores permitidos: 0 y 1 |

`UNIQUE (tipo_membresia_id, vigente_desde)`.

Para consultar la cuota vigente de un plan en una fecha local de
Honduras, se selecciona su tarifa activa con la fecha de inicio más
reciente que sea igual o anterior a esa fecha. Cada cambio de cuota
se registra con una nueva vigencia.

### reservas

Registra la solicitud de un cliente para rentar un título del catálogo.
Al atenderla, la copia física que se entrega se registra en detalle_renta.

| Columna | Tipo | Regla propuesta |
|---|---|---|
| reserva_id | INT UNSIGNED | PK, AUTO_INCREMENT |
| cliente_id | INT UNSIGNED | NOT NULL, FK a clientes.cliente_id |
| libro_id | INT UNSIGNED | NOT NULL, FK a libros.libro_id |
| fecha_reserva | DATETIME | NOT NULL. Fecha y hora de la solicitud en UTC |
| fecha_vencimiento | DATETIME | NULL. Fecha y hora límite en UTC, cuando se fije |
| estado | VARCHAR(12) | NOT NULL, DEFAULT 'PENDIENTE'. Valores propuestos: PENDIENTE, ATENDIDA, CANCELADA y VENCIDA |

Un cliente puede hacer varias reservas y un título puede recibir
reservas de varios clientes.

### empresas_envio

Catálogo de empresas que realizan entregas y recolecciones.

| Columna | Tipo | Regla propuesta |
|---|---|---|
| empresa_envio_id | INT UNSIGNED | PK, AUTO_INCREMENT |
| nombre | VARCHAR(100) | NOT NULL, UNIQUE |
| activo | TINYINT(1) | NOT NULL, DEFAULT 1. Valores permitidos: 0 y 1 |

### zonas_cobertura

Identifica los municipios atendidos por cada empresa de envío.

| Columna | Tipo | Regla propuesta |
|---|---|---|
| zona_cobertura_id | INT UNSIGNED | PK, AUTO_INCREMENT |
| empresa_envio_id | INT UNSIGNED | NOT NULL, FK a empresas_envio.empresa_envio_id |
| municipio_id | INT UNSIGNED | NOT NULL, FK a municipios.municipio_id |
| activo | TINYINT(1) | NOT NULL, DEFAULT 1. Valores permitidos: 0 y 1 |

UNIQUE (empresa_envio_id, municipio_id). Una empresa puede cubrir
varios municipios y un municipio puede tener varias empresas.

### envios

Registra cada entrega o recolección asociada a una renta. Una renta
puede tener cero o varios envíos.

| Columna | Tipo | Regla propuesta |
|---|---|---|
| envio_id | INT UNSIGNED | PK, AUTO_INCREMENT |
| renta_id | INT UNSIGNED | NOT NULL, FK a rentas.renta_id |
| direccion_id | INT UNSIGNED | NOT NULL, FK a direcciones.direccion_id |
| zona_cobertura_id | INT UNSIGNED | NOT NULL, FK a zonas_cobertura.zona_cobertura_id |
| tipo_envio | VARCHAR(12) | NOT NULL. Valores propuestos: ENTREGA y RECOLECCION |
| fecha_registro | DATETIME | NOT NULL. Fecha y hora de registro en UTC |
| estado | VARCHAR(14) | NOT NULL, DEFAULT 'PENDIENTE'. Valores propuestos: PENDIENTE, EN_CAMINO, COMPLETADO y CANCELADO |
| cargo_aplicado | DECIMAL(10,2) | NOT NULL, mayor o igual a cero. Importe cobrado al cliente en HNL |
| activo | TINYINT(1) | NOT NULL, DEFAULT 1. Valores permitidos: 0 y 1 |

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

- **Membresías:** acordar cómo se contabiliza el cupo del plan por
  período.
- **Plazos y devoluciones:** validar un plazo común por renta y definir
  qué estados se guardarán para las devoluciones parciales y completas.
- **Reservas y multas:** definir cuándo vence una reserva, cómo se
  prioriza y cómo se cobran atrasos, daños o ejemplares no devueltos.
- **Envíos adicionales:** decidir si se cobran, cómo se calcula el
  importe y si corresponde por renta o por traslado.
- **Direcciones:** confirmar con Derick que cada dirección identifica
  su municipio y cómo se conservará la dirección original de un envío
  si el cliente la modifica.
- **Pagos:** definir cómo manejar abonos que excedan el saldo y anulaciones.
