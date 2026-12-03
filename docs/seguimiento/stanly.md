# Seguimiento de Stanly

Se publicaron las reglas de membresía obligatoria, cuotas mensuales y precios
de libros en el commit df8426b de la rama stanly.

Se prepararon el DDL de las 12 tablas, sus 19 relaciones, el diccionario y
las comprobaciones de estructura del bloque de Rentas, Pagos y Envíos.

El equipo creó las 24 tablas de Catálogo y Clientes en la VM Ubuntu con
MariaDB 11.4.14. Darlan verificó su conexión desde Windows a través del
reenvío NAT de VirtualBox.

Paso actual. Aplicar las 12 tablas de Stanly y comprobar que la base contiene
36 tablas. Después se aplican los archivos de relaciones de los tres bloques.

La ejecución del bloque de Stanly y de sus relaciones permanece pendiente de
verificación. Datos de prueba, consultas, vistas, triggers y procedimiento de
registro de renta siguen en preparación.

Decisiones pendientes. Cómputo del cupo de membresía, tratamiento de
solapamientos, plazos, multas, envíos adicionales, conservación de direcciones
y pagos superiores al saldo.
