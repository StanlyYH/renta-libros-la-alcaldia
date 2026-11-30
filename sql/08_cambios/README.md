# Cambios de esquema posteriores a una versión instalada

Inicialmente no hay migraciones. Los archivos base se construyen durante el diseño inicial.

Después de una versión instalada, Stanly asigna números globales únicos: 001_descripcion.sql, 002_descripcion.sql, etc. No elegir números de forma independiente. No reescribir un cambio aplicado.

Cada cambio explica versión origen/destino, prerrequisitos, impacto en datos, respaldo cuando proceda, SQL y verificación. No asumir que todo DDL se puede revertir con ROLLBACK. Validar contra una copia antes de aplicarlo a información que deba conservarse.

Actualizar acuerdos, diccionario y diagramas junto con la migración.
