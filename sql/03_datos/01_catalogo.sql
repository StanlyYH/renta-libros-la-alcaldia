-- Bloque 1: Catalogo e inventario (datos de ejemplo)
-- Responsable: Darlan
-- Tablas fijas escritas a mano; las demas se generaron con Mockaroo (mockaroo.com)
-- Proveedores: nombres reales; RTN, telefonos y contactos ficticios

USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET time_zone = '+00:00';

START TRANSACTION;

INSERT INTO editoriales (nombre) VALUES
	('Penguin Random House'),
	('Planeta'),
	('Cátedra'),
	('Plaza & Janés'),
	('Alfaguara'),
	('Debolsillo');

INSERT INTO categorias (nombre) VALUES
	('Novela'),
	('Realismo mágico'),
	('Misterio'),
	('Cuento'),
	('Romance'),
	('Clásicos'),
	('Infantil'),
	('Crecimiento personal'),
	('Novela social'),
	('Historia');

INSERT INTO idiomas (codigo_iso, nombre) VALUES
	('es', 'Español'),
	('en', 'Inglés');

INSERT INTO estados_copia (codigo, descripcion) VALUES
	('DISPONIBLE', 'En estante, se puede rentar'),
	('RENTADA', 'En manos de un cliente'),
	('DANADA', 'Regresó con daño, no se renta'),
	('BAJA', 'Retirada del inventario');

INSERT INTO ubicaciones (codigo, descripcion) VALUES
	('EST-A1', 'Estante A, nivel 1'),
	('EST-A2', 'Estante A, nivel 2'),
	('EST-B1', 'Estante B, nivel 1'),
	('EST-B2', 'Estante B, nivel 2'),
	('BODEGA', 'Bodega trasera');

-- autores (Mockaroo)
insert into autores (nombre, nacionalidad) values ('Agnese Chrichton', 'Indonesia');
insert into autores (nombre, nacionalidad) values ('Lynnett Redrup', 'China');
insert into autores (nombre, nacionalidad) values ('Ronda Bing', 'China');
insert into autores (nombre, nacionalidad) values ('Rosella Fadell', 'Costa Rica');
insert into autores (nombre, nacionalidad) values ('Lennard Martinelli', 'Russia');
insert into autores (nombre, nacionalidad) values ('Esra Iddins', 'France');
insert into autores (nombre, nacionalidad) values ('Cris Burrells', 'Portugal');
insert into autores (nombre, nacionalidad) values ('Vicki Geill', 'China');
insert into autores (nombre, nacionalidad) values ('Kinnie Newlands', 'Martinique');
insert into autores (nombre, nacionalidad) values ('Karim Potier', 'Chile');
insert into autores (nombre, nacionalidad) values ('Janet Boik', 'Vietnam');
insert into autores (nombre, nacionalidad) values ('Deloris Prandy', 'Portugal');
insert into autores (nombre, nacionalidad) values ('Rutter Ferreira', 'Venezuela');
insert into autores (nombre, nacionalidad) values ('Gabbie Shortall', 'Vietnam');
insert into autores (nombre, nacionalidad) values ('Howey O''Leagham', 'France');
insert into autores (nombre, nacionalidad) values ('Tory Lloyd', 'China');
insert into autores (nombre, nacionalidad) values ('Robinet Burridge', 'Portugal');
insert into autores (nombre, nacionalidad) values ('Benedikta Adney', 'China');
insert into autores (nombre, nacionalidad) values ('Alikee Emmison', 'Indonesia');
insert into autores (nombre, nacionalidad) values ('Cal Joincey', 'Russia');

-- proveedores (Mockaroo)
insert into proveedores (nombre, rtn, persona_contacto, telefono, correo) values ('Librería Metro Nova', '08017366460288', 'Karla Yamileth Pineda', '+504 3801-1473', 'kpineda@metronova.test');
insert into proveedores (nombre, rtn, persona_contacto, telefono, correo) values ('Librería Guaymuras', '08011161575208', 'José Armando Bustillo', '+504 8814-3398', 'jbustillo@guaymuras.test');
insert into proveedores (nombre, rtn, persona_contacto, telefono, correo) values ('Librería San Pablo', '08011565015517', 'Dania Marisol Fúnez', '+504 2249-0584', 'dfunez@sanpablo.test');
insert into proveedores (nombre, rtn, persona_contacto, telefono, correo) values ('Librería Universo', '08015777050867', 'Carlos Roberto Zelaya Rivera', '+504 3179-0623', 'czelaya@universo.test');
insert into proveedores (nombre, rtn, persona_contacto, telefono, correo) values ('Librería y Tienda UNAH', '08019589542480', 'Lesly Johana Mejía', '+504 3972-7585', 'lmejia@libreriaunah.test');

