-- Bloque 1: Catalogo e inventario (11 llaves foraneas)
-- Responsable: Darlan
-- Se ejecuta despues de crear las tablas de los tres bloques

USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET time_zone = '+00:00';


ALTER TABLE libros
	ADD CONSTRAINT fk_libros_editorial_id FOREIGN KEY (editorial_id)
		REFERENCES editoriales (editorial_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
	ADD CONSTRAINT fk_libros_idioma_id FOREIGN KEY (idioma_id)
		REFERENCES idiomas (idioma_id) ON UPDATE RESTRICT ON DELETE RESTRICT;

ALTER TABLE libro_autor
	ADD CONSTRAINT fk_libro_autor_libro_id FOREIGN KEY (libro_id)
		REFERENCES libros (libro_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
	ADD CONSTRAINT fk_libro_autor_autor_id FOREIGN KEY (autor_id)
		REFERENCES autores (autor_id) ON UPDATE RESTRICT ON DELETE RESTRICT;

ALTER TABLE libro_categoria
	ADD CONSTRAINT fk_libro_categoria_libro_id FOREIGN KEY (libro_id)
		REFERENCES libros (libro_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
	ADD CONSTRAINT fk_libro_categoria_categoria_id FOREIGN KEY (categoria_id)
		REFERENCES categorias (categoria_id) ON UPDATE RESTRICT ON DELETE RESTRICT;

ALTER TABLE copias_libro
	ADD CONSTRAINT fk_copias_libro_libro_id FOREIGN KEY (libro_id)
		REFERENCES libros (libro_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
	ADD CONSTRAINT fk_copias_libro_estado_copia_id FOREIGN KEY (estado_copia_id)
		REFERENCES estados_copia (estado_copia_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
	ADD CONSTRAINT fk_copias_libro_ubicacion_id FOREIGN KEY (ubicacion_id)
		REFERENCES ubicaciones (ubicacion_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
	ADD CONSTRAINT fk_copias_libro_proveedor_id FOREIGN KEY (proveedor_id)
		REFERENCES proveedores (proveedor_id) ON UPDATE RESTRICT ON DELETE RESTRICT;

ALTER TABLE historial_precios
	ADD CONSTRAINT fk_historial_precios_libro_id FOREIGN KEY (libro_id)
		REFERENCES libros (libro_id) ON UPDATE RESTRICT ON DELETE RESTRICT;
