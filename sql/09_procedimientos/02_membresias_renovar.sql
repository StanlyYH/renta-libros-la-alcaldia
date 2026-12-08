USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

-- La cuenta que llama abre la transacción y decide si confirma o revierte.
DELIMITER //
CREATE PROCEDURE sp_membresias_renovar (
    IN p_cliente_id INT UNSIGNED,
    IN p_tipo_membresia_id INT UNSIGNED,
    IN p_fecha_inicio DATE,
    IN p_fecha_fin DATE
)
SQL SECURITY INVOKER
BEGIN
    DECLARE v_cliente_id INT UNSIGNED DEFAULT NULL;
    DECLARE v_membresia_anterior INT UNSIGNED DEFAULT NULL;
    DECLARE v_plan_anterior INT UNSIGNED;
    DECLARE v_fin_anterior DATE;
    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_membresia_anterior = NULL;

    IF @@in_transaction = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Ejecuta START TRANSACTION antes de renovar';
    END IF;

    IF p_cliente_id IS NULL OR p_fecha_inicio IS NULL
       OR p_fecha_fin IS NULL OR p_fecha_fin <= p_fecha_inicio THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Datos de renovacion invalidos';
    END IF;

    SELECT cliente_id INTO v_cliente_id
    FROM clientes
    WHERE cliente_id = p_cliente_id
    FOR UPDATE;

    IF v_cliente_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cliente inexistente';
    END IF;

    SELECT membresia_id, tipo_membresia_id, fecha_fin
      INTO v_membresia_anterior, v_plan_anterior, v_fin_anterior
    FROM membresias
    WHERE cliente_id = v_cliente_id
    ORDER BY fecha_fin DESC, membresia_id DESC
    LIMIT 1
    FOR UPDATE;

    IF v_membresia_anterior IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El cliente no tiene una membresia para renovar';
    END IF;

    IF p_fecha_inicio <= v_fin_anterior THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El inicio debe ser posterior al fin anterior';
    END IF;

    INSERT INTO membresias
        (cliente_id, tipo_membresia_id, fecha_inicio, fecha_fin)
    VALUES
        (v_cliente_id, COALESCE(p_tipo_membresia_id, v_plan_anterior),
         p_fecha_inicio, p_fecha_fin);

    SELECT LAST_INSERT_ID() AS membresia_nueva_id,
           v_membresia_anterior AS membresia_anterior_id;
END//
DELIMITER ;
