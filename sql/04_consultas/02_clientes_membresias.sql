USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET time_zone = '+00:00';

-- 1. Períodos de membresía de un cliente y vigencia en una fecha local.
SET @fecha_operacion = '2026-01-15';
SET @cliente_consulta = 1;

SELECT m.membresia_id, t.codigo, m.fecha_inicio, m.fecha_fin,
       m.fecha_inicio <= @fecha_operacion AND @fecha_operacion < m.fecha_fin AS vigente
FROM membresias AS m
JOIN tipos_membresia AS t ON t.tipo_membresia_id = m.tipo_membresia_id
WHERE m.cliente_id = @cliente_consulta
ORDER BY m.fecha_inicio, m.membresia_id;

-- 2. Destinos activos de un cliente, con municipio y departamento.
SELECT d.direccion_id, d.detalle, m.nombre AS municipio, p.nombre AS departamento
FROM direcciones AS d
JOIN municipios AS m ON m.municipio_id = d.municipio_id
JOIN departamentos AS p ON p.departamento_id = m.departamento_id
WHERE d.cliente_id = @cliente_consulta AND d.activo = 1
ORDER BY d.direccion_id;

-- 3. Historial de cambios de rol del usuario de ejemplo.
SELECT b.bitacora_id, b.usuario_id, a.codigo AS rol_anterior,
       n.codigo AS rol_nuevo, b.cuenta_bd, b.registrado_en
FROM bitacora AS b
JOIN roles AS a ON a.rol_id = b.rol_anterior_id
JOIN roles AS n ON n.rol_id = b.rol_nuevo_id
WHERE b.usuario_id = 1
ORDER BY b.registrado_en DESC, b.bitacora_id DESC;
