-- =====================================================
-- FLORICOOP - Esquema de Base de Datos MariaDB
-- Sistema de Gestión Cooperativa Agropecuaria
-- =====================================================

-- Crear base de datos
CREATE DATABASE IF NOT EXISTS floricoop_db 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE floricoop_db;

-- =====================================================
-- TABLA DE USUARIOS Y ROLES
-- =====================================================
CREATE TABLE usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    rol ENUM('administrador', 'presidente', 'socio') NOT NULL,
    socio_id VARCHAR(20) NULL, -- Para socios
    activo BOOLEAN DEFAULT TRUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_email (email),
    INDEX idx_rol (rol),
    INDEX idx_socio_id (socio_id)
);

-- =====================================================
-- TABLA DE SOCIOS PRODUCTORES
-- =====================================================
CREATE TABLE socios (
    id VARCHAR(20) PRIMARY KEY, -- SOC001, SOC002, etc.
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    telefono VARCHAR(20),
    direccion TEXT,
    fecha_ingreso DATE NOT NULL,
    activo BOOLEAN DEFAULT TRUE,
    porcentaje_comision DECIMAL(5,2) DEFAULT 0.00, -- Porcentaje que se le cobra
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_nombre (nombre, apellido),
    INDEX idx_activo (activo)
);

-- =====================================================
-- TABLA DE CATEGORÍAS DE COSECHAS
-- =====================================================
CREATE TABLE categorias_cosecha (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE,
    descripcion TEXT,
    activa BOOLEAN DEFAULT TRUE
);

-- =====================================================
-- TABLA DE TIPOS DE CULTIVOS
-- =====================================================
CREATE TABLE tipos_cultivo (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT,
    temporada ENUM('primavera', 'verano', 'otoño', 'invierno', 'todo_el_año') DEFAULT 'todo_el_año',
    activo BOOLEAN DEFAULT TRUE,
    
    INDEX idx_nombre (nombre),
    INDEX idx_temporada (temporada)
);

-- =====================================================
-- TABLA DE COSECHAS
-- =====================================================
CREATE TABLE cosechas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    socio_id VARCHAR(20) NOT NULL,
    tipo_cultivo_id INT NOT NULL,
    categoria_id INT NOT NULL,
    cantidad DECIMAL(10,2) NOT NULL,
    unidad VARCHAR(20) DEFAULT 'kg',
    fecha_cosecha DATE NOT NULL,
    dia_semana ENUM('lunes', 'martes', 'miercoles', 'jueves', 'viernes', 'sabado', 'domingo') NOT NULL,
    calidad ENUM('excelente', 'buena', 'regular', 'mala') DEFAULT 'buena',
    observaciones TEXT,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (socio_id) REFERENCES socios(id) ON DELETE CASCADE,
    FOREIGN KEY (tipo_cultivo_id) REFERENCES tipos_cultivo(id),
    FOREIGN KEY (categoria_id) REFERENCES categorias_cosecha(id),
    
    INDEX idx_socio (socio_id),
    INDEX idx_fecha (fecha_cosecha),
    INDEX idx_dia_semana (dia_semana),
    INDEX idx_categoria (categoria_id)
);

-- =====================================================
-- TABLA DE INVENTARIO
-- =====================================================
CREATE TABLE inventario (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    categoria ENUM('planta', 'fertilizante', 'pesticida', 'herramienta', 'otro') NOT NULL,
    cantidad_actual DECIMAL(10,2) NOT NULL DEFAULT 0,
    cantidad_minima DECIMAL(10,2) DEFAULT 0, -- Stock mínimo para alertas
    unidad VARCHAR(20) NOT NULL,
    precio_unitario DECIMAL(10,2) DEFAULT 0,
    proveedor VARCHAR(100),
    fecha_ultima_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    activo BOOLEAN DEFAULT TRUE,
    
    INDEX idx_categoria (categoria),
    INDEX idx_nombre (nombre),
    INDEX idx_activo (activo)
);

