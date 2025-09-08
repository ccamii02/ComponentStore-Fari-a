USE tiendacomponentes;

-- STORED PROCEDURES

-- SP 1: Top clientes por total gastado
-- Muestra los 5 clientes que más gastaron en la tienda, ordenados de mayor a menor.

DELIMITER //
CREATE PROCEDURE sp_clientes_top_compras()
BEGIN
    SELECT 
        c.nombre_cliente,
        SUM(dv.cantidad * dv.precio_unitario) AS total_gastado
    FROM clientes c
    JOIN ventas v ON c.id_cliente = v.id_cliente
    JOIN detalle_ventas dv ON v.id_venta = dv.id_venta
    GROUP BY c.id_cliente, c.nombre_cliente
    ORDER BY total_gastado DESC
    LIMIT 5;
END //
DELIMITER ;

CALL sp_clientes_top_compras();


-- ----------------------------------------------------

-- SP 2: Productos con bajo stock
-- Muestra los productos cuyo stock es menor o igual al valor indicado,
-- útil para controlar inventario.

DELIMITER //
CREATE PROCEDURE sp_productos_bajo_stock(IN p_limite INT)
BEGIN
    SELECT 
        id_producto,
        nombre_producto,
        stock
    FROM productos
    WHERE stock <= p_limite
    ORDER BY stock ASC;
END //
DELIMITER ;

CALL sp_productos_bajo_stock(6);







