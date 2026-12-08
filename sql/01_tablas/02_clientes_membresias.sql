USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET time_zone = '+00:00';

CREATE TABLE departamentos (
    departamento_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(80) NOT NULL,
    CONSTRAINT pk_departamentos PRIMARY KEY (departamento_id),
    CONSTRAINT uq_departamentos_nombre UNIQUE (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE municipios (
    municipio_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    departamento_id INT UNSIGNED NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    CONSTRAINT pk_municipios PRIMARY KEY (municipio_id),
    CONSTRAINT uq_municipios_departamento_id_nombre UNIQUE (departamento_id, nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE clientes (
    cliente_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nombres VARCHAR(100) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    correo VARCHAR(254) NULL DEFAULT NULL,
    telefono VARCHAR(25) NULL DEFAULT NULL,
    activo TINYINT(1) NOT NULL DEFAULT 1,
    CONSTRAINT pk_clientes PRIMARY KEY (cliente_id),
    CONSTRAINT ck_clientes_activo CHECK (activo IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE direcciones (
    direccion_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    cliente_id INT UNSIGNED NOT NULL,
    municipio_id INT UNSIGNED NOT NULL,
    detalle VARCHAR(255) NOT NULL,
    activo TINYINT(1) NOT NULL DEFAULT 1,
    CONSTRAINT pk_direcciones PRIMARY KEY (direccion_id),
    CONSTRAINT ck_direcciones_activo CHECK (activo IN (0, 1)),
    INDEX idx_direcciones_cliente_id (cliente_id),
    INDEX idx_direcciones_municipio_id (municipio_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE tipos_membresia (
    tipo_membresia_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo VARCHAR(30) NOT NULL,
    nombre VARCHAR(60) NOT NULL,
    libros_fisicos_mes SMALLINT UNSIGNED NOT NULL,
    biblioteca_digital TINYINT(1) NOT NULL DEFAULT 0,
    lector_digital TINYINT(1) NOT NULL DEFAULT 0,
    libros_digitales_mes SMALLINT UNSIGNED NULL DEFAULT NULL,
    envio_ida TINYINT(1) NOT NULL DEFAULT 0,
    envio_vuelta TINYINT(1) NOT NULL DEFAULT 0,
    CONSTRAINT pk_tipos_membresia PRIMARY KEY (tipo_membresia_id),
    CONSTRAINT uq_tipos_membresia_codigo UNIQUE (codigo),
    CONSTRAINT ck_tipos_membresia_codigo CHECK (BINARY codigo IN ('book_basica', 'book_plus', 'book_premium')),
    CONSTRAINT ck_tipos_membresia_libros_fisicos_mes CHECK (libros_fisicos_mes > 0),
    CONSTRAINT ck_tipos_membresia_biblioteca_digital CHECK (biblioteca_digital IN (0, 1)),
    CONSTRAINT ck_tipos_membresia_lector_digital CHECK (lector_digital IN (0, 1)),
    CONSTRAINT ck_tipos_membresia_envio_ida CHECK (envio_ida IN (0, 1)),
    CONSTRAINT ck_tipos_membresia_envio_vuelta CHECK (envio_vuelta IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE membresias (
    membresia_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    cliente_id INT UNSIGNED NOT NULL,
    tipo_membresia_id INT UNSIGNED NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    CONSTRAINT pk_membresias PRIMARY KEY (membresia_id),
    CONSTRAINT ck_membresias_fecha_fin CHECK (fecha_fin > fecha_inicio),
    INDEX idx_membresias_cliente_id_fecha_inicio_fecha_fin (cliente_id, fecha_inicio, fecha_fin),
    INDEX idx_membresias_tipo_membresia_id (tipo_membresia_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE roles (
    rol_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo VARCHAR(30) NOT NULL,
    nombre VARCHAR(80) NOT NULL,
    CONSTRAINT pk_roles PRIMARY KEY (rol_id),
    CONSTRAINT uq_roles_codigo UNIQUE (codigo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE usuarios (
    usuario_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    rol_id INT UNSIGNED NOT NULL,
    nombre VARCHAR(120) NOT NULL,
    correo VARCHAR(254) NOT NULL,
    contrasena_hash VARCHAR(255) NOT NULL,
    activo TINYINT(1) NOT NULL DEFAULT 1,
    CONSTRAINT pk_usuarios PRIMARY KEY (usuario_id),
    CONSTRAINT uq_usuarios_correo UNIQUE (correo),
    CONSTRAINT ck_usuarios_activo CHECK (activo IN (0, 1)),
    INDEX idx_usuarios_rol_id (rol_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE bitacora (
    bitacora_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    usuario_id INT UNSIGNED NOT NULL,
    rol_anterior_id INT UNSIGNED NOT NULL,
    rol_nuevo_id INT UNSIGNED NOT NULL,
    cuenta_bd VARCHAR(512) NOT NULL,
    registrado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_bitacora PRIMARY KEY (bitacora_id),
    CONSTRAINT ck_bitacora_rol_nuevo_id CHECK (rol_nuevo_id <> rol_anterior_id),
    INDEX idx_bitacora_usuario_id_registrado_en (usuario_id, registrado_en),
    INDEX idx_bitacora_rol_anterior_id (rol_anterior_id),
    INDEX idx_bitacora_rol_nuevo_id (rol_nuevo_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE comentarios (
    comentario_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    libro_id INT UNSIGNED NOT NULL,
    cliente_id INT UNSIGNED NULL DEFAULT NULL,
    contenido VARCHAR(1000) NOT NULL,
    registrado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_comentarios PRIMARY KEY (comentario_id),
    INDEX idx_comentarios_libro_id_registrado_en (libro_id, registrado_en),
    INDEX idx_comentarios_cliente_id (cliente_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE incidencias_cliente (
    incidencia_cliente_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    cliente_id INT UNSIGNED NOT NULL,
    descripcion VARCHAR(1000) NOT NULL,
    registrado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_incidencias_cliente PRIMARY KEY (incidencia_cliente_id),
    INDEX idx_incidencias_cliente_cliente_id_registrado_en (cliente_id, registrado_en)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE metodos_pago (
    metodo_pago_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo VARCHAR(30) NOT NULL,
    nombre VARCHAR(80) NOT NULL,
    activo TINYINT(1) NOT NULL DEFAULT 1,
    CONSTRAINT pk_metodos_pago PRIMARY KEY (metodo_pago_id),
    CONSTRAINT uq_metodos_pago_codigo UNIQUE (codigo),
    CONSTRAINT ck_metodos_pago_activo CHECK (activo IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
