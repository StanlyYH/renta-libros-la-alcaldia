USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET time_zone = '+00:00';

-- Solo lectura. Seguro de ejecutar de nuevo tras la prueba con dano.
-- Esperado: TEST-STANLY-01 DISPONIBLE sin dano y
-- TEST-STANLY-02 DANADA con una devolucion y un dano reportado.
SELECT cp.codigo_inventario, ec.codigo AS estado,
       COUNT(DISTINCT d.detalle_renta_id) AS veces_rentada,
       COUNT(DISTINCT dev.devolucion_id) AS devoluciones,
       COUNT(dr.dano_reportado_id) AS danos_reportados
FROM copias_libro AS cp
JOIN estados_copia AS ec ON ec.estado_copia_id = cp.estado_copia_id
LEFT JOIN detalle_renta AS d ON d.copia_id = cp.copia_id
LEFT JOIN devoluciones AS dev ON dev.detalle_renta_id = d.detalle_renta_id
LEFT JOIN danos_reportados AS dr ON dr.devolucion_id = dev.devolucion_id
WHERE cp.codigo_inventario IN ('TEST-STANLY-01', 'TEST-STANLY-02')
GROUP BY cp.copia_id, cp.codigo_inventario, ec.codigo
ORDER BY cp.codigo_inventario;