-- =====================================================
-- TABLA DE MOVIMIENTOS DE INVENTARIO
-- =====================================================
CREATE TABLE movimientos_inventario (
    id INT AUTO_INCREMENT PRIMARY KEY,
    inventario_id INT NOT NULL,
    tipo_movimiento ENUM('entrada', 'salida', 'ajuste') NOT NULL,
    cantidad DECIMAL(10,2) NOT NULL,
    motivo VARCHAR(200),
    referencia_id INT NULL, -- ID de cosecha o venta relacionada
    referencia_tipo ENUM('cosecha', 'venta', 'ajuste', 'perdida') NULL,
    usuario_id INT NOT NULL,
    fecha_movimiento TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (inventario_id) REFERENCES inventario(id) ON DELETE CASCADE,
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id),
    
    INDEX idx_inventario (inventario_id),
    INDEX idx_fecha (fecha_movimiento),
    INDEX idx_tipo (tipo_movimiento),
    INDEX idx_referencia (referencia_tipo, referencia_id)
);

-- =====================================================
-- TABLA DE CLIENTES/COMPRADORES
-- =====================================================
CREATE TABLE clientes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    telefono VARCHAR(20),
    email VARCHAR(150),
    direccion TEXT,
    tipo ENUM('mayorista', 'minorista', 'institucional') DEFAULT 'minorista',
    activo BOOLEAN DEFAULT TRUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_nombre (nombre),
    INDEX idx_tipo (tipo),
    INDEX idx_activo (activo)
);

-- =====================================================
-- TABLA DE VENTAS
-- =====================================================
CREATE TABLE ventas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    socio_id VARCHAR(20) NOT NULL,
    tipo_cultivo_id INT NOT NULL,
    cantidad DECIMAL(10,2) NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    total DECIMAL(12,2) NOT NULL,
    comision_socio DECIMAL(12,2) NOT NULL, -- Comisión que se le paga al socio
    fecha_venta TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    estado ENUM('pendiente', 'completada', 'cancelada') DEFAULT 'completada',
    observaciones TEXT,
    usuario_id INT NOT NULL, -- Usuario que registró la venta
    
    FOREIGN KEY (cliente_id) REFERENCES clientes(id),
    FOREIGN KEY (socio_id) REFERENCES socios(id),
    FOREIGN KEY (tipo_cultivo_id) REFERENCES tipos_cultivo(id),
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id),
    
    INDEX idx_cliente (cliente_id),
    INDEX idx_socio (socio_id),
    INDEX idx_fecha (fecha_venta),
    INDEX idx_estado (estado)
);

-- =====================================================
-- TABLA DE PÉRDIDAS DE STOCK
-- =====================================================
CREATE TABLE perdidas_stock (
    id INT AUTO_INCREMENT PRIMARY KEY,
    inventario_id INT NOT NULL,
    cantidad_perdida DECIMAL(10,2) NOT NULL,
    motivo ENUM('deterioro', 'robo', 'caducidad', 'manejo_incorrecto', 'otro') NOT NULL,
    descripcion TEXT,
    fecha_perdida DATE NOT NULL,
    usuario_id INT NOT NULL,
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (inventario_id) REFERENCES inventario(id) ON DELETE CASCADE,
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id),
    
    INDEX idx_inventario (inventario_id),
    INDEX idx_fecha (fecha_perdida),
    INDEX idx_motivo (motivo)
);

-- =====================================================
-- TABLA DE AUDITORÍAS
-- =====================================================
CREATE TABLE auditorias (
    id INT AUTO_INCREMENT PRIMARY KEY,
    tipo ENUM('inventario', 'cosechas', 'ventas', 'general') NOT NULL,
    descripcion TEXT NOT NULL,
    fecha_auditoria DATE NOT NULL,
    usuario_auditor_id INT NOT NULL,
    observaciones TEXT,
    estado ENUM('pendiente', 'en_proceso', 'completada', 'rechazada') DEFAULT 'pendiente',
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_completado TIMESTAMP NULL,
    
    FOREIGN KEY (usuario_auditor_id) REFERENCES usuarios(id),
    
    INDEX idx_tipo (tipo),
    INDEX idx_fecha (fecha_auditoria),
    INDEX idx_estado (estado)
);

