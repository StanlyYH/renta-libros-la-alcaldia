-- Prueba aislada: los CTE proporcionan datos ficticios solo para esta consulta.
-- No inserta ni modifica filas de las tablas del proyecto.
-- Esperado: renta 1 => libros 200, multas 100, envios 50, pagos 80, saldo 270.
-- Renta 2 => todos los importes 0; renta 3 => saldo -50 y renta_activa 0.
-- Dos pagos iguales deben contar ambos. Se excluyen filas inactivas
-- y envios cancelados. El saldo negativo se muestra sin fijar una politica de cobro.
WITH rentas (renta_id, membresia_id, activo) AS (
    SELECT 1, 1, 1 UNION ALL SELECT 2, 1, 1 UNION ALL SELECT 3, 2, 0
), membresias (membresia_id, cliente_id) AS (
    SELECT 1, 10 UNION ALL SELECT 2, 20
), detalle_renta (detalle_renta_id, renta_id, precio_aplicado) AS (
    SELECT 1, 1, 120.50 UNION ALL SELECT 2, 1, 79.50
    UNION ALL SELECT 3, 3, 100.00
), devoluciones (devolucion_id, detalle_renta_id) AS (
    SELECT 1, 1
), danos_reportados (dano_reportado_id, devolucion_id) AS (
    SELECT 1, 1
), multas (detalle_renta_id, dano_reportado_id, monto, activo) AS (
    SELECT 1, NULL, 25.00, 1 UNION ALL SELECT 2, NULL, 25.00, 1
    UNION ALL SELECT NULL, 1, 50.00, 1
    UNION ALL SELECT 1, NULL, 999.00, 0
    UNION ALL SELECT NULL, 1, 999.00, 0
), envios (renta_id, cargo_aplicado, activo, estado) AS (
    SELECT 1, 20.00, 1, 'COMPLETADO'
    UNION ALL SELECT 1, 30.00, 1, 'PENDIENTE'
    UNION ALL SELECT 1, 0.00, 1, 'COMPLETADO'
    UNION ALL SELECT 1, 999.00, 1, 'CANCELADO'
    UNION ALL SELECT 1, 999.00, 0, 'PENDIENTE'
), pagos (renta_id, monto, activo) AS (
    SELECT 1, 40.00, 1 UNION ALL SELECT 1, 40.00, 1
    UNION ALL SELECT 1, 999.00, 0 UNION ALL SELECT 3, 150.00, 1
), movimientos AS (
    SELECT renta_id, 'LIBROS' AS concepto, precio_aplicado AS monto
    FROM detalle_renta

    UNION ALL
    SELECT d.renta_id, 'MULTAS', m.monto
    FROM multas AS m
    JOIN detalle_renta AS d ON d.detalle_renta_id = m.detalle_renta_id
    WHERE m.activo = 1

    UNION ALL
    SELECT d.renta_id, 'MULTAS', m.monto
    FROM multas AS m
    JOIN danos_reportados AS dr ON dr.dano_reportado_id = m.dano_reportado_id
    JOIN devoluciones AS dv ON dv.devolucion_id = dr.devolucion_id
    JOIN detalle_renta AS d ON d.detalle_renta_id = dv.detalle_renta_id
    WHERE m.activo = 1

    UNION ALL
    SELECT renta_id, 'ENVIOS', cargo_aplicado
    FROM envios
    WHERE activo = 1 AND estado <> 'CANCELADO'

    UNION ALL
    SELECT renta_id, 'PAGOS', monto
    FROM pagos
    WHERE activo = 1
), totales AS (
    SELECT renta_id,
        SUM(CASE WHEN concepto = 'LIBROS' THEN monto ELSE 0 END) AS libros,
        SUM(CASE WHEN concepto = 'MULTAS' THEN monto ELSE 0 END) AS multas,
        SUM(CASE WHEN concepto = 'ENVIOS' THEN monto ELSE 0 END) AS envios,
        SUM(CASE WHEN concepto = 'PAGOS' THEN monto ELSE 0 END) AS pagos
    FROM movimientos
    GROUP BY renta_id
)
SELECT
    r.renta_id,
    mb.cliente_id,
    r.membresia_id,
    r.activo AS renta_activa,
    COALESCE(t.libros, 0) AS subtotal_libros,
    COALESCE(t.multas, 0) AS total_multas,
    COALESCE(t.envios, 0) AS total_envios,
    COALESCE(t.pagos, 0) AS total_pagado,
    COALESCE(t.libros, 0) + COALESCE(t.multas, 0)
        + COALESCE(t.envios, 0) - COALESCE(t.pagos, 0) AS saldo
FROM rentas AS r
JOIN membresias AS mb ON mb.membresia_id = r.membresia_id
LEFT JOIN totales AS t ON t.renta_id = r.renta_id
ORDER BY r.renta_id;
