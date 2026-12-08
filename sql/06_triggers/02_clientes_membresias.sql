USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET time_zone = '+00:00';

DELIMITER //

CREATE TRIGGER trg_clientes_usuarios_after_update
AFTER UPDATE ON usuarios
FOR EACH ROW
BEGIN
    IF OLD.rol_id <> NEW.rol_id THEN
        INSERT INTO bitacora (
            usuario_id, rol_anterior_id, rol_nuevo_id, cuenta_bd, registrado_en
        )
        VALUES (NEW.usuario_id, OLD.rol_id, NEW.rol_id, USER(), UTC_TIMESTAMP());
    END IF;
END //

DELIMITER ;
