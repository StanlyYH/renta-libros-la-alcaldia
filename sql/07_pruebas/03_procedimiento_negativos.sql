USE renta_libros_la_alcaldia;
-- Ejecutar cada CALL por separado: cada uno DEBE producir un error 45000.
-- La prueba no escribe filas; el procedimiento hace ROLLBACK en errores.
-- 1. Lista vacia: 'Lista de copias vacia o repetida'.
CALL sp_rentas_registrar(1, 1, DATE(UTC_TIMESTAMP() - INTERVAL 6 HOUR), '[]');

-- 2. Membresia 1 del ejemplo finalizo el 2026-02-01.
-- Esperado en fecha actual: 'Membresia no vigente o cuenta inactiva'.
-- Ejecutar solo cuando la fecha local de Honduras sea posterior al 2026-02-01.
CALL sp_rentas_registrar(1, 1, DATE(UTC_TIMESTAMP() - INTERVAL 6 HOUR), '[999999]');

-- Ejecutar al terminar para comprobar que no se creo una renta parcial.
SELECT (SELECT COUNT(*) FROM rentas) AS rentas,
       (SELECT COUNT(*) FROM detalle_renta) AS detalles;
