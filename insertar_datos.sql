-- Inserción de datos en la tabla marca
INSERT IGNORE INTO marcas (nombre_marca) VALUES
	('AMD'),
	('Intel'),
	('NVIDIA'),
    ('Gigabyte'),
    ('ASUS'),
    ('Kingston'),
	('MSI'),
    ('Logitech'),
	('Sony'),
	('Samsung'),
	('NZXT'),
	('Microsoft'),
	('Nintendo');
    
-- Inserción de datos en la tabla categorias
INSERT IGNORE INTO categorias (nombre_categoria) VALUES
	('Procesadores'),
	('Placas de video'),
	('Memorias RAM'),
	('Motherboards'),
    ('Fuentes'),
    ('Gabinetes'),
	('Almacenamiento'),
    ('Perifericos'),
    ('Consolas');

-- Inserción de datos en la tabla productos
INSERT IGNORE INTO productos (nombre_producto, descripcion, precio, id_marca, id_categoria, stock) VALUES
    ('Ryzen 5 5600X', 'Procesador AMD de 6 núcleos y 12 hilos, ideal para gaming y productividad', 400000.00, (SELECT id_marca FROM marcas WHERE nombre_marca='AMD'), (SELECT id_categoria FROM categorias WHERE nombre_categoria='Procesadores'), 10),
    ('GeForce RTX 3060', 'Tarjeta gráfica NVIDIA para gaming en 1080p y 1440p con Ray Tracing', 900000.00, (SELECT id_marca FROM marcas WHERE nombre_marca='NVIDIA'), (SELECT id_categoria FROM categorias WHERE nombre_categoria='Placas de video'), 10),
    ('Corsair Vengeance 16GB', 'Memoria RAM DDR4 16GB 3200MHz para rendimiento alto', 80000.00, (SELECT id_marca FROM marcas WHERE nombre_marca='Kingston'), (SELECT id_categoria FROM categorias WHERE nombre_categoria='Memorias RAM'), 10),
    ('ASUS TUF Gaming B550', 'Placa madre ASUS TUF B550 compatible con procesadores AMD Ryzen', 300000.00, (SELECT id_marca FROM marcas WHERE nombre_marca='ASUS'), (SELECT id_categoria FROM categorias WHERE nombre_categoria='Motherboards'), 10),
    ('Corsair RM750x', 'Fuente de poder modular 750W 80 PLUS Gold, silenciosa y eficiente', 250000.00, (SELECT id_marca FROM marcas WHERE nombre_marca='Corsair'), (SELECT id_categoria FROM categorias WHERE nombre_categoria='Fuentes'), 10),
    ('NZXT H510', 'Gabinete ATX NZXT H510 con excelente flujo de aire y diseño minimalista', 150000.00, (SELECT id_marca FROM marcas WHERE nombre_marca='NZXT'), (SELECT id_categoria FROM categorias WHERE nombre_categoria='Gabinetes'), 10),
    ('Samsung 970 EVO Plus 1TB SSD', 'Unidad de estado sólido NVMe 1TB, alto rendimiento y durabilidad', 120000.00, (SELECT id_marca FROM marcas WHERE nombre_marca='Samsung'), (SELECT id_categoria FROM categorias WHERE nombre_categoria='Almacenamiento'), 10),
    ('Mouse Logitech MX Master 3', 'Mouse inalámbrico ergonómico, ideal para productividad y diseño', 85000.00, (SELECT id_marca FROM marcas WHERE nombre_marca='Logitech'), (SELECT id_categoria FROM categorias WHERE nombre_categoria='Perifericos'), 10),
    ('Corsair K70 Keyboard', 'Teclado mecánico Corsair K70, retroiluminado y con switches Cherry MX', 120000.00, (SELECT id_marca FROM marcas WHERE nombre_marca='Corsair'), (SELECT id_categoria FROM categorias WHERE nombre_categoria='Perifericos'), 10),
    ('PlayStation 5', 'Consola Sony PS5 con juegos exclusivos y soporte 4K', 20000000.00, (SELECT id_marca FROM marcas WHERE nombre_marca='Sony'), (SELECT id_categoria FROM categorias WHERE nombre_categoria='Consolas'), 10),
    ('Xbox Series X', 'Consola Microsoft Xbox Series X con juegos en 4K y gran rendimiento', 18000000.00, (SELECT id_marca FROM marcas WHERE nombre_marca='Microsoft'), (SELECT id_categoria FROM categorias WHERE nombre_categoria='Consolas'), 10),
    ('Nintendo Switch', 'Consola Nintendo Switch híbrida, portátil y de sobremesa', 15000000.00, (SELECT id_marca FROM marcas WHERE nombre_marca='Nintendo'), (SELECT id_categoria FROM categorias WHERE nombre_categoria='Consolas'), 10);

-- Inserción de datos en la tabla clientes	  
INSERT IGNORE INTO clientes (nombre_cliente, dni, email, telefono) VALUES
	('Camila Fernandez', '440005566', 'camila@mail.com', '123456789'),
	('Juan Perez', '876543211', 'juan@mail.com', '987654321'),
	('Maria Lopez', '112233442', 'maria@mail.com', '456789123');
    
