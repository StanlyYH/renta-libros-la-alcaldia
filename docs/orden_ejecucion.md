# Orden de ejecución e integración

Estado inicial: scripts por bloque pendientes. No interpretar la ejecución exitosa de archivos vacíos como creación de la base completa.

Ejecutar cada archivo con el cliente SQL acordado; el futuro instalador basado en SOURCE, si se utiliza, será específico del cliente de línea de comandos de MariaDB, no una sentencia SQL del servidor.

1. sql/00_crear_bd.sql
2. sql/01_tablas/01_catalogo.sql
3. sql/01_tablas/02_clientes_membresias.sql
4. sql/01_tablas/03_rentas_pagos_envios.sql
5. sql/02_relaciones/01_catalogo.sql
6. sql/02_relaciones/02_clientes_membresias.sql
7. sql/02_relaciones/03_rentas_pagos_envios.sql
8. sql/03_datos/01_catalogo.sql
9. sql/03_datos/02_clientes_membresias.sql
10. sql/03_datos/03_rentas_pagos_envios.sql
11. sql/05_vistas/01_catalogo.sql, luego 02_clientes_membresias.sql y 03_rentas_pagos_envios.sql.
12. sql/06_triggers/01_catalogo.sql, luego 02_clientes_membresias.sql y 03_rentas_pagos_envios.sql.
13. sql/09_procedimientos/03_rentas_pagos_envios.sql y después
    sql/09_procedimientos/03_devoluciones.sql.
14. Consultas de sql/04_consultas/ y pruebas de sql/07_pruebas/, según los casos documentados.

Las vistas deberán consultar tablas base o declarar explícitamente dependencia de otra vista. No asumir el orden del nombre si se añade una dependencia nueva.

Cada archivo usa la base canónica, charset y zona de sesión. Todas las tablas deben existir antes de crear FK; las FK se mantienen activas en la carga. Dentro de cada bloque se insertan padres antes que hijos.

Los datos se cargan antes de instalar triggers y deben tener un estado final coherente. Después se prueban nuevas operaciones para verificar los efectos de triggers sin duplicarlos manualmente.

Pruebas negativas: ejecutarlas de forma individual y registrar el error esperado; no mezclarlas en la instalación. ROLLBACK sirve para DML transaccional, no para CREATE/ALTER. No usar DROP ni desactivar FK para esconder un fallo.

Stanly prepara y valida el instalador único al terminar la integración. No existe todavía un instalador completo.
