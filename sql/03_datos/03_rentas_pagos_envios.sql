USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET time_zone = '+00:00';

-- Primera carga del bloque. Datos de ejemplo.
-- Planes del bloque 02: 1 BookBásica, 2 BookPlus, 3 BookPremium.
START TRANSACTION;

INSERT INTO tipos_dano (tipo_dano_id, nombre)
VALUES
    (1, 'Portada rota'),
    (2, 'Páginas faltantes'),
    (3, 'Manchas');

INSERT INTO empresas_envio (empresa_envio_id, nombre)
VALUES
    (1, 'Forza'),
    (2, 'C807 Express'),
    (3, 'Cargo Expreso');

INSERT INTO tarifas (
    tarifa_id, tipo_membresia_id, importe, vigente_desde
)
VALUES
    (1, 1, 300.00, '2025-12-01'),
    (2, 2, 600.00, '2025-12-01'),
    (3, 3, 1000.00, '2025-12-01');

COMMIT;

SELECT
    (SELECT COUNT(*) FROM tipos_dano) AS tipos_dano,
    (SELECT COUNT(*) FROM empresas_envio) AS empresas_envio,
    (SELECT COUNT(*) FROM tarifas) AS tarifas;
