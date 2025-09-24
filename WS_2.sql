-- =========================================================
-- ERP - Esquema base (MariaDB/MySQL)
-- Incluye: Clientes, Articulos, Usuarios, Ventas, Detalle Ventas, Comprobantes
-- Stock de articulos se actualiza automáticamente vía triggers
-- =========================================================

-- Recomendado para consistencia de caracteres
SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

-- Crear base de datos
CREATE DATABASE IF NOT EXISTS `erp_db`
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_general_ci;

USE `erp_db`;

-- Asegurar motor InnoDB para FKs
SET @old_sql_notes = @@sql_notes;
SET sql_notes = 0;

-- =========================================================
-- Tabla: clientes
-- =========================================================
CREATE TABLE IF NOT EXISTS `clientes` (
  `id_cliente` INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del cliente',
  `nombre` VARCHAR(150) NOT NULL COMMENT 'Nombre o razón social',
  `dirección` VARCHAR(200) NULL COMMENT 'Dirección principal del cliente',
  `teléfono` VARCHAR(50) NULL COMMENT 'Teléfono de contacto',
  `correo` VARCHAR(150) NULL COMMENT 'Correo electrónico (único si se provee)',
  `cuit_cuil` VARCHAR(20) NULL COMMENT 'CUIT/CUIL (único si se provee)',
  `tipo_cliente` ENUM('particular','empresa') NOT NULL DEFAULT 'particular' COMMENT 'Tipo de cliente',
  `estado` VARCHAR(30) NOT NULL DEFAULT 'activo' COMMENT 'Estado del registro',
  `fecha_creación` DATE NOT NULL DEFAULT (CURRENT_DATE) COMMENT 'Fecha de alta',
  `fecha_baja` DATE NULL COMMENT 'Fecha de baja lógica',
  PRIMARY KEY (`id_cliente`),
  UNIQUE KEY `uq_clientes_correo` (`correo`),
  UNIQUE KEY `uq_clientes_cuit_cuil` (`cuit_cuil`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
COMMENT='Maestro de clientes';

-- =========================================================
-- Tabla: articulos
-- =========================================================
CREATE TABLE IF NOT EXISTS `articulos` (
  `id_articulo` INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del artículo',
  `nombre` VARCHAR(150) NOT NULL COMMENT 'Nombre del artículo',
  `codigo` VARCHAR(60) NOT NULL COMMENT 'Código único del artículo',
  `categoria` VARCHAR(100) NULL COMMENT 'Categoría del artículo',
  `precio` DECIMAL(15,2) UNSIGNED NOT NULL DEFAULT 0.00 COMMENT 'Precio de lista',
  `stock` INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Stock disponible (unidades)',
  `estado` VARCHAR(30) NOT NULL DEFAULT 'activo' COMMENT 'Estado del artículo',
  `fecha_creación` DATE NOT NULL DEFAULT (CURRENT_DATE) COMMENT 'Fecha de alta',
  `fecha_baja` DATE NULL COMMENT 'Fecha de baja lógica',
  PRIMARY KEY (`id_articulo`),
  UNIQUE KEY `uq_articulos_codigo` (`codigo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
COMMENT='Maestro de artículos';

-- =========================================================
-- Tabla: usuarios
-- Nota: almacenar contraseñas hasheadas (p.ej. bcrypt) en esta columna
-- =========================================================
CREATE TABLE IF NOT EXISTS `usuarios` (
  `id_usuario` INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del usuario',
  `nombre` VARCHAR(100) NOT NULL COMMENT 'Nombre del usuario',
  `apellido` VARCHAR(100) NOT NULL COMMENT 'Apellido del usuario',
  `correo` VARCHAR(150) NOT NULL COMMENT 'Correo electrónico (login, único)',
  `rol` VARCHAR(60) NOT NULL COMMENT 'Rol del usuario (p.ej. admin, ventas)',
  `contraseña` VARCHAR(255) NOT NULL COMMENT 'Contraseña hasheada',
  `permisos` VARCHAR(255) NULL COMMENT 'Permisos específicos (opcional)',
  `estado` VARCHAR(30) NOT NULL DEFAULT 'activo' COMMENT 'Estado del usuario',
  `fecha_creación` DATE NOT NULL DEFAULT (CURRENT_DATE) COMMENT 'Fecha de alta',
  `fecha_baja` DATE NULL COMMENT 'Fecha de baja lógica',
  PRIMARY KEY (`id_usuario`),
  UNIQUE KEY `uq_usuarios_correo` (`correo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
COMMENT='Usuarios del sistema';

-- =========================================================
-- Tabla: comprobantes_pago
-- =========================================================
CREATE TABLE IF NOT EXISTS `comprobantes_pago` (
  `id_comprobante` INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del comprobante',
  `tipo_comprobante` ENUM('factura','ticket','recibo') NOT NULL COMMENT 'Tipo de comprobante',
  `fecha_emisión` DATE NOT NULL DEFAULT (CURRENT_DATE) COMMENT 'Fecha de emisión',
  `monto` DECIMAL(15,2) UNSIGNED NOT NULL DEFAULT 0.00 COMMENT 'Monto del comprobante',
  `estado_pago` ENUM('pendiente','pagado') NOT NULL DEFAULT 'pendiente' COMMENT 'Estado del pago',
  PRIMARY KEY (`id_comprobante`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
COMMENT='Comprobantes de pago asociados a ventas';

-- =========================================================
-- Tabla: ventas
-- =========================================================
CREATE TABLE IF NOT EXISTS `ventas` (
  `id_venta` INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador único de la venta',
  `id_cliente` INT UNSIGNED NOT NULL COMMENT 'FK a clientes.id_cliente',
  `fecha_venta` DATE NOT NULL DEFAULT (CURRENT_DATE) COMMENT 'Fecha de la venta',
  `total` DECIMAL(15,2) UNSIGNED NOT NULL DEFAULT 0.00 COMMENT 'Importe total de la venta',
  `id_comprobante` INT UNSIGNED NULL COMMENT 'FK a comprobantes_pago.id_comprobante',
  PRIMARY KEY (`id_venta`),
  KEY `fk_ventas_cliente_idx` (`id_cliente`),
  KEY `fk_ventas_comprobante_idx` (`id_comprobante`),
  CONSTRAINT `fk_ventas_cliente`
    FOREIGN KEY (`id_cliente`) REFERENCES `clientes`(`id_cliente`)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT `fk_ventas_comprobante`
    FOREIGN KEY (`id_comprobante`) REFERENCES `comprobantes_pago`(`id_comprobante`)
    ON UPDATE RESTRICT ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
COMMENT='Cabecera de ventas';

-- =========================================================
-- Tabla: detalle_ventas
-- =========================================================
CREATE TABLE IF NOT EXISTS `detalle_ventas` (
  `id_detalle` INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del detalle',
  `id_venta` INT UNSIGNED NOT NULL COMMENT 'FK a ventas.id_venta',
  `id_articulo` INT UNSIGNED NOT NULL COMMENT 'FK a articulos.id_articulo',
  `cantidad` INT UNSIGNED NOT NULL COMMENT 'Unidades vendidas',
  `precio_unitario` DECIMAL(15,2) UNSIGNED NOT NULL COMMENT 'Precio unitario al momento de la venta',
  PRIMARY KEY (`id_detalle`),
  KEY `fk_detalle_venta_idx` (`id_venta`),
  KEY `fk_detalle_articulo_idx` (`id_articulo`),
  CONSTRAINT `fk_detalle_venta`
    FOREIGN KEY (`id_venta`) REFERENCES `ventas`(`id_venta`)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_detalle_articulo`
    FOREIGN KEY (`id_articulo`) REFERENCES `articulos`(`id_articulo`)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
COMMENT='Detalle de artículos por venta';

SET sql_notes = @old_sql_notes;

-- =========================================================
-- Triggers de stock (actualización automática)
-- Nota: Robustecemos con INSERT/UPDATE/DELETE en detalle_ventas
-- =========================================================
DELIMITER $$

-- Al crear detalle: descuenta stock
DROP TRIGGER IF EXISTS `trg_detalle_ventas_ai_descontar_stock` $$
CREATE TRIGGER `trg_detalle_ventas_ai_descontar_stock`
AFTER INSERT ON `detalle_ventas`
FOR EACH ROW
BEGIN
  UPDATE `articulos`
    SET `stock` = `stock` - NEW.`cantidad`
  WHERE `id_articulo` = NEW.`id_articulo`;
END $$

-- Al modificar detalle: ajusta por diferencia
DROP TRIGGER IF EXISTS `trg_detalle_ventas_au_ajustar_stock` $$
CREATE TRIGGER `trg_detalle_ventas_au_ajustar_stock`
AFTER UPDATE ON `detalle_ventas`
FOR EACH ROW
BEGIN
  IF NEW.`id_articulo` = OLD.`id_articulo` THEN
    UPDATE `articulos`
      SET `stock` = `stock` - (NEW.`cantidad` - OLD.`cantidad`)
    WHERE `id_articulo` = NEW.`id_articulo`;
  ELSE
    -- Restaurar stock del artículo anterior
    UPDATE `articulos`
      SET `stock` = `stock` + OLD.`cantidad`
    WHERE `id_articulo` = OLD.`id_articulo`;
    -- Descontar stock del nuevo artículo
    UPDATE `articulos`
      SET `stock` = `stock` - NEW.`cantidad`
    WHERE `id_articulo` = NEW.`id_articulo`;
  END IF;
END $$

-- Al borrar detalle: restaura stock
DROP TRIGGER IF EXISTS `trg_detalle_ventas_ad_restaurar_stock` $$
CREATE TRIGGER `trg_detalle_ventas_ad_restaurar_stock`
AFTER DELETE ON `detalle_ventas`
FOR EACH ROW
BEGIN
  UPDATE `articulos`
    SET `stock` = `stock` + OLD.`cantidad`
  WHERE `id_articulo` = OLD.`id_articulo`;
END $$

DELIMITER ;

-- =========================================================
-- Restricción opcional para evitar stock negativo (via CHECK o evento)
-- Nota: MariaDB respeta CHECK; MySQL <8.0.16 lo ignora. Usamos SIGNAL en triggers.
-- =========================================================
DELIMITER $$

DROP TRIGGER IF EXISTS `trg_articulos_bu_validar_stock_no_negativo` $$
CREATE TRIGGER `trg_articulos_bu_validar_stock_no_negativo`
BEFORE UPDATE ON `articulos`
FOR EACH ROW
BEGIN
  IF NEW.`stock` < 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Stock no puede ser negativo';
  END IF;
END $$

DROP TRIGGER IF EXISTS `trg_articulos_bi_validar_stock_no_negativo` $$
CREATE TRIGGER `trg_articulos_bi_validar_stock_no_negativo`
BEFORE INSERT ON `articulos`
FOR EACH ROW
BEGIN
  IF NEW.`stock` < 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Stock no puede ser negativo';
  END IF;
END $$

DELIMITER ;

-- =========================================================
-- Índices adicionales recomendados
-- =========================================================
CREATE INDEX `idx_clientes_nombre` ON `clientes`(`nombre`);
CREATE INDEX `idx_articulos_nombre` ON `articulos`(`nombre`);
CREATE INDEX `idx_ventas_fecha` ON `ventas`(`fecha_venta`);