# Pruebas de rentas, pagos y envíos

## Revisión de archivos

Se comprobaron los nombres, tipos, claves, índices y referencias de las 12 tablas
contra el DDL publicado de Catálogo y el commit 30c563d de Clientes.
La ejecución de este bloque en MariaDB 11.4.14 está pendiente.

En la VM se observaron 24 tablas de los otros dos bloques en las capturas
compartidas por el equipo. El alta de este bloque debe llevar el total a 36.

## Comprobaciones de estructura

Ejecutar `sql/07_pruebas/03_rentas_pagos_envios.sql`.
La primera consulta corresponde a la creación de tablas y la segunda a la
aplicación de relaciones.

| Caso | Resultado esperado | Resultado real | Estado |
|---|---|---|---|
| Tablas del bloque | 12 | Pendiente | Por ejecutar |
| Motor y colación | Los tres controles devuelven 1 | Pendiente | Por ejecutar |
| Claves foráneas del bloque | 19 y cantidad_correcta igual a 1 | Pendiente | Por ejecutar |
| Total de la base tras integrar estructuras | 36 tablas y 42 FK entre los tres bloques | Pendiente | Por ejecutar |

## Pruebas de datos y operaciones

Se prepararán los datos y se ejecutarán estos casos al implementar las
operaciones del bloque. Cada error esperado se prueba por separado.

| Caso | Resultado esperado | Estado |
|---|---|---|
| Repetir un nombre de tipo de daño | Rechazo por uq_tipos_dano_nombre | Pendiente |
| Repetir un nombre de empresa | Rechazo por uq_empresas_envio_nombre | Pendiente |
| Crear una empresa omitiendo activo | Valor inicial 1 | Pendiente |
| Registrar activo igual a 2 | Rechazo por el CHECK de la tabla | Pendiente |
| Repetir una copia en la misma renta | Rechazo por uq_detalle_renta_renta_id_copia_id | Pendiente |
| Reutilizar una copia en otra renta histórica | Admitido por la clave única del detalle | Pendiente |
| Devolver dos veces un detalle | Rechazo por uq_devoluciones_detalle_renta_id | Pendiente |
| Crear una multa con ambos orígenes o con ambos en NULL | Rechazo por ck_multas_origen | Pendiente |
| Registrar un pago o multa con monto cero o negativo | Rechazo por el CHECK de monto | Pendiente |
| Registrar un precio aplicado, tarifa o cargo negativo | Rechazo por el CHECK del importe correspondiente | Pendiente |
| Repetir plan y vigencia en tarifas | Rechazo por la clave única de tarifas | Pendiente |
| Repetir empresa y municipio en zonas_cobertura | Rechazo por la clave única de cobertura | Pendiente |
| Referenciar un padre inexistente | Rechazo por la FK correspondiente | Pendiente |
| Registrar renta con membresía vencida | La operación de renta rechaza el registro | Pendiente de procedimiento |
| Rentar una copia que ya está prestada | La operación de renta rechaza el registro, incluso con solicitudes concurrentes | Pendiente de procedimiento |
| Registrar un envío a la dirección de otro titular | La operación de envío rechaza el registro | Pendiente de procedimiento |
| Cambiar el precio del libro | Las rentas anteriores conservan precio_aplicado | Pendiente de datos y operación |
| Devolver parte de una renta | Las copias devueltas y las pendientes se identifican por detalle | Pendiente de datos y operación |
| Calcular el saldo con varios detalles, multas, envíos y pagos | Cada componente se suma por separado para la misma renta | Pendiente de consulta |
