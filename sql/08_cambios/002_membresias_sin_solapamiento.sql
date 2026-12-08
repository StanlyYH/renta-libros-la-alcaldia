-- Antes de aplicar, auditar que no existan períodos superpuestos por cliente.
-- Usar MariaDB 11.4. Cada ALTER confirma de forma implícita.
USE renta_libros_la_alcaldia;

ALTER TABLE membresias
    ADD PERIOD FOR vigencia (fecha_inicio, fecha_fin);

ALTER TABLE membresias
    ADD UNIQUE KEY uq_membresias_cliente_vigencia
    (cliente_id, vigencia WITHOUT OVERLAPS);

SHOW CREATE TABLE membresias;
