USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET time_zone = '+00:00';

-- Ejecutar con los datos iniciales del bloque. Cada columna de control debe dar 1.
SET @fecha_local = DATE('2026-01-15');

SELECT
    (SELECT @fecha_local >= fecha_inicio AND @fecha_local < fecha_fin
     FROM membresias WHERE membresia_id = 1) AS vigente,
    (SELECT @fecha_local >= fecha_fin
     FROM membresias WHERE membresia_id = 2) AS vencida,
    (SELECT DATE('2026-01-01') >= fecha_inicio AND DATE('2026-01-01') < fecha_fin
     FROM membresias WHERE membresia_id = 1) AS inicio_incluido,
    (SELECT DATE('2026-02-01') >= fecha_fin
     FROM membresias WHERE membresia_id = 1) AS fin_excluido,
    (SELECT DATE(TIMESTAMP('2026-02-01 02:00:00') - INTERVAL 6 HOUR) >= fecha_inicio
            AND DATE(TIMESTAMP('2026-02-01 02:00:00') - INTERVAL 6 HOUR) < fecha_fin
     FROM membresias WHERE membresia_id = 1) AS vigente_en_dia_local,
    (SELECT COUNT(*) = 1
     FROM clientes AS c
     WHERE c.cliente_id = 3
       AND NOT EXISTS (SELECT 1 FROM membresias AS m WHERE m.cliente_id = c.cliente_id)
    ) AS cliente_sin_membresia;

SELECT
    (SELECT d.cliente_id = m.cliente_id AND d.municipio_id = 1
     FROM membresias AS m JOIN direcciones AS d ON d.direccion_id = 1
     WHERE m.membresia_id = 1) AS direccion_del_titular,
    (SELECT d.cliente_id <> m.cliente_id AND d.municipio_id = 2
     FROM membresias AS m JOIN direcciones AS d ON d.direccion_id = 2
     WHERE m.membresia_id = 1) AS direccion_de_otro_cliente;

START TRANSACTION;
SET @inicio_prueba_utc = UTC_TIMESTAMP();
SET @auditorias_antes = (SELECT COUNT(*) FROM bitacora WHERE usuario_id = 1);

-- Debe devolver 1 fila actualizada.
CALL sp_clientes_actualizar_rol(1, 2);

SELECT (SELECT rol_id = 2 FROM usuarios WHERE usuario_id = 1) AS rol_actualizado,
       (SELECT COUNT(*) = @auditorias_antes + 1 FROM bitacora
        WHERE usuario_id = 1) AS una_auditoria,
       EXISTS (
           SELECT 1 FROM bitacora WHERE usuario_id = 1
             AND rol_anterior_id = 1 AND rol_nuevo_id = 2
             AND cuenta_bd = USER() AND registrado_en >= @inicio_prueba_utc
       ) AS auditoria_correcta;

-- Debe devolver 0 y conservar el conteo; cambiar otro campo tampoco genera auditoría.
CALL sp_clientes_actualizar_rol(1, 2);
UPDATE usuarios SET nombre = 'Elena Soto (prueba)' WHERE usuario_id = 1;
SELECT COUNT(*) = @auditorias_antes + 1 AS sin_auditoria_adicional
FROM bitacora WHERE usuario_id = 1;
ROLLBACK;

SELECT (SELECT rol_id = 1 FROM usuarios WHERE usuario_id = 1) AS rol_restaurado,
       (SELECT COUNT(*) = @auditorias_antes FROM bitacora WHERE usuario_id = 1)
       AS auditoria_revertida;
