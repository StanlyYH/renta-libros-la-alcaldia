# Especificación de clientes, usuarios y membresías

Responsable: Derick García. Referencia de integración: `origin/stanly:docs/acuerdos.md` en `df8426b`. Los campos internos y la representación de fechas de este documento son propuestas para revisión del equipo.

## Tablas y dependencias

| Tabla y PK | Propósito y relaciones | Ejemplo ficticio |
|---|---|---|
| `clientes.cliente_id` | Titular de direcciones y membresías. Puede comprar aunque carezca de membresía vigente. | Ana |
| `municipios.municipio_id` | Catálogo de municipios. Un departamento puede tener varios municipios. | 1 |
| `direcciones.direccion_id` | Direcciones guardadas. Cada fila pertenece a un solo cliente y a un solo municipio. | 1 |
| `tipos_membresia.tipo_membresia_id` | Catálogo de beneficios de los planes de suscripción. | book_basica |
| `membresias.membresia_id` | Períodos de suscripción de un cliente a un plan. Un cliente o plan puede aparecer en varios períodos. | 1 |
| `usuarios.usuario_id` | Cuentas operativas. Cada usuario tiene un rol. La identidad del cliente se administra en su propio catálogo. | 1 |
| `metodos_pago.metodo_pago_id` | Catálogo de métodos disponibles para registrar pagos. | efectivo |
| `departamentos.departamento_id` | Catálogo de departamentos para agrupar municipios. | Francisco Morazán |
| `roles.rol_id` | Roles asignables a usuarios. | operador |
| `bitacora.bitacora_id` | Historial de cambios de rol. Cada entrada identifica al usuario modificado y ambos roles. | 1 |
| `comentarios.comentario_id` | Comentarios sobre títulos del catálogo. | ID del libro de prueba |
| `incidencias_cliente.incidencia_cliente_id` | Registro de incidencias de atención de un cliente. | 1 |

El [diccionario del bloque](../diccionario/clientes_membresias.md) detalla tipos, nulabilidad, valores por defecto, restricciones e índices. Las PK simples son `INT UNSIGNED NOT NULL AUTO_INCREMENT`. Las FK usan `INT UNSIGNED` con `ON UPDATE RESTRICT` y `ON DELETE RESTRICT`. Una FK obligatoria identifica exactamente un padre, y un padre puede tener cero o más filas hijas.

## Contratos con los otros bloques

| Columna hija | PK referenciada | Responsable y regla |
|---|---|---|
| `rentas.membresia_id` | `membresias.membresia_id` | Stanly. Obligatoria. El titular y el plan se consultan por la membresía. |
| `rentas.usuario_id` | `usuarios.usuario_id` | Stanly. Nulabilidad según el diseño de Rentas. |
| `reservas.cliente_id` | `clientes.cliente_id` | Stanly. Obligatoria en el borrador de Reservas. |
| `envios.direccion_id` | `direcciones.direccion_id` | Stanly. Obligatoria en el borrador de Envíos. En un envío de renta, comparar el cliente de la dirección con el de la membresía y verificar cobertura de la empresa para el municipio de destino. |
| `zonas_cobertura.municipio_id` | `municipios.municipio_id` | Stanly. Obligatoria en el borrador de cobertura por municipio. |
| `tarifas.tipo_membresia_id` | `tipos_membresia.tipo_membresia_id` | Stanly. Obligatoria. Identifica el plan de la cuota mensual. |
| `pagos.metodo_pago_id` | `metodos_pago.metodo_pago_id` | Stanly. Obligatoria en el borrador de Pagos. |
| `comentarios.libro_id` | `libros.libro_id` | Derick declara la FK. Darlan provee la PK del título, de tipo `INT UNSIGNED`. |

Las FK comprueban existencia. La operación de registro de renta debe comprobar la vigencia y el bloque de Envíos debe comprobar titularidad y cobertura. La definición de las zonas de cobertura corresponde a ese bloque. Los DDL de los otros bloques aún son marcadores al momento de la revisión.

## Vigencia y beneficios

La implementación propuesta usa fechas de calendario con inicio incluido y fin excluido: `fecha_inicio <= fecha_operacion AND fecha_operacion < fecha_fin`. Así, un período del 1 de enero al 1 de febrero cubre hasta el 31 de enero. Para una renta, se evalúa el día local de Honduras al momento de registrarla. Los instantes operativos se registran en UTC. Por ejemplo, a las 02:00 UTC del 1 de febrero todavía es 31 de enero en Honduras. La compra de libros está disponible para cualquier cliente.

| Código | Nombre | Físicos por mes | Biblioteca digital | Lector digital | Cupo digital explícito | Envío incluido |
|---|---|---:|---|---|---:|---|
| `book_basica` | BookBásica | 2 | No | No | — | Ninguno |
| `book_plus` | BookPlus | 5 | Sí | No | — | Ida |
| `book_premium` | BookPremium | 10 | Sí | Sí | 10 | Ida y vuelta |

Las cuotas mensuales por plan y vigencia corresponden a `tarifas`. El precio de renta de cada ejemplar se toma del precio vigente de su título en `historial_precios`, es igual para los tres planes y se conserva en `detalle_renta.precio_aplicado`.

## Decisiones pendientes

- Confirmar si se permiten períodos superpuestos y cómo se gestionan las bajas, renovaciones y otros cambios de estado. El borrador valida el orden de las fechas.
- Definir si el cupo cuenta títulos o ejemplares y si el período de consumo es el mes calendario o el de la membresía. Se registran beneficios nominales para cada plan.
- Confirmar el alcance de las cuentas de usuario y si necesitan vínculo con clientes.
- Acordar si un comentario exige autor identificado o una renta previa, y si una incidencia se vincula a una renta. El borrador permite un autor opcional y registra la incidencia por cliente.
- Confirmar cobertura por municipio, cómo conservar la dirección original de un envío si el cliente la cambia y el mapa de IDs de prueba entre bloques.
