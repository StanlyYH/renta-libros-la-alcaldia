USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET time_zone = '+00:00';

-- Ejecutar tras crear las tablas del bloque.
SELECT
    COUNT(*) AS tablas_del_bloque,
    COUNT(*) = 12 AS cantidad_correcta,
    COALESCE(SUM(ENGINE = 'InnoDB'), 0) = 12 AS motores_correctos,
    COALESCE(SUM(TABLE_COLLATION = 'utf8mb4_unicode_ci'), 0) = 12
        AS colaciones_correctas
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_TYPE = 'BASE TABLE'
  AND TABLE_NAME IN (
      'rentas',
      'detalle_renta',
      'devoluciones',
      'tipos_dano',
      'danos_reportados',
      'multas',
      'pagos',
      'tarifas',
      'reservas',
      'empresas_envio',
      'zonas_cobertura',
      'envios'
  );

-- Ejecutar tras aplicar el archivo de relaciones del bloque.
SELECT COUNT(*) AS claves_foraneas_del_bloque,
       COUNT(*) = 19 AS cantidad_correcta
FROM information_schema.REFERENTIAL_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = DATABASE()
  AND TABLE_NAME IN (
      'rentas',
      'detalle_renta',
      'devoluciones',
      'tipos_dano',
      'danos_reportados',
      'multas',
      'pagos',
      'tarifas',
      'reservas',
      'empresas_envio',
      'zonas_cobertura',
      'envios'
  );
