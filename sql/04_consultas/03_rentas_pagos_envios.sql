USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET time_zone = '+00:00';

-- Cuotas mensuales vigentes y beneficios de cada plan.
SELECT
    plan,
    nombre,
    cuota_mensual_hnl,
    vigente_desde,
    libros_fisicos_mes,
    envio_ida,
    envio_vuelta
FROM vw_rentas_tarifas_vigentes
ORDER BY tipo_membresia_id;

-- Saldo historico por renta. La cuota mensual se cobra por separado.
-- UNION ALL conserva movimientos de igual importe; cada origen se suma una vez.
-- Incluye rentas inactivas e informa su estado. No recalcula precios pasados.
WITH movimientos AS (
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
