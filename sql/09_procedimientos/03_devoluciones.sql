USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET time_zone = '+00:00';

-- Recibe un ejemplar; NULL indica devolución sin daño.
-- El estado se cambia junto con la devolución en una sola transacción.
-- Toda devolución operativa debe registrarse por este procedimiento.
DELIMITER //
CREATE PROCEDURE sp_devoluciones_registrar (
    IN p_detalle_renta_id INT UNSIGNED,
    IN p_tipo_dano_id INT UNSIGNED,
    IN p_observacion VARCHAR(255)
)
SQL SECURITY INVOKER
BEGIN
    DECLARE v_copia_id INT UNSIGNED;
    DECLARE v_codigo VARCHAR(12);
    DECLARE v_estado_id INT UNSIGNED;
    DECLARE v_devolucion_id INT UNSIGNED;
    DECLARE v_tipo_existe INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_detalle_renta_id IS NULL OR p_detalle_renta_id = 0
       OR (p_tipo_dano_id IS NULL AND p_observacion IS NOT NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Parametros de devolucion invalidos';
    END IF;

    START TRANSACTION;
    BEGIN
        DECLARE EXIT HANDLER FOR NOT FOUND
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Detalle de renta inexistente';
        SELECT d.copia_id, ec.codigo INTO v_copia_id, v_codigo
        FROM detalle_renta AS d
        JOIN copias_libro AS cp ON cp.copia_id = d.copia_id
        JOIN estados_copia AS ec ON ec.estado_copia_id = cp.estado_copia_id
        WHERE d.detalle_renta_id = p_detalle_renta_id
        FOR UPDATE;
    END;
    IF EXISTS (SELECT 1 FROM devoluciones
               WHERE detalle_renta_id = p_detalle_renta_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ejemplar ya devuelto';
    END IF;
    IF BINARY v_codigo <> 'RENTADA' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ejemplar no esta rentado';
    END IF;
    IF p_tipo_dano_id IS NOT NULL THEN
        SELECT COUNT(*) INTO v_tipo_existe FROM tipos_dano
        WHERE tipo_dano_id = p_tipo_dano_id;
        IF v_tipo_existe <> 1 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo de dano inexistente';
        END IF;
    END IF;
    BEGIN
        DECLARE EXIT HANDLER FOR NOT FOUND
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Falta estado de devolucion';
        SELECT estado_copia_id INTO v_estado_id
        FROM estados_copia
        WHERE BINARY codigo = IF(p_tipo_dano_id IS NULL, 'DISPONIBLE', 'DANADA')
        LIMIT 1;
    END;

    INSERT INTO devoluciones (detalle_renta_id, fecha_devolucion)
    VALUES (p_detalle_renta_id, UTC_TIMESTAMP());
    SET v_devolucion_id = LAST_INSERT_ID();
    IF p_tipo_dano_id IS NOT NULL THEN
        INSERT INTO danos_reportados (devolucion_id, tipo_dano_id, observacion)
        VALUES (v_devolucion_id, p_tipo_dano_id, p_observacion);
    END IF;
    UPDATE copias_libro SET estado_copia_id = v_estado_id
    WHERE copia_id = v_copia_id;
    COMMIT;
    SELECT v_devolucion_id AS devolucion_id,
           v_copia_id AS copia_id,
           IF(p_tipo_dano_id IS NULL, 'DISPONIBLE', 'DANADA') AS estado_final;
END //
DELIMITER ;
