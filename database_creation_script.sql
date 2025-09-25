-- =====================================================
-- SCRIPT DE CREACIÓN DE BASE DE DATOS - SIMAS TPI 2025
-- Sistema de Gestión Integral
-- =====================================================

-- Crear la base de datos
CREATE DATABASE IF NOT EXISTS simas_tpi_2025;
USE simas_tpi_2025;

-- =====================================================
-- MÓDULO 1: GESTIÓN DE CLIENTES
-- =====================================================

-- Tabla de clientes
CREATE TABLE IF NOT EXISTS clientes (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    direccion TEXT,
    email VARCHAR(255) UNIQUE,
    telefono VARCHAR(20),
    fecha_alta TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    activo BOOLEAN DEFAULT TRUE,
    fecha_baja TIMESTAMP NULL,
    INDEX idx_cliente_nombre (nombre, apellido),
    INDEX idx_cliente_email (email),
    INDEX idx_cliente_telefono (telefono),
    INDEX idx_cliente_activo (activo)
);

-- =====================================================
-- MÓDULO 2: ALTA, BAJA Y MODIFICACIÓN DE PRODUCTOS
-- =====================================================

-- Tabla de productos
CREATE TABLE IF NOT EXISTS productos (
    id_producto INT AUTO_INCREMENT PRIMARY KEY,
    sku VARCHAR(50) UNIQUE NOT NULL,
    descripcion VARCHAR(255),
    cantidad_stock INT DEFAULT 0,
    costo_unitario DECIMAL(10,2) NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    fecha_alta TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_modificacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    activo BOOLEAN DEFAULT TRUE,
    fecha_baja TIMESTAMP NULL,
    INDEX idx_producto_sku (sku),
    INDEX idx_producto_stock (cantidad_stock),
    INDEX idx_producto_activo (activo)
);

-- =====================================================
-- MÓDULO 3: ADMINISTRACIÓN DE USUARIOS
-- =====================================================

-- Tabla de áreas de trabajo
CREATE TABLE IF NOT EXISTS areas_trabajo (
    id_area INT AUTO_INCREMENT PRIMARY KEY,
    nombre_area VARCHAR(100) NOT NULL,
    descripcion TEXT,
    activo BOOLEAN DEFAULT TRUE,
    INDEX idx_area_nombre (nombre_area)
);

-- Tabla de roles
CREATE TABLE IF NOT EXISTS roles (
    id_rol INT AUTO_INCREMENT PRIMARY KEY,
    nombre_rol VARCHAR(100) NOT NULL,
    descripcion TEXT,
    activo BOOLEAN DEFAULT TRUE,
    INDEX idx_rol_nombre (nombre_rol)
);

-- Tabla de permisos
CREATE TABLE IF NOT EXISTS permisos (
    id_permiso INT AUTO_INCREMENT PRIMARY KEY,
    nombre_permiso VARCHAR(100) NOT NULL,
    descripcion TEXT,
    modulo VARCHAR(50),
    activo BOOLEAN DEFAULT TRUE,
    INDEX idx_permiso_nombre (nombre_permiso),
    INDEX idx_permiso_modulo (modulo)
);

-- Tabla de usuarios internos
CREATE TABLE IF NOT EXISTS usuarios (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    telefono VARCHAR(20),
    direccion TEXT,
    fecha_nacimiento DATE,
    fecha_ingreso TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    id_area INT,
    activo BOOLEAN DEFAULT TRUE,
    fecha_baja TIMESTAMP NULL,
    FOREIGN KEY (id_area) REFERENCES areas_trabajo(id_area),
    INDEX idx_usuario_nombre (nombre, apellido),
    INDEX idx_usuario_email (email),
    INDEX idx_usuario_area (id_area),
    INDEX idx_usuario_activo (activo)
);

-- Tabla de asignación de roles a usuarios
CREATE TABLE IF NOT EXISTS usuario_roles (
    id_usuario_rol INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario INT NOT NULL,
    id_rol INT NOT NULL,
    fecha_asignacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    activo BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario),
    FOREIGN KEY (id_rol) REFERENCES roles(id_rol),
    UNIQUE KEY unique_usuario_rol (id_usuario, id_rol),
    INDEX idx_usuario_rol_usuario (id_usuario),
    INDEX idx_usuario_rol_rol (id_rol)
);

