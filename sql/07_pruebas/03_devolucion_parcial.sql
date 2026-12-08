USE renta_libros_la_alcaldia;
SET time_zone = '+00:00';

-- UNA sola vez, después de la prueba positiva de renta.
-- Devuelve solo la primera copia. La segunda sigue rentada.
CALL sp_devoluciones_registrar(
    (SELECT d.detalle_renta_id
     FROM detalle_renta AS d
     JOIN copias_libro AS cp ON cp.copia_id = d.copia_id
     WHERE cp.codigo_inventario = 'TEST-STANLY-01'),
    NULL, NULL
);

-- Esperado: primera copia DISPONIBLE, segunda RENTADA;
-- una devolución, dos detalles de renta (el cupo no se repone).
SELECT cp.codigo_inventario, ec.codigo AS estado,
       COUNT(d.detalle_renta_id) AS veces_rentada,
       COUNT(dev.devolucion_id) AS devoluciones
FROM copias_libro AS cp
JOIN estados_copia AS ec ON ec.estado_copia_id = cp.estado_copia_id
LEFT JOIN detalle_renta AS d ON d.copia_id = cp.copia_id
LEFT JOIN devoluciones AS dev ON dev.detalle_renta_id = d.detalle_renta_id
WHERE cp.codigo_inventario IN ('TEST-STANLY-01', 'TEST-STANLY-02')
GROUP BY cp.copia_id, cp.codigo_inventario, ec.codigo
ORDER BY cp.codigo_inventario;
