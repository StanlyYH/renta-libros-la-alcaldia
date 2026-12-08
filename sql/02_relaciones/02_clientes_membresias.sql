USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET time_zone = '+00:00';

-- El bloque Catálogo crea libros antes de aplicar esta fase.
ALTER TABLE municipios
    ADD CONSTRAINT fk_municipios_departamento_id FOREIGN KEY (departamento_id)
        REFERENCES departamentos (departamento_id) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE direcciones
    ADD CONSTRAINT fk_direcciones_cliente_id FOREIGN KEY (cliente_id)
        REFERENCES clientes (cliente_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT fk_direcciones_municipio_id FOREIGN KEY (municipio_id)
        REFERENCES municipios (municipio_id) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE membresias
    ADD CONSTRAINT fk_membresias_cliente_id FOREIGN KEY (cliente_id)
        REFERENCES clientes (cliente_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT fk_membresias_tipo_membresia_id FOREIGN KEY (tipo_membresia_id)
        REFERENCES tipos_membresia (tipo_membresia_id) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE usuarios
    ADD CONSTRAINT fk_usuarios_rol_id FOREIGN KEY (rol_id)
        REFERENCES roles (rol_id) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE bitacora
    ADD CONSTRAINT fk_bitacora_usuario_id FOREIGN KEY (usuario_id)
        REFERENCES usuarios (usuario_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT fk_bitacora_rol_anterior_id FOREIGN KEY (rol_anterior_id)
        REFERENCES roles (rol_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT fk_bitacora_rol_nuevo_id FOREIGN KEY (rol_nuevo_id)
        REFERENCES roles (rol_id) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE comentarios
    ADD CONSTRAINT fk_comentarios_libro_id FOREIGN KEY (libro_id)
        REFERENCES libros (libro_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT fk_comentarios_cliente_id FOREIGN KEY (cliente_id)
        REFERENCES clientes (cliente_id) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE incidencias_cliente
    ADD CONSTRAINT fk_incidencias_cliente_cliente_id FOREIGN KEY (cliente_id)
        REFERENCES clientes (cliente_id) ON DELETE RESTRICT ON UPDATE RESTRICT;