-- libros (Mockaroo)
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9785746676391', 'Cien años de soledad', 5, 1, 1958);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9787811114290', 'La sombra del viento', 6, 2, 1992);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9781389617341', 'Pedro Páramo', 6, 1, 1957);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9788336229337', 'Rayuela', 6, 1, 2023);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9787856723570', 'Ficciones', 1, 1, 2021);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9786732949875', 'El túnel', 6, 1, 1951);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9783821364823', 'La casa de los espíritus', 4, 2, 2003);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9788434259011', 'Crónica de una muerte anunciada', 5, 1, 1961);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9789903387104', 'El amor en los tiempos del cólera', 1, 1, 2019);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9783898277558', 'Como agua para chocolate', 3, 1, 2021);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9784311668422', 'Don Quijote de la Mancha', 6, 1, 1993);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9784289737111', 'La ciudad y los perros', 5, 1, 2025);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9782608374455', 'Ensayo sobre la ceguera', 1, 1, 1990);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9789746514797', 'El principito', 4, 2, 1952);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9786922369200', 'Marianela', 2, 1, 1954);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9781437182466', 'Prisión verde', 1, 1, 1996);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9781278535579', 'El coronel no tiene quien le escriba', 3, 2, 2015);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9786579756409', 'Los de abajo', 3, 2, 1974);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9784639549228', 'Doña Bárbara', 3, 1, 2005);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9788397394367', 'María', 4, 1, 1954);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9783740760662', 'Platero y yo', 2, 1, 2010);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9789326527598', 'La tregua', 4, 1, 1985);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9780576297398', 'Hijo de hombre', 5, 1, 1952);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9784449114338', 'El Aleph', 1, 1, 1997);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9788649831919', 'Aura', 4, 1, 2013);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9788330733724', 'La fiesta del chivo', 6, 1, 1963);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9780796976234', 'El laberinto de la soledad', 1, 1, 1980);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9789840220762', 'Niebla', 5, 1, 2001);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9785339393795', 'La colmena', 5, 1, 1990);
insert into libros (isbn, titulo, editorial_id, idioma_id, anio_publicacion) values ('9789816079720', 'Nada', 6, 1, 1966);

-- libro_autor (Mockaroo)
insert into libro_autor (libro_id, autor_id) values (1, 5);
insert into libro_autor (libro_id, autor_id) values (2, 19);
insert into libro_autor (libro_id, autor_id) values (3, 14);
insert into libro_autor (libro_id, autor_id) values (4, 12);
insert into libro_autor (libro_id, autor_id) values (5, 16);
insert into libro_autor (libro_id, autor_id) values (6, 5);
insert into libro_autor (libro_id, autor_id) values (7, 8);
insert into libro_autor (libro_id, autor_id) values (8, 17);
insert into libro_autor (libro_id, autor_id) values (9, 1);
insert into libro_autor (libro_id, autor_id) values (10, 12);
insert into libro_autor (libro_id, autor_id) values (11, 16);
insert into libro_autor (libro_id, autor_id) values (12, 4);
insert into libro_autor (libro_id, autor_id) values (13, 18);
insert into libro_autor (libro_id, autor_id) values (14, 20);
insert into libro_autor (libro_id, autor_id) values (15, 16);
insert into libro_autor (libro_id, autor_id) values (16, 11);
insert into libro_autor (libro_id, autor_id) values (17, 5);
insert into libro_autor (libro_id, autor_id) values (18, 12);
insert into libro_autor (libro_id, autor_id) values (19, 18);
insert into libro_autor (libro_id, autor_id) values (20, 18);
insert into libro_autor (libro_id, autor_id) values (21, 7);
insert into libro_autor (libro_id, autor_id) values (22, 2);
insert into libro_autor (libro_id, autor_id) values (23, 20);
insert into libro_autor (libro_id, autor_id) values (24, 17);
insert into libro_autor (libro_id, autor_id) values (25, 4);
insert into libro_autor (libro_id, autor_id) values (26, 20);
insert into libro_autor (libro_id, autor_id) values (27, 10);
insert into libro_autor (libro_id, autor_id) values (28, 18);
insert into libro_autor (libro_id, autor_id) values (29, 18);
insert into libro_autor (libro_id, autor_id) values (30, 6);

