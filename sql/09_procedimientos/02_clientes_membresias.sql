USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET time_zone = '+00:00';

-- Ejecutar después de los triggers y antes de las pruebas del bloque.
DELIMITER //

CREATE PROCEDURE sp_clientes_actualizar_rol (
    IN p_usuario_id INT UNSIGNED,
    IN p_rol_id INT UNSIGNED
)
SQL SECURITY INVOKER
BEGIN
    IF p_usuario_id IS NULL OR p_rol_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El usuario y el rol son obligatorios';
    END IF;

    UPDATE usuarios
    SET rol_id = p_rol_id
    WHERE usuario_id = p_usuario_id AND rol_id <> p_rol_id;

    SELECT ROW_COUNT() AS filas_actualizadas;
END //

DELIMITER ;

-- Con los datos iniciales, CALL sp_clientes_actualizar_rol(1, 2)
-- devuelve 1 y el trigger registra el cambio de operador a administrador.
-- Repetir la misma llamada devuelve 0 y conserva una sola entrada.
-- Un usuario inexistente devuelve 0. Una FK inválida en un cambio falla.
