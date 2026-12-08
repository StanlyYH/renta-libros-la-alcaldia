# Seguimiento de Stanly

Se publicaron las reglas de membresía obligatoria, cuotas mensuales y precios
de libros en el commit df8426b de la rama stanly.

Se prepararon el DDL de las 12 tablas, sus 19 relaciones, el diccionario y
las comprobaciones de estructura del bloque de Rentas, Pagos y Envíos.

El equipo creó las 24 tablas de Catálogo y Clientes en la VM Ubuntu con
MariaDB 11.4.14. Darlan verificó su conexión desde Windows a través del
reenvío NAT de VirtualBox.

Las capturas del 3 de diciembre de 2026 confirman 36 tablas y 42 claves
foráneas en la VM, con la estructura de los tres bloques aplicada.

Se cargaron los datos de Clientes del commit 30c563d y se comprobaron sus
conteos principales.

La captura de DBeaver confirma la carga de 3 tipos de daño, 3 empresas
de envío y 3 cuotas mensuales de suscripción.

Se instalaron el procedimiento de cambio de rol y el trigger de auditoría
de Derick. El usuario confirmó los controles de cambio y auditoría. La
captura final confirma la reversión del rol y de la auditoría con ROLLBACK.

La vista vw_rentas_tarifas_vigentes quedó instalada en la VM. La captura
de DBeaver del 3 de diciembre confirma 300, 600 y 1000 lempiras por mes,
los cupos 2/5/10 y el envío incluido según cada plan. Los datos de
Catálogo siguen pendientes en la rama darlan al momento de la revisión.

Los triggers de disponibilidad, el procedimiento de registro de renta
y los datos de operaciones siguen en preparación.

Decisiones pendientes. Cómputo del cupo de membresía, tratamiento de
solapamientos, plazos, multas, envíos adicionales, conservación de direcciones
y pagos superiores al saldo.

Se preparó la consulta de saldos con una prueba aislada de movimientos
múltiples, importes repetidos, cargos excluidos y rentas sin movimientos.
La agregación se comprobó en SQLite en memoria y ambos scripts se ejecutaron
en MariaDB. La consulta real devolvió cero filas; la prueba aislada mostró
tres filas con los componentes esperados. Falta probar con datos de operaciones
integrados. Se volvió a revisar sql/03_datos/01_catalogo.sql en la rama darlan:
el archivo continúa como marcador PENDIENTE. La consulta de elegibilidad
se ejecutó en MariaDB con dos membresías aptas en sus fechas históricas
y tres casos sin membresía vigente, incluido el día de fin exclusivo.

El usuario confirmó contar cada ejemplar físico y reiniciar el cupo en
cada aniversario mensual de la membresía. Se preparó el diagnóstico
de consumo mensual; la captura de la VM confirma 2 y 5 disponibles
con cero ejemplares usados. Se preparó una prueba aislada para los
reinicios mensuales del 31 de enero. Su ejecución en MariaDB confirmó
0, 1, 0 y 2 disponibles al cruzar febrero y marzo.

Se preparó sp_rentas_registrar para recibir varios ejemplares en JSON,
validar membresía, cupo, estado y precio, y registrar la renta en una
transacción. La captura del 3 de diciembre confirma su instalación en MariaDB.
El 3 de diciembre se confirmaron los rechazos de lista vacía y
membresía vencida (SQLSTATE 45000); el conteo final fue 0 rentas y
0 detalles. El 3 de diciembre se registró correctamente una renta
con dos copias del libro de prueba: subtotal L 150.00, ambas RENTADA.
El rechazo por cupo mensual agotado devolvió SQLSTATE 45000; la
consulta posterior conservó 1 renta y 2 detalles. El 4 de diciembre
se instaló y probó sp_devoluciones_registrar con una devolución parcial:
la primera copia quedó DISPONIBLE y la segunda siguió RENTADA. Falta
probar daños e impedir escrituras directas que evadan el procedimiento.