-- libro_categoria (Mockaroo)
insert into libro_categoria (libro_id, categoria_id) values (1, 5);
insert into libro_categoria (libro_id, categoria_id) values (2, 4);
insert into libro_categoria (libro_id, categoria_id) values (3, 5);
insert into libro_categoria (libro_id, categoria_id) values (4, 6);
insert into libro_categoria (libro_id, categoria_id) values (5, 8);
insert into libro_categoria (libro_id, categoria_id) values (6, 5);
insert into libro_categoria (libro_id, categoria_id) values (7, 3);
insert into libro_categoria (libro_id, categoria_id) values (8, 10);
insert into libro_categoria (libro_id, categoria_id) values (9, 7);
insert into libro_categoria (libro_id, categoria_id) values (10, 7);
insert into libro_categoria (libro_id, categoria_id) values (11, 7);
insert into libro_categoria (libro_id, categoria_id) values (12, 4);
insert into libro_categoria (libro_id, categoria_id) values (13, 2);
insert into libro_categoria (libro_id, categoria_id) values (14, 4);
insert into libro_categoria (libro_id, categoria_id) values (15, 10);
insert into libro_categoria (libro_id, categoria_id) values (16, 4);
insert into libro_categoria (libro_id, categoria_id) values (17, 8);
insert into libro_categoria (libro_id, categoria_id) values (18, 2);
insert into libro_categoria (libro_id, categoria_id) values (19, 10);
insert into libro_categoria (libro_id, categoria_id) values (20, 7);
insert into libro_categoria (libro_id, categoria_id) values (21, 5);
insert into libro_categoria (libro_id, categoria_id) values (22, 2);
insert into libro_categoria (libro_id, categoria_id) values (23, 1);
insert into libro_categoria (libro_id, categoria_id) values (24, 1);
insert into libro_categoria (libro_id, categoria_id) values (25, 5);
insert into libro_categoria (libro_id, categoria_id) values (26, 5);
insert into libro_categoria (libro_id, categoria_id) values (27, 4);
insert into libro_categoria (libro_id, categoria_id) values (28, 10);
insert into libro_categoria (libro_id, categoria_id) values (29, 2);
insert into libro_categoria (libro_id, categoria_id) values (30, 3);

