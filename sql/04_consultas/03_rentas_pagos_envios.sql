USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET time_zone = '+00:00';

-- Cuotas mensuales vigentes y beneficios de cada plan.
SELECT
    plan,
    nombre,
    cuota_mensual_hnl,
    vigente_desde,
    libros_fisicos_mes,
    envio_ida,
    envio_vuelta
FROM vw_rentas_tarifas_vigentes
ORDER BY tipo_membresia_id;
