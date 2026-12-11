USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET time_zone = '+00:00';

DELIMITER //

CREATE OR REPLACE PROCEDURE sp_rentas_consultar_ejemplar (
    IN p_codigo_inventario VARCHAR(20)
)
SQL SECURITY INVOKER
READS SQL DATA
BEGIN
    IF p_codigo_inventario IS NULL OR TRIM(p_codigo_inventario) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El codigo de inventario es obligatorio';
    END IF;

    SELECT cp.codigo_inventario, ec.codigo AS estado
    FROM copias_libro AS cp
    JOIN estados_copia AS ec ON ec.estado_copia_id = cp.estado_copia_id
    WHERE cp.codigo_inventario = TRIM(p_codigo_inventario);
END //

CREATE OR REPLACE PROCEDURE sp_rentas_eliminar_tipo_dano (
    IN p_tipo_dano_id INT UNSIGNED
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
BEGIN
    IF p_tipo_dano_id IS NULL OR p_tipo_dano_id = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El ID del tipo de dano es obligatorio';
    END IF;

    -- La FK de danos_reportados impide eliminar tipos presentes en el historial.
    DELETE FROM tipos_dano
    WHERE tipo_dano_id = p_tipo_dano_id;

    SELECT ROW_COUNT() AS filas_eliminadas;
END //

DELIMITER ;