-- Tabla de asignación de permisos a roles
CREATE TABLE IF NOT EXISTS rol_permisos (
    id_rol_permiso INT AUTO_INCREMENT PRIMARY KEY,
    id_rol INT NOT NULL,
    id_permiso INT NOT NULL,
    fecha_asignacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    activo BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (id_rol) REFERENCES roles(id_rol),
    FOREIGN KEY (id_permiso) REFERENCES permisos(id_permiso),
    UNIQUE KEY unique_rol_permiso (id_rol, id_permiso),
    INDEX idx_rol_permiso_rol (id_rol),
    INDEX idx_rol_permiso_permiso (id_permiso)
);

-- =====================================================
-- MÓDULO 4: REGISTRO DE COMPRAS Y VENTAS
-- =====================================================

-- Tabla de proveedores
CREATE TABLE IF NOT EXISTS proveedores (
    id_proveedor INT AUTO_INCREMENT PRIMARY KEY,
    razon_social VARCHAR(255) NOT NULL,
    contacto VARCHAR(100),
    email VARCHAR(255),
    telefono VARCHAR(20),
    direccion TEXT,
    fecha_alta TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    activo BOOLEAN DEFAULT TRUE,
    INDEX idx_proveedor_razon (razon_social),
    INDEX idx_proveedor_activo (activo)
);

-- Tabla de ventas
CREATE TABLE IF NOT EXISTS ventas (
    id_venta INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad_vendida INT NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    total_venta DECIMAL(10,2) NOT NULL,
    fecha_pedido TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_despacho TIMESTAMP NULL,
    estado ENUM('pendiente', 'despachado', 'cancelado') DEFAULT 'pendiente',
    observaciones TEXT,
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente),
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto),
    INDEX idx_venta_cliente (id_cliente),
    INDEX idx_venta_producto (id_producto),
    INDEX idx_venta_fecha_pedido (fecha_pedido),
    INDEX idx_venta_estado (estado)
);

-- Tabla de compras
CREATE TABLE IF NOT EXISTS compras (
    id_compra INT AUTO_INCREMENT PRIMARY KEY,
    id_proveedor INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad_comprada INT NOT NULL,
    costo_unitario DECIMAL(10,2) NOT NULL,
    total_compra DECIMAL(10,2) NOT NULL,
    fecha_pedido TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_recepcion TIMESTAMP NULL,
    estado ENUM('pedido', 'recibido', 'cancelado') DEFAULT 'pedido',
    observaciones TEXT,
    FOREIGN KEY (id_proveedor) REFERENCES proveedores(id_proveedor),
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto),
    INDEX idx_compra_proveedor (id_proveedor),
    INDEX idx_compra_producto (id_producto),
    INDEX idx_compra_fecha_pedido (fecha_pedido),
    INDEX idx_compra_estado (estado)
);

-- Tabla de movimientos de stock (auditoría)
CREATE TABLE IF NOT EXISTS movimientos_stock (
    id_movimiento INT AUTO_INCREMENT PRIMARY KEY,
    id_producto INT NOT NULL,
    tipo_movimiento ENUM('entrada', 'salida', 'ajuste') NOT NULL,
    cantidad INT NOT NULL,
    cantidad_anterior INT NOT NULL,
    cantidad_nueva INT NOT NULL,
    motivo VARCHAR(255),
    id_referencia INT, -- Referencia a venta o compra
    tabla_referencia ENUM('ventas', 'compras', 'ajuste_manual'),
    fecha_movimiento TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto),
    INDEX idx_movimiento_producto (id_producto),
    INDEX idx_movimiento_tipo (tipo_movimiento),
    INDEX idx_movimiento_fecha (fecha_movimiento)
);

-- =====================================================
-- TRIGGERS PARA AUTOMATIZACIÓN
-- =====================================================

