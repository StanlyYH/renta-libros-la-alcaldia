USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET time_zone = '+00:00';

-- Prueba de integración: ejecutar UNA sola vez y como script completo
-- en la misma conexión de DBeaver. Deja datos de prueba identificables.
-- Requiere el plan book_basica, el usuario 1 y sp_rentas_registrar.
-- El cliente y el libro de prueba son nuevos; no altera registros existentes.
SET @test_plan = (
    SELECT tipo_membresia_id FROM tipos_membresia
    WHERE BINARY codigo = 'book_basica'
);
START TRANSACTION;

INSERT INTO clientes (nombres, apellidos, correo)
VALUES ('Prueba', 'Renta Stanly', 'prueba.renta.stanly@example.test');
SET @test_cliente = LAST_INSERT_ID();
INSERT INTO membresias (cliente_id, tipo_membresia_id, fecha_inicio, fecha_fin)
VALUES (@test_cliente, @test_plan,
        DATE(UTC_TIMESTAMP() - INTERVAL 6 HOUR),
        DATE_ADD(DATE(UTC_TIMESTAMP() - INTERVAL 6 HOUR), INTERVAL 1 MONTH));
SET @test_membresia = LAST_INSERT_ID();

INSERT INTO editoriales (nombre) VALUES ('PRUEBA_REGISTRO_STANLY_01');
SET @test_editorial = LAST_INSERT_ID();
INSERT INTO idiomas (codigo_iso, nombre)
SELECT 'es', 'Español'
WHERE NOT EXISTS (SELECT 1 FROM idiomas WHERE codigo_iso = 'es');
SET @test_idioma = (SELECT idioma_id FROM idiomas WHERE codigo_iso = 'es');
INSERT INTO ubicaciones (codigo, descripcion)
VALUES ('TST-R01', 'Prueba de registro de rentas');
SET @test_ubicacion = LAST_INSERT_ID();

INSERT INTO estados_copia (codigo, descripcion)
SELECT 'DISPONIBLE', 'Disponible para renta'
WHERE NOT EXISTS (SELECT 1 FROM estados_copia WHERE BINARY codigo = 'DISPONIBLE');
INSERT INTO estados_copia (codigo, descripcion)
SELECT 'RENTADA', 'Ejemplar rentado'
WHERE NOT EXISTS (SELECT 1 FROM estados_copia WHERE BINARY codigo = 'RENTADA');
SET @test_disponible = (SELECT estado_copia_id FROM estados_copia WHERE BINARY codigo = 'DISPONIBLE');

INSERT INTO libros (titulo, editorial_id, idioma_id)
VALUES ('PRUEBA_REGISTRO_STANLY_01', @test_editorial, @test_idioma);
SET @test_libro = LAST_INSERT_ID();
INSERT INTO historial_precios (libro_id, precio_renta, vigente_desde)
VALUES (@test_libro, 75.00, DATE(UTC_TIMESTAMP() - INTERVAL 6 HOUR));
INSERT INTO copias_libro
    (libro_id, codigo_inventario, estado_copia_id, ubicacion_id,
     condicion, fecha_ingreso)
VALUES
    (@test_libro, 'TEST-STANLY-01', @test_disponible, @test_ubicacion,
     'NUEVO', DATE(UTC_TIMESTAMP() - INTERVAL 6 HOUR)),
    (@test_libro, 'TEST-STANLY-02', @test_disponible, @test_ubicacion,
     'NUEVO', DATE(UTC_TIMESTAMP() - INTERVAL 6 HOUR));
COMMIT;

SET @test_copia_1 = (
    SELECT copia_id FROM copias_libro WHERE codigo_inventario = 'TEST-STANLY-01'
);
SET @test_copia_2 = (
    SELECT copia_id FROM copias_libro WHERE codigo_inventario = 'TEST-STANLY-02'
);
CALL sp_rentas_registrar(
    @test_membresia, 1,
    DATE_ADD(DATE(UTC_TIMESTAMP() - INTERVAL 6 HOUR), INTERVAL 7 DAY),
    CONCAT('[', @test_copia_1, ',', @test_copia_2, ']')
);

-- Esperado: una renta, dos ejemplares, L 150.00 y dos copias RENTADA.
SELECT r.renta_id, m.cliente_id, r.membresia_id,
       COUNT(d.detalle_renta_id) AS ejemplares,
       SUM(d.precio_aplicado) AS subtotal_libros,
       SUM(ec.codigo = 'RENTADA') AS copias_rentadas
FROM rentas AS r
JOIN membresias AS m ON m.membresia_id = r.membresia_id
JOIN detalle_renta AS d ON d.renta_id = r.renta_id
JOIN copias_libro AS cp ON cp.copia_id = d.copia_id
JOIN estados_copia AS ec ON ec.estado_copia_id = cp.estado_copia_id
WHERE r.membresia_id = @test_membresia
GROUP BY r.renta_id, m.cliente_id, r.membresia_id;
