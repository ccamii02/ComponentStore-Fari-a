USE tiendacomponentes;


-- VISTAS

-- Vista 1: Total gastado por cliente
-- Muestra cada cliente y el total de dinero que gastó en todas sus compras.
CREATE VIEW vista_total_por_cliente AS
SELECT 
    c.id_cliente,
    c.nombre_cliente,
    SUM(dv.cantidad * dv.precio_unitario) AS total_gastado
FROM clientes c
JOIN ventas v ON c.id_cliente = v.id_cliente
JOIN detalle_ventas dv ON v.id_venta = dv.id_venta
GROUP BY c.id_cliente, c.nombre_cliente;

-- Consulta de prueba
SELECT * FROM vista_total_por_cliente;

-- ---------------------------------------------------

-- Vista 2: Stock disponible de productos
-- Muestra todos los productos junto con su stock actual, marca y categoría.
CREATE VIEW vista_stock_productos AS
SELECT 
    p.id_producto,
    p.nombre_producto,
    p.stock,
    m.nombre_marca,
    cat.nombre_categoria
FROM productos p
JOIN marcas m ON p.id_marca = m.id_marca
JOIN categorias cat ON p.id_categoria = cat.id_categoria;

-- Consulta de prueba
SELECT * FROM vista_stock_productos;

-- ---------------------------------------------------

-- Vista 3: Últimas 10 ventas
-- Muestra las 10 ventas más recientes con detalle de cliente, producto, cantidad, precio y total.
CREATE VIEW vista_ventas_recientes AS
SELECT 
    v.id_venta,
    c.nombre_cliente,
    v.fecha_venta,
    p.nombre_producto,
    dv.cantidad,
    dv.precio_unitario,
    (dv.cantidad * dv.precio_unitario) AS total
FROM detalle_ventas dv
JOIN ventas v ON dv.id_venta = v.id_venta
JOIN clientes c ON v.id_cliente = c.id_cliente
JOIN productos p ON dv.id_producto = p.id_producto
ORDER BY v.fecha_venta DESC
LIMIT 10;

-- Consulta de prueba
SELECT * FROM vista_ventas_recientes;

-- -------------------------------------------------------------

-- Vista 4: Productos más vendidos
-- Muestra los productos ordenados por la cantidad total vendida, de mayor a menor.

CREATE VIEW vista_productos_mas_vendidos AS
SELECT 
    p.id_producto,
    p.nombre_producto,
    SUM(dv.cantidad) AS total_vendido
FROM productos p
JOIN detalle_ventas dv ON p.id_producto = dv.id_producto
GROUP BY p.id_producto, p.nombre_producto
ORDER BY total_vendido DESC;


SELECT * FROM vista_productos_mas_vendidos;

-- -----------------------------------------------------------------
-- Vista 5: Ventas por categoría
-- Muestra cuánto se vendió en total por cada categoría de producto.

CREATE VIEW vista_ventas_por_categoria AS
SELECT 
    cat.id_categoria,
    cat.nombre_categoria,
    SUM(dv.cantidad * dv.precio_unitario) AS total_ventas
FROM categorias cat
JOIN productos p ON cat.id_categoria = p.id_categoria
JOIN detalle_ventas dv ON p.id_producto = dv.id_producto
GROUP BY cat.id_categoria, cat.nombre_categoria
ORDER BY total_ventas DESC;


SELECT * FROM vista_ventas_por_categoria;


