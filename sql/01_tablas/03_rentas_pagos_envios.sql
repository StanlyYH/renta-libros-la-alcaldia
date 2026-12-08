-- Bloque 3. Las claves foráneas se aplican desde sql/02_relaciones/.
USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET time_zone = '+00:00';

CREATE TABLE rentas (
    renta_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    membresia_id INT UNSIGNED NOT NULL,
    usuario_id INT UNSIGNED NOT NULL,
    fecha_renta DATETIME NOT NULL,
    activo TINYINT(1) NOT NULL DEFAULT 1,
    fecha_limite_devolucion DATE NOT NULL,
    CONSTRAINT pk_rentas PRIMARY KEY (renta_id),
    INDEX idx_rentas_membresia_id (membresia_id),
    INDEX idx_rentas_usuario_id (usuario_id),
    CONSTRAINT ck_rentas_activo CHECK (activo IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE detalle_renta (
    detalle_renta_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    renta_id INT UNSIGNED NOT NULL,
    copia_id INT UNSIGNED NOT NULL,
    precio_aplicado DECIMAL(10,2) NOT NULL,
    CONSTRAINT pk_detalle_renta PRIMARY KEY (detalle_renta_id),
    CONSTRAINT uq_detalle_renta_renta_id_copia_id UNIQUE (renta_id, copia_id),
    INDEX idx_detalle_renta_copia_id (copia_id),
    CONSTRAINT ck_detalle_renta_precio_aplicado CHECK (precio_aplicado >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE devoluciones (
    devolucion_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    detalle_renta_id INT UNSIGNED NOT NULL,
    fecha_devolucion DATETIME NOT NULL,
    CONSTRAINT pk_devoluciones PRIMARY KEY (devolucion_id),
    CONSTRAINT uq_devoluciones_detalle_renta_id UNIQUE (detalle_renta_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE tipos_dano (
    tipo_dano_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(80) NOT NULL,
    CONSTRAINT pk_tipos_dano PRIMARY KEY (tipo_dano_id),
    CONSTRAINT uq_tipos_dano_nombre UNIQUE (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE danos_reportados (
    dano_reportado_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    devolucion_id INT UNSIGNED NOT NULL,
    tipo_dano_id INT UNSIGNED NOT NULL,
    observacion VARCHAR(255) NULL DEFAULT NULL,
    CONSTRAINT pk_danos_reportados PRIMARY KEY (dano_reportado_id),
    INDEX idx_danos_reportados_devolucion_id (devolucion_id),
    INDEX idx_danos_reportados_tipo_dano_id (tipo_dano_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE multas (
    multa_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    detalle_renta_id INT UNSIGNED NULL DEFAULT NULL,
    dano_reportado_id INT UNSIGNED NULL DEFAULT NULL,
    monto DECIMAL(10,2) NOT NULL,
    activo TINYINT(1) NOT NULL DEFAULT 1,
    CONSTRAINT pk_multas PRIMARY KEY (multa_id),
    INDEX idx_multas_detalle_renta_id (detalle_renta_id),
    INDEX idx_multas_dano_reportado_id (dano_reportado_id),
    CONSTRAINT ck_multas_origen CHECK ((detalle_renta_id IS NOT NULL AND dano_reportado_id IS NULL)
            OR (detalle_renta_id IS NULL AND dano_reportado_id IS NOT NULL)),
    CONSTRAINT ck_multas_monto CHECK (monto > 0),
    CONSTRAINT ck_multas_activo CHECK (activo IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE pagos (
    pago_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    renta_id INT UNSIGNED NOT NULL,
    metodo_pago_id INT UNSIGNED NOT NULL,
    fecha_pago DATETIME NOT NULL,
    monto DECIMAL(10,2) NOT NULL,
    activo TINYINT(1) NOT NULL DEFAULT 1,
    CONSTRAINT pk_pagos PRIMARY KEY (pago_id),
    INDEX idx_pagos_renta_id (renta_id),
    INDEX idx_pagos_metodo_pago_id (metodo_pago_id),
    CONSTRAINT ck_pagos_monto CHECK (monto > 0),
    CONSTRAINT ck_pagos_activo CHECK (activo IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE tarifas (
    tarifa_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    tipo_membresia_id INT UNSIGNED NOT NULL,
    importe DECIMAL(10,2) NOT NULL,
    vigente_desde DATE NOT NULL,
    activo TINYINT(1) NOT NULL DEFAULT 1,
    CONSTRAINT pk_tarifas PRIMARY KEY (tarifa_id),
    CONSTRAINT uq_tarifas_tipo_membresia_id_vigente_desde UNIQUE (tipo_membresia_id, vigente_desde),
    CONSTRAINT ck_tarifas_importe CHECK (importe >= 0),
    CONSTRAINT ck_tarifas_activo CHECK (activo IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE reservas (
    reserva_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    cliente_id INT UNSIGNED NOT NULL,
    libro_id INT UNSIGNED NOT NULL,
    fecha_reserva DATETIME NOT NULL,
    fecha_vencimiento DATETIME NULL DEFAULT NULL,
    estado VARCHAR(12) NOT NULL DEFAULT 'PENDIENTE',
    CONSTRAINT pk_reservas PRIMARY KEY (reserva_id),
    INDEX idx_reservas_cliente_id (cliente_id),
    INDEX idx_reservas_libro_id (libro_id),
    CONSTRAINT ck_reservas_estado CHECK (estado IN ('PENDIENTE', 'ATENDIDA', 'CANCELADA', 'VENCIDA'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE empresas_envio (
    empresa_envio_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    activo TINYINT(1) NOT NULL DEFAULT 1,
    CONSTRAINT pk_empresas_envio PRIMARY KEY (empresa_envio_id),
    CONSTRAINT uq_empresas_envio_nombre UNIQUE (nombre),
    CONSTRAINT ck_empresas_envio_activo CHECK (activo IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE zonas_cobertura (
    zona_cobertura_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    empresa_envio_id INT UNSIGNED NOT NULL,
    municipio_id INT UNSIGNED NOT NULL,
    activo TINYINT(1) NOT NULL DEFAULT 1,
    CONSTRAINT pk_zonas_cobertura PRIMARY KEY (zona_cobertura_id),
    CONSTRAINT uq_zonas_cobertura_empresa_envio_id_municipio_id UNIQUE (empresa_envio_id, municipio_id),
    INDEX idx_zonas_cobertura_municipio_id (municipio_id),
    CONSTRAINT ck_zonas_cobertura_activo CHECK (activo IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE envios (
    envio_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    renta_id INT UNSIGNED NOT NULL,
    direccion_id INT UNSIGNED NOT NULL,
    zona_cobertura_id INT UNSIGNED NOT NULL,
    tipo_envio VARCHAR(12) NOT NULL,
    fecha_registro DATETIME NOT NULL,
    estado VARCHAR(14) NOT NULL DEFAULT 'PENDIENTE',
    cargo_aplicado DECIMAL(10,2) NOT NULL,
    activo TINYINT(1) NOT NULL DEFAULT 1,
    CONSTRAINT pk_envios PRIMARY KEY (envio_id),
    INDEX idx_envios_renta_id (renta_id),
    INDEX idx_envios_direccion_id (direccion_id),
    INDEX idx_envios_zona_cobertura_id (zona_cobertura_id),
    CONSTRAINT ck_envios_tipo_envio CHECK (tipo_envio IN ('ENTREGA', 'RECOLECCION')),
    CONSTRAINT ck_envios_estado CHECK (estado IN ('PENDIENTE', 'EN_CAMINO', 'COMPLETADO', 'CANCELADO')),
    CONSTRAINT ck_envios_cargo_aplicado CHECK (cargo_aplicado >= 0),
    CONSTRAINT ck_envios_activo CHECK (activo IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
