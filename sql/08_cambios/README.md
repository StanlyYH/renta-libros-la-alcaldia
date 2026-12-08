# Cambios de esquema posteriores a una versión instalada

Los cambios se aplican después de instalar los scripts base que necesitan.
En la VM del equipo ya se aplicaron manualmente las operaciones de los
cambios 001 y 002. Confirmar el estado de las rutinas y del índice antes
de volver a ejecutar un cambio sobre esa instancia.

| Cambio | Prerrequisito y verificación |
|---|---|
| `001_seguridad_rentas_devoluciones.sql` | Ejecutar como administrador después de las dos rutinas de Rentas. La consulta final debe mostrar ambas con `DEFINER` de `la_alcaldia_rutinas@localhost`. Crear por separado la cuenta operativa con una contraseña propia y otorgarle `EXECUTE` solamente sobre las dos rutinas. |
| `002_membresias_sin_solapamiento.sql` | Auditar primero los intervalos por cliente. `SHOW CREATE TABLE` debe mostrar el período y la clave `uq_membresias_cliente_vigencia`. Una escritura superpuesta debe fallar con `1062`. |

Después de una versión instalada, Stanly asigna números globales únicos: 001_descripcion.sql, 002_descripcion.sql, etc. No elegir números de forma independiente. No reescribir un cambio aplicado.

Cada cambio explica versión origen/destino, prerrequisitos, impacto en datos, respaldo cuando proceda, SQL y verificación. No asumir que todo DDL se puede revertir con ROLLBACK. Validar contra una copia antes de aplicarlo a información que deba conservarse.

Actualizar acuerdos, diccionario y diagramas junto con la migración.
