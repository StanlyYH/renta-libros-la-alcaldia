-- Aplicar después de crear las tablas de los tres bloques.
USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET time_zone = '+00:00';

ALTER TABLE rentas
    ADD CONSTRAINT fk_rentas_membresia_id FOREIGN KEY (membresia_id)
        REFERENCES membresias (membresia_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT fk_rentas_usuario_id FOREIGN KEY (usuario_id)
        REFERENCES usuarios (usuario_id) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE detalle_renta
    ADD CONSTRAINT fk_detalle_renta_renta_id FOREIGN KEY (renta_id)
        REFERENCES rentas (renta_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT fk_detalle_renta_copia_id FOREIGN KEY (copia_id)
        REFERENCES copias_libro (copia_id) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE devoluciones
    ADD CONSTRAINT fk_devoluciones_detalle_renta_id FOREIGN KEY (detalle_renta_id)
        REFERENCES detalle_renta (detalle_renta_id) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE danos_reportados
    ADD CONSTRAINT fk_danos_reportados_devolucion_id FOREIGN KEY (devolucion_id)
        REFERENCES devoluciones (devolucion_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT fk_danos_reportados_tipo_dano_id FOREIGN KEY (tipo_dano_id)
        REFERENCES tipos_dano (tipo_dano_id) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE multas
    ADD CONSTRAINT fk_multas_detalle_renta_id FOREIGN KEY (detalle_renta_id)
        REFERENCES detalle_renta (detalle_renta_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT fk_multas_dano_reportado_id FOREIGN KEY (dano_reportado_id)
        REFERENCES danos_reportados (dano_reportado_id) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE pagos
    ADD CONSTRAINT fk_pagos_renta_id FOREIGN KEY (renta_id)
        REFERENCES rentas (renta_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT fk_pagos_metodo_pago_id FOREIGN KEY (metodo_pago_id)
        REFERENCES metodos_pago (metodo_pago_id) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE tarifas
    ADD CONSTRAINT fk_tarifas_tipo_membresia_id FOREIGN KEY (tipo_membresia_id)
        REFERENCES tipos_membresia (tipo_membresia_id) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE reservas
    ADD CONSTRAINT fk_reservas_cliente_id FOREIGN KEY (cliente_id)
        REFERENCES clientes (cliente_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT fk_reservas_libro_id FOREIGN KEY (libro_id)
        REFERENCES libros (libro_id) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE zonas_cobertura
    ADD CONSTRAINT fk_zonas_cobertura_empresa_envio_id FOREIGN KEY (empresa_envio_id)
        REFERENCES empresas_envio (empresa_envio_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT fk_zonas_cobertura_municipio_id FOREIGN KEY (municipio_id)
        REFERENCES municipios (municipio_id) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE envios
    ADD CONSTRAINT fk_envios_renta_id FOREIGN KEY (renta_id)
        REFERENCES rentas (renta_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT fk_envios_direccion_id FOREIGN KEY (direccion_id)
        REFERENCES direcciones (direccion_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT fk_envios_zona_cobertura_id FOREIGN KEY (zona_cobertura_id)
        REFERENCES zonas_cobertura (zona_cobertura_id) ON DELETE RESTRICT ON UPDATE RESTRICT;
