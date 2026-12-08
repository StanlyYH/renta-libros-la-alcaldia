USE renta_libros_la_alcaldia;
-- Prueba aislada: membresia del 31-01 al 30-04, cupo de dos ejemplares.
-- No inserta filas. Los limites mensuales se calculan desde 31-01:
-- 31-01/28-02, 28-02/31-03 y 31-03/30-04 (fin exclusivo).
WITH casos AS (
    SELECT DATE('2026-02-27') AS fecha_local
    UNION ALL SELECT DATE('2026-02-28')
    UNION ALL SELECT DATE('2026-03-30')
    UNION ALL SELECT DATE('2026-03-31')
), membresia AS (
    SELECT DATE('2026-01-31') AS fecha_inicio,
           DATE('2026-04-30') AS fecha_fin, 2 AS cupo
), ejemplares AS (
    SELECT DATE('2026-01-31') AS fecha_renta_local, 1 AS renta_activa
    UNION ALL SELECT DATE('2026-02-27'), 1
    UNION ALL SELECT DATE('2026-02-28'), 1
    UNION ALL SELECT DATE('2026-03-30'), 1
    UNION ALL SELECT DATE('2026-02-28'), 0
), indices AS (
    SELECT c.fecha_local, m.fecha_inicio, m.fecha_fin, m.cupo,
           (YEAR(c.fecha_local) - YEAR(m.fecha_inicio)) * 12
             + MONTH(c.fecha_local) - MONTH(m.fecha_inicio) AS indice
    FROM casos AS c CROSS JOIN membresia AS m
), periodos AS (
    SELECT i.*,
           i.indice - CASE WHEN DATE_ADD(i.fecha_inicio,
                                INTERVAL i.indice MONTH) > i.fecha_local
                           THEN 1 ELSE 0 END AS numero_periodo
    FROM indices AS i
), limites AS (
    SELECT p.fecha_local, p.cupo,
           DATE_ADD(p.fecha_inicio,
                    INTERVAL p.numero_periodo MONTH) AS periodo_inicio,
           LEAST(p.fecha_fin, DATE_ADD(p.fecha_inicio,
                    INTERVAL (p.numero_periodo + 1) MONTH)) AS periodo_fin
    FROM periodos AS p
)
SELECT l.fecha_local, l.periodo_inicio, l.periodo_fin, l.cupo,
       COUNT(e.fecha_renta_local) AS ejemplares_rentados,
       l.cupo - COUNT(e.fecha_renta_local) AS disponibles
FROM limites AS l
LEFT JOIN ejemplares AS e
    ON e.renta_activa = 1
   AND e.fecha_renta_local >= l.periodo_inicio
   AND e.fecha_renta_local < l.periodo_fin
   AND e.fecha_renta_local <= l.fecha_local
GROUP BY l.fecha_local, l.periodo_inicio, l.periodo_fin, l.cupo
ORDER BY l.fecha_local;
