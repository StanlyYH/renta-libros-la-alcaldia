USE renta_libros_la_alcaldia;

-- Ejecutar este CALL por separado DESPUES de 03_procedimiento_positivo.sql.
-- Debe devolver SQLSTATE 45000: 'Cupo mensual insuficiente'.
-- El plan BookBasica ya utilizo sus dos ejemplares en el periodo actual.
CALL sp_rentas_registrar(
    (SELECT m.membresia_id
     FROM membresias AS m
     JOIN clientes AS c ON c.cliente_id = m.cliente_id
     WHERE c.correo = 'prueba.renta.stanly@example.test'),
    1,
    DATE_ADD(DATE(UTC_TIMESTAMP() - INTERVAL 6 HOUR), INTERVAL 7 DAY),
    CONCAT('[',
        (SELECT copia_id FROM copias_libro
         WHERE codigo_inventario = 'TEST-STANLY-01'),
        ']')
);

-- Ejecutar DESPUES, por separado; esperado: 1 renta, 2 detalles.
SELECT COUNT(DISTINCT r.renta_id) AS rentas,
       COUNT(d.detalle_renta_id) AS detalles
FROM rentas AS r
JOIN membresias AS m ON m.membresia_id = r.membresia_id
JOIN clientes AS c ON c.cliente_id = m.cliente_id
LEFT JOIN detalle_renta AS d ON d.renta_id = r.renta_id
WHERE c.correo = 'prueba.renta.stanly@example.test';
