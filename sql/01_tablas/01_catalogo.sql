-- Bloque 1: Catalogo e inventario (12 tablas)
-- Responsable: Darlan
-- Las llaves foraneas estan en sql/02_relaciones/01_catalogo.sql

USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET time_zone = '+00:00';


CREATE TABLE editoriales (
	editorial_id INT UNSIGNED AUTO_INCREMENT,
	nombre VARCHAR(100) NOT NULL,
	activo TINYINT(1) NOT NULL DEFAULT 1,
	CONSTRAINT pk_editoriales PRIMARY KEY (editorial_id),
	CONSTRAINT uq_editoriales_nombre UNIQUE (nombre),
	CONSTRAINT ck_editoriales_activo CHECK (activo IN (0, 1))
)ENGINE=InnoDB;

CREATE TABLE autores (
	autor_id INT UNSIGNED AUTO_INCREMENT,
	nombre VARCHAR(120) NOT NULL,
	nacionalidad VARCHAR(60) NULL,
	activo TINYINT(1) NOT NULL DEFAULT 1,
	CONSTRAINT pk_autores PRIMARY KEY (autor_id),
	CONSTRAINT ck_autores_activo CHECK (activo IN (0, 1)),
	INDEX idx_autores_nombre (nombre)
)ENGINE=InnoDB;

CREATE TABLE categorias (
	categoria_id INT UNSIGNED AUTO_INCREMENT,
	nombre VARCHAR(60) NOT NULL,
	activo TINYINT(1) NOT NULL DEFAULT 1,
	CONSTRAINT pk_categorias PRIMARY KEY (categoria_id),
	CONSTRAINT uq_categorias_nombre UNIQUE (nombre),
	CONSTRAINT ck_categorias_activo CHECK (activo IN (0, 1))
)ENGINE=InnoDB;

CREATE TABLE idiomas (
	idioma_id INT UNSIGNED AUTO_INCREMENT,
	codigo_iso CHAR(2) NOT NULL COMMENT 'Codigo de idioma, ej. es, en',
	nombre VARCHAR(40) NOT NULL,
	CONSTRAINT pk_idiomas PRIMARY KEY (idioma_id),
	CONSTRAINT uq_idiomas_codigo_iso UNIQUE (codigo_iso),
	CONSTRAINT uq_idiomas_nombre UNIQUE (nombre)
)ENGINE=InnoDB;

CREATE TABLE libros (
	libro_id INT UNSIGNED AUTO_INCREMENT,
	isbn VARCHAR(13) NULL COMMENT 'ISBN de 10 o 13 caracteres, sin guiones',
	titulo VARCHAR(200) NOT NULL,
	editorial_id INT UNSIGNED NOT NULL,
	idioma_id INT UNSIGNED NOT NULL,
	anio_publicacion SMALLINT UNSIGNED NULL,
	activo TINYINT(1) NOT NULL DEFAULT 1,
	CONSTRAINT pk_libros PRIMARY KEY (libro_id),
	CONSTRAINT uq_libros_isbn UNIQUE (isbn),
	CONSTRAINT ck_libros_isbn CHECK (LENGTH(isbn) IN (10, 13)),
	CONSTRAINT ck_libros_anio CHECK (anio_publicacion BETWEEN 1450 AND 2100),
	CONSTRAINT ck_libros_activo CHECK (activo IN (0, 1)),
	INDEX idx_libros_titulo (titulo),
	INDEX idx_libros_editorial (editorial_id),
	INDEX idx_libros_idioma (idioma_id)
)ENGINE=InnoDB;

CREATE TABLE libro_autor (
	libro_id INT UNSIGNED NOT NULL,
	autor_id INT UNSIGNED NOT NULL,
	CONSTRAINT pk_libro_autor PRIMARY KEY (libro_id, autor_id),
	INDEX idx_libro_autor_autor (autor_id)
)ENGINE=InnoDB;

CREATE TABLE libro_categoria (
	libro_id INT UNSIGNED NOT NULL,
	categoria_id INT UNSIGNED NOT NULL,
	CONSTRAINT pk_libro_categoria PRIMARY KEY (libro_id, categoria_id),
	INDEX idx_libro_categoria_categoria (categoria_id)
)ENGINE=InnoDB;

