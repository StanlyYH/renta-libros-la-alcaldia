# Requisitos y decisiones pendientes

Fuente: Renta_de_Libros_Honduras_La_Alcaldia.pdf y reparto de trabajo del grupo.

Confirmado: MariaDB; normalización hasta 3FN; DER y relacional en draw.io; diccionario; tablas, datos, consultas, vistas y triggers. Libro y copia se distinguen. No se elimina historial. Precio aplicado en detalle_renta. Collation utf8mb4_unicode_ci.

Propuesto, pendiente de aprobación docente: fase 1 de 36 tablas y fase 2 con 12. La conexión a API/frontend es un extra.

| Tema | Decisión | Estado |
|---|---|---|
| Cantidad de tablas de entrega | 36 o 48, consultar aprobación | Pendiente |
| Rúbrica adicional y cantidades de objetos SQL | No proporcionada | Pendiente |
| Membresía obligatoria para rentar | Cada renta guarda `membresia_id` y obtiene el cliente y el plan de la membresía vigente utilizada | Confirmado |
| Compra de libros | Disponible para cualquier cliente, tenga o no una membresía vigente | Confirmado |
| Planes de membresía | `book_basica`, `book_plus` y `book_premium` | Confirmado |
| Cupos de membresía | Contar ejemplares físicos por aniversario mensual desde fecha_inicio de la membresía | Confirmado |
| Usuarios y clientes: relación o entidades separadas | Definir | Pendiente |
| Devolución por copia y devolución parcial | Diseñar | Pendiente |
| Reservas de título/copia y vencimiento | Definir | Pendiente |
| Mora, daños, multas, pagos y saldos | Definir reglas y ejemplos | Pendiente |
| Envíos ida/vuelta, dirección y cobertura | Definir | Pendiente |
| Cuota de suscripción | `tarifas` guarda la cuota mensual por plan y fecha de vigencia. Se cobra por separado | Confirmado |
| Precios de renta | El precio vigente de cada libro se consulta en `historial_precios` y es igual para los tres planes. `detalle_renta.precio_aplicado` conserva lo cobrado por ejemplar | Confirmado |
| Estados y transiciones | Publicar catálogo acordado | Pendiente |
| Datos de prueba e IDs compartidos | Publicar mapa | Pendiente |
