-- Ejecutar como administrador de MariaDB después de instalar las rutinas base.
-- La cuenta definidora queda bloqueada para conexiones directas.
-- No crea la cuenta operativa ni cambia los permisos de cuentas de desarrollo.

CREATE USER IF NOT EXISTS 'la_alcaldia_rutinas'@'localhost' ACCOUNT LOCK;
ALTER USER 'la_alcaldia_rutinas'@'localhost' ACCOUNT LOCK;

USE renta_libros_la_alcaldia;

GRANT SELECT (cliente_id, activo) ON clientes TO 'la_alcaldia_rutinas'@'localhost';
GRANT SELECT (usuario_id, activo) ON usuarios TO 'la_alcaldia_rutinas'@'localhost';
GRANT SELECT ON membresias TO 'la_alcaldia_rutinas'@'localhost';
GRANT SELECT ON tipos_membresia TO 'la_alcaldia_rutinas'@'localhost';
GRANT SELECT ON libros TO 'la_alcaldia_rutinas'@'localhost';
GRANT SELECT ON historial_precios TO 'la_alcaldia_rutinas'@'localhost';
GRANT SELECT ON estados_copia TO 'la_alcaldia_rutinas'@'localhost';
GRANT SELECT ON tipos_dano TO 'la_alcaldia_rutinas'@'localhost';
GRANT SELECT, INSERT ON rentas TO 'la_alcaldia_rutinas'@'localhost';
GRANT SELECT, INSERT ON detalle_renta TO 'la_alcaldia_rutinas'@'localhost';
GRANT SELECT, INSERT ON devoluciones TO 'la_alcaldia_rutinas'@'localhost';
GRANT INSERT ON danos_reportados TO 'la_alcaldia_rutinas'@'localhost';
GRANT SELECT, UPDATE (estado_copia_id) ON copias_libro TO 'la_alcaldia_rutinas'@'localhost';

SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET SESSION sql_mode =
    'IGNORE_SPACE,STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION';

DELIMITER //

CREATE OR REPLACE DEFINER='la_alcaldia_rutinas'@'localhost' PROCEDURE sp_devoluciones_registrar (
    IN p_detalle_renta_id INT UNSIGNED,
    IN p_tipo_dano_id INT UNSIGNED,
    IN p_observacion VARCHAR(255)
)
SQL SECURITY DEFINER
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