-- copias_libro (Mockaroo)
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (1, 'INV-0001', 1, 3, 5, 'NUEVO', '2025-07-30');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (1, 'INV-0002', 1, 5, 3, 'USADO', '2026-06-19');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (2, 'INV-0003', 1, 4, 5, 'USADO', '2025-08-18');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (2, 'INV-0004', 1, 2, 2, 'USADO', '2026-06-10');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (3, 'INV-0005', 1, 4, 4, 'USADO', '2026-09-17');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (3, 'INV-0006', 1, 5, 5, 'NUEVO', '2026-01-02');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (4, 'INV-0007', 1, 5, 2, 'NUEVO', '2026-07-06');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (4, 'INV-0008', 1, 1, 2, 'USADO', '2026-06-30');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (5, 'INV-0009', 1, 2, 2, 'USADO', '2026-09-23');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (5, 'INV-0010', 1, 2, 5, 'USADO', '2025-08-07');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (6, 'INV-0011', 1, 4, 2, 'USADO', '2025-08-31');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (6, 'INV-0012', 1, 2, 2, 'NUEVO', '2025-07-31');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (7, 'INV-0013', 1, 4, 1, 'USADO', '2026-03-14');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (7, 'INV-0014', 1, 1, 1, 'NUEVO', '2026-04-21');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (8, 'INV-0015', 1, 5, 2, 'USADO', '2026-04-24');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (8, 'INV-0016', 1, 1, 4, 'USADO', '2026-11-13');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (9, 'INV-0017', 1, 1, 5, 'USADO', '2026-10-03');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (9, 'INV-0018', 1, 2, 2, 'NUEVO', '2026-10-13');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (10, 'INV-0019', 1, 3, 1, 'USADO', '2025-06-22');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (10, 'INV-0020', 1, 4, 3, 'USADO', '2025-12-03');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (11, 'INV-0021', 1, 3, 5, 'NUEVO', '2025-06-03');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (11, 'INV-0022', 1, 3, 1, 'USADO', '2026-01-13');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (12, 'INV-0023', 1, 5, 4, 'USADO', '2026-05-13');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (12, 'INV-0024', 1, 1, 2, 'USADO', '2026-08-18');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (13, 'INV-0025', 1, 2, 3, 'USADO', '2026-02-28');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (13, 'INV-0026', 1, 5, 4, 'NUEVO', '2026-05-05');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (14, 'INV-0027', 1, 4, 2, 'NUEVO', '2026-02-22');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (14, 'INV-0028', 1, 3, 4, 'NUEVO', '2026-03-26');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (15, 'INV-0029', 1, 2, 1, 'NUEVO', '2025-11-02');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (15, 'INV-0030', 1, 1, 4, 'USADO', '2026-09-06');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (16, 'INV-0031', 1, 2, 4, 'NUEVO', '2026-08-09');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (16, 'INV-0032', 1, 4, 5, 'USADO', '2025-12-10');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (17, 'INV-0033', 1, 1, 4, 'NUEVO', '2026-01-29');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (17, 'INV-0034', 1, 3, 5, 'NUEVO', '2025-07-20');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (18, 'INV-0035', 1, 3, 2, 'USADO', '2026-03-22');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (18, 'INV-0036', 1, 1, 1, 'NUEVO', '2025-10-07');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (19, 'INV-0037', 1, 1, 3, 'USADO', '2026-01-31');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (19, 'INV-0038', 1, 4, 3, 'USADO', '2026-02-11');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (20, 'INV-0039', 1, 2, 3, 'NUEVO', '2026-05-24');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (20, 'INV-0040', 1, 3, 2, 'USADO', '2026-10-02');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (21, 'INV-0041', 1, 1, 4, 'USADO', '2026-08-05');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (21, 'INV-0042', 1, 2, 1, 'NUEVO', '2025-11-22');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (22, 'INV-0043', 1, 2, 3, 'USADO', '2026-02-06');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (22, 'INV-0044', 1, 2, 4, 'USADO', '2025-10-23');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (23, 'INV-0045', 1, 1, 4, 'NUEVO', '2026-03-12');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (23, 'INV-0046', 1, 3, 2, 'NUEVO', '2026-12-05');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (24, 'INV-0047', 1, 3, 2, 'USADO', '2026-10-14');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (24, 'INV-0048', 1, 4, 4, 'NUEVO', '2026-06-05');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (25, 'INV-0049', 1, 1, 5, 'NUEVO', '2026-06-16');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (25, 'INV-0050', 1, 1, 2, 'USADO', '2026-03-22');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (26, 'INV-0051', 1, 2, 3, 'USADO', '2026-09-14');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (26, 'INV-0052', 1, 5, 5, 'NUEVO', '2026-05-29');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (27, 'INV-0053', 1, 3, 2, 'NUEVO', '2026-06-12');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (27, 'INV-0054', 1, 4, 1, 'NUEVO', '2025-10-21');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (28, 'INV-0055', 1, 1, 1, 'USADO', '2025-12-13');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (28, 'INV-0056', 1, 3, 3, 'USADO', '2026-07-31');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (29, 'INV-0057', 1, 4, 2, 'USADO', '2025-06-08');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (29, 'INV-0058', 1, 2, 2, 'NUEVO', '2026-06-24');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (30, 'INV-0059', 1, 4, 4, 'USADO', '2025-09-07');
insert into copias_libro (libro_id, codigo_inventario, estado_copia_id, ubicacion_id, proveedor_id, condicion, fecha_ingreso) values (30, 'INV-0060', 1, 5, 3, 'NUEVO', '2025-07-23');

-- historial_precios (Mockaroo)
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (1, 67.88, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (2, 83.09, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (3, 48.57, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (4, 44.19, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (5, 62.56, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (6, 45.58, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (7, 48.06, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (8, 75.63, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (9, 75.8, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (10, 83.41, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (11, 60.7, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (12, 83.52, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (13, 67.48, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (14, 62.59, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (15, 77.86, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (16, 77.43, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (17, 64.5, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (18, 67.46, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (19, 50.8, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (20, 54.68, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (21, 64.25, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (22, 82.18, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (23, 76.84, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (24, 72.24, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (25, 41.21, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (26, 82.3, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (27, 70.51, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (28, 79.51, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (29, 75.51, '2025-11-01');
insert into historial_precios (libro_id, precio_renta, vigente_desde) values (30, 45.11, '2025-11-01');

COMMIT;
