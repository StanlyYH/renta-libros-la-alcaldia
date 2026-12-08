USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET time_zone = '+00:00';

CREATE VIEW vw_clientes_membresias_vigentes AS
SELECT m.membresia_id, m.cliente_id, m.tipo_membresia_id,
       t.codigo AS codigo_plan, m.fecha_inicio, m.fecha_fin
FROM membresias AS m
JOIN tipos_membresia AS t ON t.tipo_membresia_id = m.tipo_membresia_id
WHERE m.fecha_inicio <= DATE(UTC_TIMESTAMP() - INTERVAL 6 HOUR)
  AND m.fecha_fin > DATE(UTC_TIMESTAMP() - INTERVAL 6 HOUR);