-- Trigger para actualizar stock al realizar una venta
DELIMITER //
CREATE TRIGGER tr_venta_stock AFTER INSERT ON ventas
FOR EACH ROW
BEGIN
    -- Actualizar stock del producto
    UPDATE productos 
    SET cantidad_stock = cantidad_stock - NEW.cantidad_vendida
    WHERE id_producto = NEW.id_producto;
    
    -- Registrar movimiento en auditoría
    INSERT INTO movimientos_stock (
        id_producto, 
        tipo_movimiento, 
        cantidad, 
        cantidad_anterior, 
        cantidad_nueva, 
        motivo, 
        id_referencia, 
        tabla_referencia
    ) VALUES (
        NEW.id_producto,
        'salida',
        NEW.cantidad_vendida,
        (SELECT cantidad_stock + NEW.cantidad_vendida FROM productos WHERE id_producto = NEW.id_producto),
        (SELECT cantidad_stock FROM productos WHERE id_producto = NEW.id_producto),
        CONCAT('Venta #', NEW.id_venta),
        NEW.id_venta,
        'ventas'
    );
END//
DELIMITER ;

-- Trigger para actualizar stock al recibir una compra
DELIMITER //
CREATE TRIGGER tr_compra_stock AFTER UPDATE ON compras
FOR EACH ROW
BEGIN
    -- Solo procesar cuando el estado cambia a 'recibido'
    IF NEW.estado = 'recibido' AND (OLD.estado IS NULL OR OLD.estado != 'recibido') THEN
        -- Actualizar stock del producto
        UPDATE productos 
        SET cantidad_stock = cantidad_stock + NEW.cantidad_comprada
        WHERE id_producto = NEW.id_producto;
        
        -- Registrar movimiento en auditoría
        INSERT INTO movimientos_stock (
            id_producto, 
            tipo_movimiento, 
            cantidad, 
            cantidad_anterior, 
            cantidad_nueva, 
            motivo, 
            id_referencia, 
            tabla_referencia
        ) VALUES (
            NEW.id_producto,
            'entrada',
            NEW.cantidad_comprada,
            (SELECT cantidad_stock - NEW.cantidad_comprada FROM productos WHERE id_producto = NEW.id_producto),
            (SELECT cantidad_stock FROM productos WHERE id_producto = NEW.id_producto),
            CONCAT('Compra #', NEW.id_compra),
            NEW.id_compra,
            'compras'
        );
    END IF;
END//
DELIMITER ;

-- =====================================================
-- DATOS INICIALES (SEED DATA)
-- =====================================================

-- Insertar áreas de trabajo
INSERT INTO areas_trabajo (nombre_area, descripcion) VALUES
('Administración', 'Gestión administrativa y contable'),
('Ventas', 'Atención al cliente y gestión de ventas'),
('Compras', 'Gestión de proveedores y compras'),
('Almacén', 'Control de stock y logística'),
('Gerencia', 'Dirección y supervisión general');

-- Insertar roles
INSERT INTO roles (nombre_rol, descripcion) VALUES
('Administrador', 'Acceso completo al sistema'),
('Vendedor', 'Gestión de clientes y ventas'),
('Comprador', 'Gestión de proveedores y compras'),
('Almacenero', 'Control de stock y productos'),
('Gerente', 'Supervisión y reportes');

-- Insertar permisos
INSERT INTO permisos (nombre_permiso, descripcion, modulo) VALUES
-- Permisos de clientes
('crear_cliente', 'Crear nuevos clientes', 'clientes'),
('modificar_cliente', 'Modificar datos de clientes', 'clientes'),
('eliminar_cliente', 'Dar de baja clientes', 'clientes'),
('ver_clientes', 'Consultar listado de clientes', 'clientes'),

-- Permisos de productos
('crear_producto', 'Crear nuevos productos', 'productos'),
('modificar_producto', 'Modificar datos de productos', 'productos'),
('eliminar_producto', 'Dar de baja productos', 'productos'),
('ver_productos', 'Consultar catálogo de productos', 'productos'),

-- Permisos de usuarios
('crear_usuario', 'Crear nuevos usuarios', 'usuarios'),
('modificar_usuario', 'Modificar datos de usuarios', 'usuarios'),
('asignar_roles', 'Asignar roles a usuarios', 'usuarios'),
('ver_usuarios', 'Consultar listado de usuarios', 'usuarios'),

-- Permisos de ventas
('crear_venta', 'Registrar nuevas ventas', 'ventas'),
('modificar_venta', 'Modificar ventas pendientes', 'ventas'),
('ver_ventas', 'Consultar historial de ventas', 'ventas'),