CREATE OR REPLACE DEFINER='la_alcaldia_rutinas'@'localhost' PROCEDURE sp_rentas_registrar (
    IN p_membresia_id INT UNSIGNED,
    IN p_usuario_id INT UNSIGNED,
    IN p_fecha_limite DATE,
    IN p_copias LONGTEXT
)
SQL SECURITY DEFINER
BEGIN
    DECLARE v_fin INTEGER DEFAULT 0;
    DECLARE v_copia INT UNSIGNED;
    DECLARE v_libro INT UNSIGNED;
    DECLARE v_estado VARCHAR(12);
    DECLARE v_activo_copia TINYINT;
    DECLARE v_activo_libro TINYINT;
    DECLARE v_rentada INT UNSIGNED;
    DECLARE v_precio DECIMAL(10,2);
    DECLARE v_cant INT;
    DECLARE v_distintos INT;
    DECLARE v_usados INT;
    DECLARE v_cupo INT;
    DECLARE v_cliente_activo TINYINT;
    DECLARE v_usuario_activo TINYINT;
    DECLARE v_inicio DATE;
    DECLARE v_fin_membresia DATE;
    DECLARE v_local DATE;
    DECLARE v_ahora DATETIME;
    DECLARE v_indice INT;
    DECLARE v_periodo INT;
    DECLARE v_periodo_inicio DATE;
    DECLARE v_periodo_fin DATE;
    DECLARE v_renta_id INT UNSIGNED;
    DECLARE v_pendientes INT;
    DECLARE cur CURSOR FOR
        SELECT jt.copia_id
        FROM JSON_TABLE(p_copias, '$[*]'
             COLUMNS (copia_id INT UNSIGNED PATH '$'
                      ERROR ON EMPTY ERROR ON ERROR)) AS jt
        ORDER BY jt.copia_id;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_membresia_id IS NULL OR p_usuario_id IS NULL OR p_fecha_limite IS NULL
       OR p_copias IS NULL OR JSON_VALID(p_copias) <> 1
       OR JSON_TYPE(p_copias) <> 'ARRAY' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Parametros de renta invalidos';
    END IF;
    SELECT COUNT(*), COUNT(DISTINCT jt.copia_id),
           SUM(jt.copia_id IS NULL OR jt.copia_id = 0)
      INTO v_cant, v_distintos, v_pendientes
    FROM JSON_TABLE(p_copias, '$[*]'
         COLUMNS (copia_id INT UNSIGNED PATH '$'
                  ERROR ON EMPTY ERROR ON ERROR)) AS jt;
    IF v_cant = 0 OR v_cant <> v_distintos OR v_pendientes > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lista de copias vacia o repetida';
    END IF;

    START TRANSACTION;
    SET v_ahora = UTC_TIMESTAMP();
    SET v_local = DATE(v_ahora - INTERVAL 6 HOUR);
    IF p_fecha_limite < v_local THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Fecha limite anterior a la renta';
    END IF;
    BEGIN
        DECLARE EXIT HANDLER FOR NOT FOUND
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Membresia o usuario inexistente';
        SELECT m.fecha_inicio, m.fecha_fin, tm.libros_fisicos_mes,
               c.activo, u.activo
          INTO v_inicio, v_fin_membresia, v_cupo,
               v_cliente_activo, v_usuario_activo
        FROM membresias AS m
        JOIN clientes AS c ON c.cliente_id = m.cliente_id
        JOIN tipos_membresia AS tm
          ON tm.tipo_membresia_id = m.tipo_membresia_id
        JOIN usuarios AS u ON u.usuario_id = p_usuario_id
        WHERE m.membresia_id = p_membresia_id
        FOR UPDATE;
    END;
    IF v_cliente_activo <> 1 OR v_usuario_activo <> 1
       OR v_local < v_inicio OR v_local >= v_fin_membresia THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Membresia no vigente o cuenta inactiva';
    END IF;
    SET v_indice = (YEAR(v_local) - YEAR(v_inicio)) * 12
                 + MONTH(v_local) - MONTH(v_inicio);
    SET v_periodo = v_indice -
        (DATE_ADD(v_inicio, INTERVAL v_indice MONTH) > v_local);
    SET v_periodo_inicio = DATE_ADD(v_inicio, INTERVAL v_periodo MONTH);
    SET v_periodo_fin = LEAST(v_fin_membresia,
                             DATE_ADD(v_inicio, INTERVAL (v_periodo + 1) MONTH));
    SELECT COUNT(*) INTO v_usados
    FROM detalle_renta AS d
    JOIN rentas AS r ON r.renta_id = d.renta_id
    WHERE r.membresia_id = p_membresia_id AND r.activo = 1
      AND DATE(r.fecha_renta - INTERVAL 6 HOUR) >= v_periodo_inicio
      AND DATE(r.fecha_renta - INTERVAL 6 HOUR) < v_periodo_fin;
    IF v_usados + v_cant > v_cupo THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cupo mensual insuficiente';
    END IF;
    BEGIN
        DECLARE EXIT HANDLER FOR NOT FOUND
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Falta estado RENTADA';
        SELECT estado_copia_id INTO v_rentada
        FROM estados_copia WHERE BINARY codigo = 'RENTADA' LIMIT 1;
    END;
    INSERT INTO rentas (membresia_id, usuario_id, fecha_renta, fecha_limite_devolucion)
    VALUES (p_membresia_id, p_usuario_id, v_ahora, p_fecha_limite);
    SET v_renta_id = LAST_INSERT_ID();

    OPEN cur;
    copias: LOOP
        SET v_fin = 0;
        BEGIN
            DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = 1;
            FETCH cur INTO v_copia;
        END;
        IF v_fin = 1 THEN LEAVE copias; END IF;
        BEGIN
            DECLARE EXIT HANDLER FOR NOT FOUND
                SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Copia inexistente';
            SELECT cp.libro_id, ec.codigo, cp.activo, l.activo
              INTO v_libro, v_estado, v_activo_copia, v_activo_libro
            FROM copias_libro AS cp
            JOIN estados_copia AS ec ON ec.estado_copia_id = cp.estado_copia_id
            JOIN libros AS l ON l.libro_id = cp.libro_id
            WHERE cp.copia_id = v_copia FOR UPDATE;
        END;
        IF v_estado <> 'DISPONIBLE' OR v_activo_copia <> 1 OR v_activo_libro <> 1 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Copia no disponible';
        END IF;
        BEGIN
            DECLARE EXIT HANDLER FOR NOT FOUND
                SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Libro sin precio vigente';
            SELECT precio_renta INTO v_precio
            FROM historial_precios
            WHERE libro_id = v_libro AND activo = 1
              AND vigente_desde <= v_local
            ORDER BY vigente_desde DESC LIMIT 1;
        END;
        INSERT INTO detalle_renta (renta_id, copia_id, precio_aplicado)
        VALUES (v_renta_id, v_copia, v_precio);
        UPDATE copias_libro SET estado_copia_id = v_rentada
        WHERE copia_id = v_copia;
    END LOOP;
    CLOSE cur;
    COMMIT;
    SELECT v_renta_id AS renta_id, v_cant AS ejemplares, v_local AS fecha_local;
END //

DELIMITER ;

GRANT EXECUTE ON PROCEDURE sp_devoluciones_registrar TO 'la_alcaldia_rutinas'@'localhost';
GRANT EXECUTE ON PROCEDURE sp_rentas_registrar TO 'la_alcaldia_rutinas'@'localhost';

SELECT ROUTINE_NAME, DEFINER, SECURITY_TYPE
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'renta_libros_la_alcaldia'
  AND ROUTINE_TYPE = 'PROCEDURE'
  AND ROUTINE_NAME IN ('sp_devoluciones_registrar', 'sp_rentas_registrar')
ORDER BY ROUTINE_NAME;
