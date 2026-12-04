USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET time_zone = '+00:00';

CREATE SQL SECURITY INVOKER VIEW vw_rentas_tarifas_vigentes AS
SELECT
    tm.tipo_membresia_id,
    tm.codigo AS plan,
    tm.nombre,
    t.importe AS cuota_mensual_hnl,
    t.vigente_desde,
    tm.libros_fisicos_mes,
    tm.envio_ida,
    tm.envio_vuelta
FROM tarifas AS t
JOIN tipos_membresia AS tm
    ON tm.tipo_membresia_id = t.tipo_membresia_id
WHERE t.activo = 1
  AND t.vigente_desde = (
      SELECT MAX(t2.vigente_desde)
      FROM tarifas AS t2
      WHERE t2.tipo_membresia_id = t.tipo_membresia_id
        AND t2.activo = 1
        AND t2.vigente_desde <= DATE(UTC_TIMESTAMP() - INTERVAL 6 HOUR)
  );