-- Permisos de compras
('crear_compra', 'Registrar nuevas compras', 'compras'),
('recibir_compra', 'Confirmar recepción de compras', 'compras'),
('ver_compras', 'Consultar historial de compras', 'compras'),

-- Permisos de reportes
('ver_reportes', 'Acceder a reportes y estadísticas', 'reportes'),
('exportar_datos', 'Exportar información del sistema', 'reportes');

-- Asignar permisos a roles
-- Administrador: todos los permisos
INSERT INTO rol_permisos (id_rol, id_permiso) 
SELECT 1, id_permiso FROM permisos;

-- Vendedor: permisos de clientes, productos (solo lectura), ventas
INSERT INTO rol_permisos (id_rol, id_permiso) VALUES
(2, 1), (2, 2), (2, 3), (2, 4), -- clientes
(2, 8), -- ver productos
(2, 13), (2, 14), (2, 15); -- ventas

-- Comprador: permisos de productos, compras
INSERT INTO rol_permisos (id_rol, id_permiso) VALUES
(3, 5), (3, 6), (3, 7), (3, 8), -- productos
(3, 16), (3, 17), (3, 18); -- compras

-- Almacenero: permisos de productos, compras (solo recepción)
INSERT INTO rol_permisos (id_rol, id_permiso) VALUES
(4, 8), -- ver productos
(4, 17), (4, 18); -- recepción y ver compras

-- Gerente: permisos de consulta y reportes
INSERT INTO rol_permisos (id_rol, id_permiso) VALUES
(5, 4), (5, 8), (5, 12), (5, 15), (5, 18), (5, 19), (5, 20); -- ver todos + reportes

-- Insertar usuarios de ejemplo
INSERT INTO usuarios (nombre, apellido, email, telefono, id_area) VALUES
('Juan', 'Pérez', 'juan.perez@empresa.com', '123456789', 5),
('María', 'González', 'maria.gonzalez@empresa.com', '123456790', 2),
('Carlos', 'López', 'carlos.lopez@empresa.com', '123456791', 3),
('Ana', 'Martín', 'ana.martin@empresa.com', '123456792', 4);

-- Asignar roles a usuarios
INSERT INTO usuario_roles (id_usuario, id_rol) VALUES
(1, 5), -- Juan Pérez - Gerente
(2, 2), -- María González - Vendedor
(3, 3), -- Carlos López - Comprador
(4, 4); -- Ana Martín - Almacenero

-- Insertar clientes de ejemplo
INSERT INTO clientes (nombre, apellido, direccion, email, telefono) VALUES
('Roberto', 'Silva', 'Av. Principal 123, Ciudad', 'roberto.silva@email.com', '987654321'),
('Laura', 'Fernández', 'Calle Secundaria 456, Ciudad', 'laura.fernandez@email.com', '987654322'),
('Miguel', 'Rodríguez', 'Plaza Central 789, Ciudad', 'miguel.rodriguez@email.com', '987654323');

-- Insertar proveedores de ejemplo
INSERT INTO proveedores (razon_social, contacto, email, telefono, direccion) VALUES
('Proveedor ABC S.A.', 'Pedro Martínez', 'ventas@proveedorabc.com', '555123456', 'Zona Industrial 100'),
('Distribuidora XYZ', 'Sandra Ruiz', 'pedidos@distribuidoraxyz.com', '555123457', 'Parque Comercial 200'),
('Importadora DEF', 'Luis García', 'compras@importadoradef.com', '555123458', 'Puerto 300');

-- Insertar productos de ejemplo
INSERT INTO productos (sku, descripcion, cantidad_stock, costo_unitario, precio_unitario) VALUES
('PROD001', 'Producto de ejemplo 1', 100, 50.00, 75.00),
('PROD002', 'Producto de ejemplo 2', 50, 30.00, 45.00),
('PROD003', 'Producto de ejemplo 3', 200, 25.00, 35.00);

-- =====================================================
-- VISTAS ÚTILES PARA CONSULTAS FRECUENTES
-- =====================================================

-- Vista de clientes activos
CREATE VIEW v_clientes_activos AS
SELECT 
    id_cliente,
    CONCAT(nombre, ' ', apellido) AS nombre_completo,
    direccion,
    email,
    telefono,
    fecha_alta
