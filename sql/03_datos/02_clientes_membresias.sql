USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET time_zone = '+00:00';

-- Datos ficticios para una base vacía; IDs de referencia del bloque 02.
-- Los comentarios se insertan en pruebas con un libro provisto por Catálogo.
-- La bitácora se llena al ejecutar cambios de rol tras instalar el trigger.
START TRANSACTION;

INSERT INTO departamentos (departamento_id, nombre)
VALUES (1, 'Francisco Morazán'), (2, 'Cortés');

INSERT INTO municipios (municipio_id, departamento_id, nombre)
VALUES (1, 1, 'Distrito Central'), (2, 2, 'San Pedro Sula');

INSERT INTO clientes (cliente_id, nombres, apellidos, correo)
VALUES (1, 'Ana', 'Pineda', 'ana@example.test'),
       (2, 'Luis', 'Reyes', 'luis@example.test'),
       (3, 'Sara', 'López', NULL);

INSERT INTO direcciones (direccion_id, cliente_id, municipio_id, detalle)
VALUES (1, 1, 1, 'Barrio Centro, casa 10'),
       (2, 2, 2, 'Barrio Centro, casa 20');

INSERT INTO tipos_membresia (
    tipo_membresia_id, codigo, nombre, libros_fisicos_mes, biblioteca_digital,
    lector_digital, libros_digitales_mes, envio_ida, envio_vuelta
)
VALUES (1, 'book_basica', 'BookBásica', 2, 0, 0, NULL, 0, 0),
       (2, 'book_plus', 'BookPlus', 5, 1, 0, NULL, 1, 0),
       (3, 'book_premium', 'BookPremium', 10, 1, 1, 10, 1, 1);

INSERT INTO membresias (membresia_id, cliente_id, tipo_membresia_id, fecha_inicio, fecha_fin)
VALUES (1, 1, 1, '2026-01-01', '2026-02-01'),
       (2, 2, 2, '2025-12-01', '2026-01-01');

INSERT INTO roles (rol_id, codigo, nombre)
VALUES (1, 'operador', 'Operador'), (2, 'administrador', 'Administrador');

INSERT INTO usuarios (usuario_id, rol_id, nombre, correo, contrasena_hash)
VALUES (1, 1, 'Elena Soto', 'elena@example.test', 'hash_ficticio_no_utilizable');

INSERT INTO incidencias_cliente (cliente_id, descripcion, registrado_en)
VALUES (1, 'Solicitó corregir su teléfono', '2026-01-10 16:00:00');

INSERT INTO metodos_pago (metodo_pago_id, codigo, nombre)
VALUES (1, 'efectivo', 'Efectivo'), (2, 'tarjeta', 'Tarjeta');

COMMIT;