CREATE TABLE estados_copia (
	estado_copia_id INT UNSIGNED AUTO_INCREMENT,
	codigo VARCHAR(12) NOT NULL,
	descripcion VARCHAR(120) NOT NULL,
	CONSTRAINT pk_estados_copia PRIMARY KEY (estado_copia_id),
	CONSTRAINT uq_estados_copia_codigo UNIQUE (codigo),
	CONSTRAINT ck_estados_copia_codigo CHECK (codigo IN ('DISPONIBLE', 'RENTADA', 'DANADA', 'BAJA'))
)ENGINE=InnoDB;

CREATE TABLE ubicaciones (
	ubicacion_id INT UNSIGNED AUTO_INCREMENT,
	codigo VARCHAR(10) NOT NULL COMMENT 'Estante o bodega, ej. EST-A1',
	descripcion VARCHAR(120) NOT NULL,
	activo TINYINT(1) NOT NULL DEFAULT 1,
	CONSTRAINT pk_ubicaciones PRIMARY KEY (ubicacion_id),
	CONSTRAINT uq_ubicaciones_codigo UNIQUE (codigo),
	CONSTRAINT ck_ubicaciones_activo CHECK (activo IN (0, 1))
)ENGINE=InnoDB;

CREATE TABLE proveedores (
	proveedor_id INT UNSIGNED AUTO_INCREMENT,
	nombre VARCHAR(120) NOT NULL,
	rtn CHAR(14) NOT NULL COMMENT 'RTN sin guiones',
	persona_contacto VARCHAR(120) NULL,
	telefono VARCHAR(15) NULL,
	correo VARCHAR(120) NULL,
	activo TINYINT(1) NOT NULL DEFAULT 1,
	CONSTRAINT pk_proveedores PRIMARY KEY (proveedor_id),
	CONSTRAINT uq_proveedores_rtn UNIQUE (rtn),
	CONSTRAINT ck_proveedores_rtn CHECK (LENGTH(rtn) = 14),
	CONSTRAINT ck_proveedores_correo CHECK (correo LIKE '%@%.%'),
	CONSTRAINT ck_proveedores_activo CHECK (activo IN (0, 1))
)ENGINE=InnoDB;

CREATE TABLE copias_libro (
	copia_id INT UNSIGNED AUTO_INCREMENT,
	libro_id INT UNSIGNED NOT NULL,
	codigo_inventario VARCHAR(20) NOT NULL COMMENT 'Etiqueta del ejemplar, ej. INV-0001',
	estado_copia_id INT UNSIGNED NOT NULL,
	ubicacion_id INT UNSIGNED NOT NULL,
	proveedor_id INT UNSIGNED NULL,
	condicion VARCHAR(10) NOT NULL DEFAULT 'NUEVO',
	fecha_ingreso DATE NOT NULL,
	activo TINYINT(1) NOT NULL DEFAULT 1,
	CONSTRAINT pk_copias_libro PRIMARY KEY (copia_id),
	CONSTRAINT uq_copias_libro_codigo UNIQUE (codigo_inventario),
	CONSTRAINT ck_copias_libro_condicion CHECK (condicion IN ('NUEVO', 'USADO')),
	CONSTRAINT ck_copias_libro_activo CHECK (activo IN (0, 1)),
	INDEX idx_copias_libro_libro_estado (libro_id, estado_copia_id),
	INDEX idx_copias_libro_estado (estado_copia_id),
	INDEX idx_copias_libro_ubicacion (ubicacion_id),
	INDEX idx_copias_libro_proveedor (proveedor_id)
)ENGINE=InnoDB;

CREATE TABLE historial_precios (
	historial_precio_id INT UNSIGNED AUTO_INCREMENT,
	libro_id INT UNSIGNED NOT NULL,
	precio_renta DECIMAL(10,2) NOT NULL COMMENT 'Precio de renta por copia en lempiras',
	vigente_desde DATE NOT NULL COMMENT 'Fecha en que empieza a regir el precio',
	activo TINYINT(1) NOT NULL DEFAULT 1,
	CONSTRAINT pk_historial_precios PRIMARY KEY (historial_precio_id),
	CONSTRAINT uq_historial_precios_libro_fecha UNIQUE (libro_id, vigente_desde),
	CONSTRAINT ck_historial_precios_precio CHECK (precio_renta >= 0),
	CONSTRAINT ck_historial_precios_activo CHECK (activo IN (0, 1))
)ENGINE=InnoDB;