INSERT IGNORE INTO clientes (nombre_cliente, dni, email, telefono) VALUES
	('Mateo Perez', '440005567', 'mateo@mail.com', '123456722'),
	('Barry', '876542211', 'barry@mail.com', '987654333');

-- Inserción de datos en la tabla ventas
INSERT IGNORE INTO ventas (id_cliente) VALUES 
	((SELECT id_cliente FROM clientes WHERE nombre_cliente = 'Camila Fernandez')),
    ((SELECT id_cliente FROM clientes WHERE nombre_cliente = 'Juan Perez')),
    ((SELECT id_cliente FROM clientes WHERE nombre_cliente = 'Maria Lopez')),
    ((SELECT id_cliente FROM clientes WHERE nombre_cliente = 'Mateo Perez')),
    ((SELECT id_cliente FROM clientes WHERE nombre_cliente = 'Barry'))
    ;




-- Inserción de datos en la tabla detalle_ventas

-- ==============================================================================================================================
-- Modificación: Se reemplazó INSERT ... SELECT por INSERT con variables
-- para que el trigger de stock funcione correctamente.
-- Paso 1: obtener id_producto y precio
-- Paso 2: obtener id_venta del cliente
-- Paso 3: insertar en detalle_ventas usando estas variables
-- Esto evita el error de MySQL al actualizar la misma tabla que se lee,
-- y permite que el stock se descuente automáticamente.
-- ==============================================================================================================================

-- ==========================================
-- 1. Venta de GeForce RTX 3060 para Camila Fernandez
-- ==========================================
-- Obtener id_producto y precio
SELECT id_producto, precio INTO @id_prod, @precio_prod
FROM productos
WHERE nombre_producto = 'GeForce RTX 3060';

-- Obtener id_venta del cliente
SELECT id_venta INTO @id_venta
FROM ventas v
JOIN clientes c ON v.id_cliente = c.id_cliente
WHERE c.nombre_cliente = 'Camila Fernandez'
ORDER BY v.id_venta DESC
LIMIT 1;

-- Insertar en detalle_ventas
INSERT INTO detalle_ventas (id_venta, id_producto, cantidad, precio_unitario)
VALUES (@id_venta, @id_prod, 1, @precio_prod);


-- ==========================================
-- 2. Venta de Nintendo Switch para Juan Perez
-- ==========================================
-- Obtener id_producto y precio
SELECT id_producto, precio INTO @id_prod, @precio_prod
FROM productos
WHERE nombre_producto = 'Nintendo Switch';

-- Obtener id_venta del cliente
SELECT id_venta INTO @id_venta
FROM ventas v
JOIN clientes c ON v.id_cliente = c.id_cliente
WHERE c.nombre_cliente = 'Juan Perez'
ORDER BY v.id_venta DESC
LIMIT 1;

-- Insertar en detalle_ventas
INSERT INTO detalle_ventas (id_venta, id_producto, cantidad, precio_unitario)
VALUES (@id_venta, @id_prod, 1, @precio_prod);


-- ==========================================
-- 3. Venta de Mouse Logitech MX Master 3 para Maria Lopez
-- ==========================================
-- Obtener id_producto y precio
SELECT id_producto, precio INTO @id_prod, @precio_prod
FROM productos
WHERE nombre_producto = 'Mouse Logitech MX Master 3';

-- Obtener id_venta del cliente
SELECT id_venta INTO @id_venta
FROM ventas v
JOIN clientes c ON v.id_cliente = c.id_cliente
WHERE c.nombre_cliente = 'Maria Lopez'
ORDER BY v.id_venta DESC
LIMIT 1;

-- Insertar en detalle_ventas
INSERT INTO detalle_ventas (id_venta, id_producto, cantidad, precio_unitario)
VALUES (@id_venta, @id_prod, 2, @precio_prod);


-- ==========================================
-- 4. Venta de Mouse Logitech MX Master 3 para Barry
-- ==========================================
-- Paso 1: obtener id_producto y precio
SELECT id_producto, precio INTO @id_prod, @precio_prod
FROM productos
WHERE nombre_producto = 'Mouse Logitech MX Master 3';

-- Paso 2: obtener id_venta del cliente
SELECT id_venta INTO @id_venta
FROM ventas v
JOIN clientes c ON v.id_cliente = c.id_cliente
WHERE c.nombre_cliente = 'Barry'
ORDER BY v.id_venta DESC
LIMIT 1;

-- Paso 3: insertar en detalle_ventas
INSERT INTO detalle_ventas (id_venta, id_producto, cantidad, precio_unitario)
VALUES (@id_venta, @id_prod, 2, @precio_prod);


-- ==========================================

-- Consulta de detalles ventas
SELECT
    v.id_venta,
    c.nombre_cliente,
    p.nombre_producto,
    dv.cantidad,
    dv.precio_unitario,
    dv.cantidad * dv.precio_unitario AS total
FROM detalle_ventas dv
JOIN ventas v ON dv.id_venta = v.id_venta
JOIN clientes c ON v.id_cliente = c.id_cliente
JOIN productos p ON dv.id_producto = p.id_producto
ORDER BY v.id_venta;


