# Orden de ejecución e integración

Esta secuencia es para una base de pruebas vacía. Para la VM ya poblada,
usar los cambios de `sql/08_cambios` según los objetos que falten. Los datos
base de Catálogo usan IDs consecutivos y no se deben cargar tal cual sobre
el catálogo que ya contiene ejemplares de prueba.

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
13. sql/09_procedimientos/02_clientes_membresias.sql (requiere el trigger de auditoría del bloque 02),
    sql/09_procedimientos/03_rentas_pagos_envios.sql, sql/09_procedimientos/03_devoluciones.sql
    y sql/09_procedimientos/03_consulta_y_baja.sql.
14. sql/08_cambios/001_seguridad_rentas_devoluciones.sql y
    sql/08_cambios/002_membresias_sin_solapamiento.sql.
15. sql/09_procedimientos/02_membresias_renovar.sql.
16. Consultas de sql/04_consultas/ y pruebas de sql/07_pruebas/, según los casos documentados.

Las vistas deberán consultar tablas base o declarar explícitamente dependencia de otra vista. No asumir el orden del nombre si se añade una dependencia nueva.

Cada archivo usa la base canónica, charset y zona de sesión. Todas las tablas deben existir antes de crear FK; las FK se mantienen activas en la carga. Dentro de cada bloque se insertan padres antes que hijos.

Los datos se cargan antes de instalar triggers y deben tener un estado final coherente. Después se prueban nuevas operaciones para verificar los efectos de triggers sin duplicarlos manualmente.

Pruebas negativas: ejecutarlas de forma individual y registrar el error esperado; no mezclarlas en la instalación. ROLLBACK sirve para DML transaccional, no para CREATE/ALTER. No usar DROP ni desactivar FK para esconder un fallo.

El 7 de diciembre de 2026 se ejecutó esta secuencia en la base vacía
`renta_libros_la_alcaldia_prueba`, con una cuenta definidora propia de esa
base. Los resultados de la instalación y de la prueba funcional están
en [Pruebas de Rentas](pruebas/rentas_pagos_envios.md).