FROM clientes 
WHERE activo = TRUE;

-- Vista de productos con stock bajo (menos de 20 unidades)
CREATE VIEW v_productos_stock_bajo AS
SELECT 
    id_producto,
    sku,
    descripcion,
    cantidad_stock,
    costo_unitario,
    precio_unitario
FROM productos 
WHERE activo = TRUE AND cantidad_stock < 20;

-- Vista de ventas con información del cliente y producto
CREATE VIEW v_ventas_detalle AS
SELECT 
    v.id_venta,
    CONCAT(c.nombre, ' ', c.apellido) AS cliente,
    p.sku,
    p.descripcion AS producto,
    v.cantidad_vendida,
    v.precio_unitario,
    v.total_venta,
    v.fecha_pedido,
    v.fecha_despacho,
    v.estado
FROM ventas v
JOIN clientes c ON v.id_cliente = c.id_cliente
JOIN productos p ON v.id_producto = p.id_producto;

-- Vista de compras con información del proveedor y producto
CREATE VIEW v_compras_detalle AS
SELECT 
    c.id_compra,
    pr.razon_social AS proveedor,
    p.sku,
    p.descripcion AS producto,
    c.cantidad_comprada,
    c.costo_unitario,
    c.total_compra,
    c.fecha_pedido,
    c.fecha_recepcion,
    c.estado
FROM compras c
JOIN proveedores pr ON c.id_proveedor = pr.id_proveedor
JOIN productos p ON c.id_producto = p.id_producto;

-- Vista de usuarios con roles
CREATE VIEW v_usuarios_roles AS
SELECT 
    u.id_usuario,
    CONCAT(u.nombre, ' ', u.apellido) AS nombre_completo,
    u.email,
    at.nombre_area AS area,
    GROUP_CONCAT(r.nombre_rol SEPARATOR ', ') AS roles
FROM usuarios u
JOIN areas_trabajo at ON u.id_area = at.id_area
LEFT JOIN usuario_roles ur ON u.id_usuario = ur.id_usuario AND ur.activo = TRUE
LEFT JOIN roles r ON ur.id_rol = r.id_rol
WHERE u.activo = TRUE
GROUP BY u.id_usuario, u.nombre, u.apellido, u.email, at.nombre_area;

-- =====================================================
-- PROCEDIMIENTOS ALMACENADOS ÚTILES
-- =====================================================

-- Procedimiento para dar de baja un cliente (soft delete)
DELIMITER //
CREATE PROCEDURE sp_dar_baja_cliente(
    IN p_id_cliente INT,
    IN p_motivo TEXT
)
BEGIN
    UPDATE clientes 
    SET activo = FALSE, fecha_baja = CURRENT_TIMESTAMP 
    WHERE id_cliente = p_id_cliente AND activo = TRUE;
    
    -- Registrar el motivo en una tabla de auditoría si existe
    -- Por simplicidad, se podría agregar un campo motivo_baja en la tabla clientes
END//
DELIMITER ;

-- Procedimiento para dar de baja un producto (soft delete)
DELIMITER //
CREATE PROCEDURE sp_dar_baja_producto(
    IN p_id_producto INT,
    IN p_motivo TEXT
)
BEGIN
    UPDATE productos 
    SET activo = FALSE, fecha_baja = CURRENT_TIMESTAMP 
    WHERE id_producto = p_id_producto AND activo = TRUE;
END//
DELIMITER ;

-- Procedimiento para obtener stock actual de un producto
DELIMITER //
CREATE PROCEDURE sp_consultar_stock(
    IN p_id_producto INT
)
BEGIN
    SELECT 
        sku,
        descripcion,
        cantidad_stock,
        CASE 
            WHEN cantidad_stock = 0 THEN 'Sin stock'
            WHEN cantidad_stock < 10 THEN 'Stock crítico'
            WHEN cantidad_stock < 20 THEN 'Stock bajo'
            ELSE 'Stock normal'
        END AS estado_stock
    FROM productos 
    WHERE id_producto = p_id_producto AND activo = TRUE;
END//
DELIMITER ;

-- =====================================================
-- FIN DEL SCRIPT
-- =====================================================

-- Mensaje de confirmación
SELECT 'Base de datos SIMAS TPI 2025 creada exitosamente' AS mensaje;