-- =====================================================
-- TABLA DE CONFIGURACIÓN DEL SISTEMA
-- =====================================================
CREATE TABLE configuracion (
    clave VARCHAR(100) PRIMARY KEY,
    valor TEXT NOT NULL,
    descripcion TEXT,
    tipo ENUM('string', 'number', 'boolean', 'json') DEFAULT 'string',
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- =====================================================
-- INSERTAR DATOS INICIALES
-- =====================================================

-- Categorías de cosecha
INSERT INTO categorias_cosecha (nombre, descripcion) VALUES
('primera', 'Primera categoría - Calidad premium'),
('segunda', 'Segunda categoría - Calidad estándar'),
('tercera', 'Tercera categoría - Calidad básica');

-- Tipos de cultivo
INSERT INTO tipos_cultivo (nombre, descripcion, temporada) VALUES
('Tomate', 'Tomate rojo para consumo', 'verano'),
('Lechuga', 'Lechuga fresca', 'todo_el_año'),
('Pimiento', 'Pimiento rojo y verde', 'verano'),
('Cebolla', 'Cebolla blanca', 'todo_el_año'),
('Zanahoria', 'Zanahoria naranja', 'todo_el_año');

-- Socios de prueba
INSERT INTO socios (id, nombre, apellido, telefono, direccion, fecha_ingreso, porcentaje_comision) VALUES
('SOC001', 'Ana', 'Martínez', '555-0001', 'Finca El Paraíso, Zona Rural', '2023-01-15', 15.00),
('SOC002', 'Luis', 'Pérez', '555-0002', 'Finca La Esperanza, Zona Rural', '2023-02-20', 12.50),
('SOC003', 'María', 'González', '555-0003', 'Finca Los Laureles, Zona Rural', '2023-03-10', 18.00);

-- Usuarios de prueba
INSERT INTO usuarios (nombre, email, password_hash, rol, socio_id) VALUES
('María González', 'admin@floricoop.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj4J/8KzKz2C', 'administrador', NULL),
('Carlos Rodríguez', 'presidente@floricoop.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj4J/8KzKz2C', 'presidente', NULL),
('Ana Martínez', 'socio1@floricoop.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj4J/8KzKz2C', 'socio', 'SOC001'),
('Luis Pérez', 'socio2@floricoop.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj4J/8KzKz2C', 'socio', 'SOC002');

-- Clientes de prueba
INSERT INTO clientes (nombre, telefono, email, tipo) VALUES
('Supermercado Central', '555-1001', 'compras@supercentral.com', 'mayorista'),
('Restaurante El Buen Sabor', '555-1002', 'pedidos@buensabor.com', 'minorista'),
('Distribuidora Regional', '555-1003', 'ventas@distribuidora.com', 'mayorista');

-- Inventario inicial
INSERT INTO inventario (nombre, categoria, cantidad_actual, cantidad_minima, unidad, precio_unitario) VALUES
('Fertilizante NPK', 'fertilizante', 100.00, 20.00, 'kg', 15.50),
('Pesticida Orgánico', 'pesticida', 50.00, 10.00, 'lt', 25.00),
('Semillas Tomate', 'planta', 1000.00, 100.00, 'unidades', 0.50),
('Semillas Lechuga', 'planta', 2000.00, 200.00, 'unidades', 0.30);

-- Configuración del sistema
INSERT INTO configuracion (clave, valor, descripcion, tipo) VALUES
('dias_cosecha', 'lunes,miercoles,viernes', 'Días de la semana para cosechas', 'string'),
('comision_default', '15.00', 'Comisión por defecto para socios (%)', 'number'),
('stock_minimo_alert', 'true', 'Activar alertas de stock mínimo', 'boolean'),
('version_sistema', '1.0.0', 'Versión actual del sistema', 'string');

-- =====================================================
-- VISTAS ÚTILES
-- =====================================================

-- Vista de resumen de cosechas por socio
CREATE VIEW vista_cosechas_socio AS
SELECT 
    s.id as socio_id,
    s.nombre,
    s.apellido,
    COUNT(c.id) as total_cosechas,
    SUM(c.cantidad) as cantidad_total,
    AVG(c.cantidad) as promedio_cantidad,
    MAX(c.fecha_cosecha) as ultima_cosecha
FROM socios s
LEFT JOIN cosechas c ON s.id = c.socio_id
WHERE s.activo = TRUE
GROUP BY s.id, s.nombre, s.apellido;

-- Vista de ventas por socio con comisiones
CREATE VIEW vista_ventas_socio AS
SELECT 
    s.id as socio_id,
    s.nombre,
    s.apellido,
    COUNT(v.id) as total_ventas,
    SUM(v.total) as ingresos_totales,
    SUM(v.comision_socio) as comisiones_totales,
    AVG(v.comision_socio) as promedio_comision
FROM socios s
LEFT JOIN ventas v ON s.id = v.socio_id
WHERE s.activo = TRUE AND v.estado = 'completada'
GROUP BY s.id, s.nombre, s.apellido;

-- Vista de inventario con alertas
CREATE VIEW vista_inventario_alertas AS
SELECT 
    i.*,
    CASE 
        WHEN i.cantidad_actual <= i.cantidad_minima THEN 'CRITICO'
        WHEN i.cantidad_actual <= (i.cantidad_minima * 1.5) THEN 'BAJO'
        ELSE 'NORMAL'
    END as estado_stock
FROM inventario i
WHERE i.activo = TRUE;

-- =====================================================
-- PROCEDIMIENTOS ALMACENADOS
-- =====================================================

DELIMITER //

-- Procedimiento para actualizar inventario tras una cosecha
CREATE PROCEDURE ActualizarInventarioCosecha(
    IN p_tipo_cultivo_id INT,
    IN p_cantidad DECIMAL(10,2),
    IN p_usuario_id INT
)
BEGIN
    DECLARE v_inventario_id INT;
    
    -- Buscar el inventario correspondiente al tipo de cultivo
    SELECT id INTO v_inventario_id 
    FROM inventario 
    WHERE nombre LIKE CONCAT('%', (SELECT nombre FROM tipos_cultivo WHERE id = p_tipo_cultivo_id), '%')
    AND categoria = 'planta'
    LIMIT 1;
    
    -- Si existe, actualizar cantidad
    IF v_inventario_id IS NOT NULL THEN
        UPDATE inventario 
        SET cantidad_actual = cantidad_actual + p_cantidad
        WHERE id = v_inventario_id;
        
        -- Registrar movimiento
        INSERT INTO movimientos_inventario (inventario_id, tipo_movimiento, cantidad, motivo, referencia_tipo, usuario_id)
        VALUES (v_inventario_id, 'entrada', p_cantidad, 'Cosecha registrada', 'cosecha', p_usuario_id);
    END IF;
END //

-- Procedimiento para actualizar inventario tras una venta
CREATE PROCEDURE ActualizarInventarioVenta(
    IN p_tipo_cultivo_id INT,
    IN p_cantidad DECIMAL(10,2),
    IN p_usuario_id INT
)
BEGIN
    DECLARE v_inventario_id INT;
    
    -- Buscar el inventario correspondiente al tipo de cultivo
    SELECT id INTO v_inventario_id 
    FROM inventario 
    WHERE nombre LIKE CONCAT('%', (SELECT nombre FROM tipos_cultivo WHERE id = p_tipo_cultivo_id), '%')
    AND categoria = 'planta'
    LIMIT 1;
    
    -- Si existe, actualizar cantidad
    IF v_inventario_id IS NOT NULL THEN
        UPDATE inventario 
        SET cantidad_actual = cantidad_actual - p_cantidad
        WHERE id = v_inventario_id;
        
        -- Registrar movimiento
        INSERT INTO movimientos_inventario (inventario_id, tipo_movimiento, cantidad, motivo, referencia_tipo, usuario_id)
        VALUES (v_inventario_id, 'salida', p_cantidad, 'Venta registrada', 'venta', p_usuario_id);
    END IF;
END //

DELIMITER ;

-- =====================================================
-- ÍNDICES ADICIONALES PARA OPTIMIZACIÓN
-- =====================================================

-- Índices compuestos para consultas frecuentes
CREATE INDEX idx_cosechas_socio_fecha ON cosechas(socio_id, fecha_cosecha);
CREATE INDEX idx_ventas_socio_fecha ON ventas(socio_id, fecha_venta);
CREATE INDEX idx_ventas_cliente_fecha ON ventas(cliente_id, fecha_venta);
CREATE INDEX idx_movimientos_inventario_fecha ON movimientos_inventario(inventario_id, fecha_movimiento);

-- =====================================================
-- COMENTARIOS FINALES
-- =====================================================

-- Este esquema de base de datos está diseñado para:
-- 1. Cumplir con todos los requerimientos funcionales de FLORICOOP
-- 2. Mantener integridad referencial
-- 3. Optimizar consultas frecuentes
-- 4. Permitir escalabilidad futura
-- 5. Facilitar auditorías y reportes
-- 6. Soportar roles diferenciados de usuarios
