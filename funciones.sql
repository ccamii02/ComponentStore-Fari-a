USE tiendacomponentes;

-- FUNCIONES

-- Función 1: Stock de un producto
-- Devuelve la cantidad disponible en stock de un producto dado su nombre.

DELIMITER //
CREATE FUNCTION fn_stock_producto(nombreProd VARCHAR(100))
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE stock_actual INT;
    SELECT stock INTO stock_actual
    FROM productos
    WHERE nombre_producto = nombreProd;
    RETURN IFNULL(stock_actual, 0);
END //
DELIMITER ;

-- Consulta de prueba
SELECT fn_stock_producto('GeForce RTX 3060') AS stock_disponible;

---------------------------------------------------

-- Función 2: Total gastado por cliente
-- Devuelve el total de dinero gastado por un cliente según su ID.

DELIMITER //
CREATE FUNCTION fn_total_cliente(idCliente INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE total DECIMAL(10,2);
    SELECT SUM(dv.cantidad * dv.precio_unitario) INTO total
    FROM ventas v
    JOIN detalle_ventas dv ON v.id_venta = dv.id_venta
    WHERE v.id_cliente = idCliente;
    RETURN IFNULL(total, 0);
END //
DELIMITER ;

-- Consulta de prueba
SELECT fn_total_cliente(3) AS total_cliente1;

---------------------------------------------------

-- Función 3: Cantidad vendida de un producto
-- Devuelve la cantidad total de unidades vendidas de un producto según su ID.

DELIMITER //
CREATE FUNCTION fn_ventas_producto(idProducto INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE cantidad_total INT;
    SELECT SUM(dv.cantidad) INTO cantidad_total
    FROM detalle_ventas dv
    WHERE dv.id_producto = idProducto;
    RETURN IFNULL(cantidad_total, 0);
END //
DELIMITER ;


-- Consulta de prueba
SELECT fn_ventas_producto(6) AS total_vendido_productos;

