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

-- Comprobacion de elegibilidad con los datos ficticios del bloque 02.
-- fecha_fin es exclusiva; la fecha local de Honduras es UTC menos seis horas.
-- Si hay dos membresias vigentes a la vez, el caso queda bloqueado.
WITH casos AS (
    SELECT 1 AS caso_id, 1 AS cliente_id, 1 AS usuario_id,
           DATE('2026-01-15') AS fecha_local
    UNION ALL SELECT 2, 2, 1, DATE('2025-12-15')
    UNION ALL SELECT 3, 1, 1, DATE('2026-02-01')
    UNION ALL SELECT 4, 3, 1, DATE('2026-01-15')
    UNION ALL SELECT 5, 1, 1, DATE(UTC_TIMESTAMP() - INTERVAL 6 HOUR)
), evaluacion AS (
    SELECT
        ca.caso_id,
        ca.cliente_id,
        ca.fecha_local,
        MAX(c.activo) AS cliente_activo,
        MAX(u.activo) AS usuario_activo,
        COUNT(m.membresia_id) AS membresias_vigentes,
        CASE WHEN COUNT(m.membresia_id) = 1
             THEN MAX(m.membresia_id) END AS membresia_id,
        CASE WHEN COUNT(m.membresia_id) = 1
             THEN MAX(tm.codigo) END AS plan
    FROM casos AS ca
    LEFT JOIN clientes AS c ON c.cliente_id = ca.cliente_id
    LEFT JOIN usuarios AS u ON u.usuario_id = ca.usuario_id
    LEFT JOIN membresias AS m
        ON m.cliente_id = c.cliente_id
       AND m.fecha_inicio <= ca.fecha_local
       AND ca.fecha_local < m.fecha_fin
    LEFT JOIN tipos_membresia AS tm
        ON tm.tipo_membresia_id = m.tipo_membresia_id
    GROUP BY ca.caso_id, ca.cliente_id, ca.fecha_local
)
SELECT
    caso_id, cliente_id, fecha_local, membresias_vigentes,
    membresia_id, plan,
    CASE
        WHEN cliente_activo IS NULL THEN 'CLIENTE_NO_EXISTE'
        WHEN cliente_activo = 0 THEN 'CLIENTE_INACTIVO'
        WHEN usuario_activo IS NULL THEN 'USUARIO_NO_EXISTE'
        WHEN usuario_activo = 0 THEN 'USUARIO_INACTIVO'
        WHEN membresias_vigentes = 0 THEN 'SIN_MEMBRESIA_VIGENTE'
        WHEN membresias_vigentes > 1 THEN 'MEMBRESIAS_SUPERPUESTAS'
        ELSE 'APTO_PARA_RENTAR'
    END AS resultado
FROM evaluacion
ORDER BY caso_id;

-- Uso del cupo por membresia para las fechas historicas de prueba.
-- El inicio mensual se calcula siempre desde fecha_inicio, incluso
-- cuando un mes no tiene el mismo dia (por ejemplo, 31 de enero).
WITH casos AS (
    SELECT 1 AS membresia_id, DATE('2026-01-15') AS fecha_local
    UNION ALL SELECT 2, DATE('2025-12-15')
), meses AS (
    SELECT m.membresia_id, m.tipo_membresia_id,
           m.fecha_inicio, m.fecha_fin, c.fecha_local,
           (YEAR(c.fecha_local) - YEAR(m.fecha_inicio)) * 12
             + MONTH(c.fecha_local) - MONTH(m.fecha_inicio) AS indice
    FROM casos AS c
    JOIN membresias AS m ON m.membresia_id = c.membresia_id
    WHERE m.fecha_inicio <= c.fecha_local AND c.fecha_local < m.fecha_fin
), periodos AS (
    SELECT meses.*,
           indice - CASE WHEN DATE_ADD(fecha_inicio, INTERVAL indice MONTH)
                               > fecha_local THEN 1 ELSE 0 END AS numero_periodo
    FROM meses
), limites AS (
    SELECT p.membresia_id, p.tipo_membresia_id, p.fecha_local,
           DATE_ADD(p.fecha_inicio, INTERVAL p.numero_periodo MONTH) AS periodo_inicio,
           LEAST(p.fecha_fin,
                 DATE_ADD(p.fecha_inicio, INTERVAL (p.numero_periodo + 1) MONTH)) AS periodo_fin
    FROM periodos AS p
)
SELECT l.membresia_id, tm.codigo AS plan, l.periodo_inicio,
       l.periodo_fin, tm.libros_fisicos_mes AS cupo,
       COUNT(d.detalle_renta_id) AS ejemplares_rentados,
       GREATEST(0, tm.libros_fisicos_mes - COUNT(d.detalle_renta_id)) AS disponibles
FROM limites AS l
JOIN tipos_membresia AS tm ON tm.tipo_membresia_id = l.tipo_membresia_id
LEFT JOIN rentas AS rr
    ON rr.membresia_id = l.membresia_id AND rr.activo = 1
   AND DATE(rr.fecha_renta - INTERVAL 6 HOUR) >= l.periodo_inicio
   AND DATE(rr.fecha_renta - INTERVAL 6 HOUR) < l.periodo_fin
LEFT JOIN detalle_renta AS d ON d.renta_id = rr.renta_id
GROUP BY l.membresia_id, tm.codigo, l.periodo_inicio,
         l.periodo_fin, tm.libros_fisicos_mes
ORDER BY l.membresia_id;
