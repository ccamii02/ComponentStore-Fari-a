USE tiendacomponentes;

-- ==========================================
-- Trigger AFTER INSERT en detalle_ventas (tr_stock_detalle_ventas):
-- Descuenta automáticamente del stock del producto la cantidad vendida cada vez que se inserta una venta.
-- ==========================================
DELIMITER //
CREATE TRIGGER tr_stock_detalle_ventas
AFTER INSERT ON detalle_ventas
FOR EACH ROW
BEGIN
    -- Descontar del stock del producto vendido
    UPDATE productos
    SET stock = stock - NEW.cantidad
    WHERE id_producto = NEW.id_producto;
END//

DELIMITER ;

SELECT nombre_producto, stock FROM productos ;


-- ==========================================
-- Trigger BEFORE INSERT en detalle_ventas (tr_stock_negativo):
-- Verifica antes de insertar que haya suficiente stock para el producto.
-- Si la cantidad a vender supera el stock disponible, cancela la venta y muestra un error.
-- ==========================================
DELIMITER //

CREATE TRIGGER tr_stock_negativo
BEFORE INSERT ON detalle_ventas
FOR EACH ROW
BEGIN
    DECLARE stock_actual INT;

    -- Obtener stock actual del producto
    SELECT stock INTO stock_actual
    FROM productos
    WHERE id_producto = NEW.id_producto;

    -- Verificar si hay suficiente stock
    IF NEW.cantidad > stock_actual THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Error: No hay suficiente stock para este producto';
    END IF;
END//

DELIMITER ;

-- Intentar vender más unidades de las que hay en stock
INSERT INTO detalle_ventas (id_venta, id_producto, cantidad, precio_unitario)
VALUES (1, 2, 1000, 900000.00);




-- ======================================================
-- Tabla auxiliar para guardar historial de cambios de precios
-- Esta tabla registra el producto, el precio anterior,
-- el precio nuevo y la fecha en que se hizo el cambio
-- ======================================================
CREATE TABLE IF NOT EXISTS historial_precios (
    id_historial INT AUTO_INCREMENT PRIMARY KEY,        
    id_producto INT NOT NULL,                            
    precio_anterior DECIMAL(10,2) NOT NULL,              
    precio_nuevo DECIMAL(10,2) NOT NULL,             
    fecha_cambio DATETIME DEFAULT CURRENT_TIMESTAMP,     
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto)  
);

-- ======================================================
-- Trigger: tr_historial_precios
-- registrar automáticamente en la tabla 
-- historial_precios cada vez que se actualiza el precio
-- de un producto en la tabla productos.
-- Se ejecuta después de un UPDATE sobre productos y solo
-- actúa si el precio realmente cambió.
-- ======================================================
DELIMITER //

CREATE TRIGGER tr_historial_precios
AFTER UPDATE ON productos
FOR EACH ROW
BEGIN
    -- Verificar si hubo cambio en el precio del producto
    IF OLD.precio <> NEW.precio THEN
        -- Insertar un registro en la tabla historial_precios
        -- con el id del producto, precio anterior y nuevo
        INSERT INTO historial_precios (id_producto, precio_anterior, precio_nuevo)
        VALUES (OLD.id_producto, OLD.precio, NEW.precio);
    END IF;
END;
//

DELIMITER ;
-- 
UPDATE productos
SET precio = 950000
WHERE id_producto = 2;

SELECT * FROM historial_precios;


-- ======================================================


-- Tabla auxiliar para registrar productos eliminados

CREATE TABLE IF NOT EXISTS productos_eliminados (
    id_eliminado INT AUTO_INCREMENT PRIMARY KEY,        
    id_producto INT NOT NULL,                            
    nombre_producto VARCHAR(100),                       
    descripcion VARCHAR(250),                       
    precio DECIMAL(10,2),                                
    id_marca INT,                                      
    id_categoria INT,                                
    stock INT,                                           
    fecha_eliminacion DATETIME DEFAULT CURRENT_TIMESTAMP 
);

--
-- Trigger: tr_productos_eliminados
-- Objetivo: Registrar en la tabla productos_eliminados
-- toda la información de un producto antes de que sea
-- eliminado de la tabla productos.
-- Además, mostrar un mensaje de aviso al usuario.
-- ======================================================
DELIMITER //

CREATE TRIGGER tr_productos_eliminados
BEFORE DELETE ON productos
FOR EACH ROW
BEGIN
    -- Insertar en tabla de auditoría
    INSERT INTO productos_eliminados 
    (id_producto, nombre_producto, descripcion, precio, id_marca, id_categoria, stock)
    VALUES
    (OLD.id_producto, OLD.nombre_producto, OLD.descripcion, OLD.precio, OLD.id_marca, OLD.id_categoria, OLD.stock);

    -- Avisar que el producto fue eliminado
    SIGNAL SQLSTATE '01000'
        SET MESSAGE_TEXT = 'Producto eliminado';
END;
//

DELIMITER ;

DELETE FROM productos WHERE id_producto = 9;

SELECT * FROM productos_eliminados;


-- --------------------------------------------------------------

-- TABLA DE AUDITORÍA DE CLIENTES
-- almacenar un historial de cada cliente nuevo 
-- ======================================================
CREATE TABLE IF NOT EXISTS auditoria_clientes (
    id_auditoria INT AUTO_INCREMENT PRIMARY KEY, 
    id_cliente INT,                              
    nombre_cliente VARCHAR(100),                 
    dni VARCHAR(10),                      
    email VARCHAR(100),                    
    telefono VARCHAR(20),                        
    fecha_registro DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- TRIGGER: tr_auditoria_clientes
-- cada vez que se agrega un cliente nuevo
-- se inserta un registro en la tabla "auditoria_clientes"
DELIMITER //

CREATE TRIGGER tr_auditoria_clientes
AFTER INSERT ON clientes
FOR EACH ROW
BEGIN
   
    INSERT INTO auditoria_clientes (id_cliente, nombre_cliente, dni, email, telefono)
    VALUES (NEW.id_cliente, NEW.nombre_cliente, NEW.dni, NEW.email, NEW.telefono);
END;
//

DELIMITER ;


-- PRUEBA DEL TRIGGER

-- Insertar un cliente de prueba
INSERT INTO clientes (nombre_cliente, dni, email, telefono)
VALUES ('Agustina', '123456010', 'agus@mail.com', '34556456');

-- Consultar tabla de auditoría para verificar que el trigger funcionó
SELECT * FROM auditoria_clientes;

