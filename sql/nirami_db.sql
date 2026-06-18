-- ============================================================
--  NIRAMI - Base de Datos Completa
--  Motor: MySQL 8.x
--  Proyecto: Ecommerce de Artesanías Colombianas
--  Stack: Java + JSP + Tomcat (NetBeans)
-- ============================================================

CREATE DATABASE IF NOT EXISTS nirami_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE nirami_db;

-- ============================================================
-- 1. ROLES
-- ============================================================
CREATE TABLE roles (
    id_rol        INT          NOT NULL AUTO_INCREMENT,
    nombre        VARCHAR(30)  NOT NULL UNIQUE,   -- ADMIN, VENDEDOR, CLIENTE
    descripcion   VARCHAR(150),
    PRIMARY KEY (id_rol)
) ENGINE=InnoDB;

INSERT INTO roles (nombre, descripcion) VALUES
    ('ADMIN',    'Administrador del sistema con acceso total'),
    ('VENDEDOR', 'Artesano que sube y vende sus productos'),
    ('CLIENTE',  'Comprador de artesanías');

-- ============================================================
-- 2. USUARIOS
-- ============================================================
CREATE TABLE usuarios (
    id_usuario      INT           NOT NULL AUTO_INCREMENT,
    nombre          VARCHAR(100)  NOT NULL,
    correo          VARCHAR(150)  NOT NULL UNIQUE,
    telefono        VARCHAR(20),
    contrasena_hash VARCHAR(255)  NOT NULL,         -- BCrypt hash
    id_rol          INT           NOT NULL,
    foto_perfil     VARCHAR(255)  DEFAULT NULL,     -- ruta relativa en disco
    estado          ENUM('ACTIVO','SUSPENDIDO','BLOQUEADO') NOT NULL DEFAULT 'ACTIVO',
    intentos_fallidos TINYINT     NOT NULL DEFAULT 0,
    fecha_registro  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ultima_sesion   DATETIME      DEFAULT NULL,
    PRIMARY KEY (id_usuario),
    CONSTRAINT fk_usuarios_rol FOREIGN KEY (id_rol) REFERENCES roles(id_rol)
) ENGINE=InnoDB;

-- Admin por defecto (contraseña: Admin@1234 — cambiar en producción)
INSERT INTO usuarios (nombre, correo, telefono, contrasena_hash, id_rol) VALUES
  ('Administrador Nirami', 'admin@nirami.co', '123456789', '$2a$12$doQRMEvnfm20qLdXzsVxUel/3hyryPymb9GZVKwtfyjN6Bpx.D8/S', 1),
  ('Maria Tejidos', 'maria@test.co', '111111111', '$2a$12$v9LdyW8puHGA15MbG/9xPeGEQyoXSdlc2Bg2qPVwGKpMnHFgtopxK', 2),
  ('Carlos Madera', 'carlos@test.co', '222222222', '$2a$12$kDANW/m3HKFLQnp34BhFo.tjhvX1Ax6gfvuI/G5r.8G.GWSSLR.aq', 2),
  ('Lucia Compradora', 'lucia@test.co', '333333333', '$2a$12$9qD1V08I/rz9.dd2eWcVRuZ69KKjqP1R1DBVTJuqtD3Wxdy.pu5Sy', 3),
  ('Pedro Cliente', 'pedro@test.co', '444444444', '$2a$12$8mbmlVgMn5PlLq4S4kswGuCcjRwLcFaQhXmsNLQAhLkvd1fQ/9fsm', 3);

-- ============================================================
-- 3. CATEGORÍAS
-- ============================================================
CREATE TABLE categorias (
    id_categoria  INT          NOT NULL AUTO_INCREMENT,
    nombre        VARCHAR(80)  NOT NULL UNIQUE,
    descripcion   TEXT,
    imagen        VARCHAR(255) DEFAULT NULL,
    estado        ENUM('ACTIVA','SUSPENDIDA') NOT NULL DEFAULT 'ACTIVA',
    fecha_creacion DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_categoria)
) ENGINE=InnoDB;

INSERT INTO categorias (nombre, descripcion) VALUES
    ('Tejidos',   'Mantas, tapetes, mochilas y prendas tejidas a mano'),
    ('Joyería',   'Manillas, aretes, collares y accesorios artesanales'),
    ('Madera',    'Figuras, marcos y utensilios tallados en madera'),
    ('Cerámica',  'Vasijas, platos y adornos en barro y cerámica'),
    ('Bordados',  'Ropa, cuadros y accesorios con bordado artesanal'),
    ('Llaveros',  'Llaveros artesanales en distintos materiales'),
    ('Papel',     'Origami, tarjetas y arte en papel hecho a mano');

-- ============================================================
-- 4. PRODUCTOS
-- ============================================================
CREATE TABLE productos (
    id_producto     INT              NOT NULL AUTO_INCREMENT,
    nombre          VARCHAR(150)     NOT NULL,
    descripcion     TEXT             NOT NULL,
    precio          DECIMAL(12,2)    NOT NULL CHECK (precio > 0),
    stock           INT              NOT NULL DEFAULT 0 CHECK (stock >= 0),
    id_categoria    INT              NOT NULL,
    estado          ENUM('PENDIENTE','APROBADO','RECHAZADO','SUSPENDIDO','EN_CORRECCION')
                                     NOT NULL DEFAULT 'PENDIENTE',
    vistas          INT              NOT NULL DEFAULT 0,
    fecha_creacion  DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion DATETIME     DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_producto),
    CONSTRAINT fk_prod_categoria FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria)
) ENGINE=InnoDB;

-- ============================================================
-- 5. IMÁGENES DE PRODUCTOS
-- ============================================================
CREATE TABLE producto_imagenes (
    id_imagen    INT          NOT NULL AUTO_INCREMENT,
    id_producto  INT          NOT NULL,
    ruta         VARCHAR(255) NOT NULL,   -- ruta relativa en disco (uploads/)
    es_principal TINYINT(1)   NOT NULL DEFAULT 0,
    orden        TINYINT      NOT NULL DEFAULT 0,
    PRIMARY KEY (id_imagen),
    CONSTRAINT fk_img_producto FOREIGN KEY (id_producto) REFERENCES productos(id_producto)
        ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- 6. REVISIONES / MODERACIÓN
-- ============================================================
CREATE TABLE revisiones_producto (
    id_revision    INT       NOT NULL AUTO_INCREMENT,
    id_producto    INT       NOT NULL,
    id_moderador   INT       NOT NULL,
    accion         ENUM('APROBADO','RECHAZADO','EN_CORRECCION') NOT NULL,
    observacion    TEXT      DEFAULT NULL,
    fecha_revision DATETIME  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_revision),
    CONSTRAINT fk_rev_producto   FOREIGN KEY (id_producto)  REFERENCES productos(id_producto),
    CONSTRAINT fk_rev_moderador  FOREIGN KEY (id_moderador) REFERENCES usuarios(id_usuario)
) ENGINE=InnoDB;

-- ============================================================
-- 7. FAVORITOS
-- ============================================================
CREATE TABLE favoritos (
    id_usuario   INT      NOT NULL,
    id_producto  INT      NOT NULL,
    fecha_add    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_usuario, id_producto),
    CONSTRAINT fk_fav_usuario  FOREIGN KEY (id_usuario)  REFERENCES usuarios(id_usuario) ON DELETE CASCADE,
    CONSTRAINT fk_fav_producto FOREIGN KEY (id_producto) REFERENCES productos(id_producto) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- 8. CARRITO
-- ============================================================
-- Asociación entre vendedor y sus productos creados
CREATE TABLE vendedor_productos (
    id_vendedor  INT      NOT NULL,
    id_producto  INT      NOT NULL,
    fecha_asoc   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_vendedor, id_producto),
    CONSTRAINT fk_vp_vendedor FOREIGN KEY (id_vendedor) REFERENCES usuarios(id_usuario),
    CONSTRAINT fk_vp_producto FOREIGN KEY (id_producto) REFERENCES productos(id_producto) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE carrito (
    id_carrito   INT      NOT NULL AUTO_INCREMENT,
    id_usuario   INT      NOT NULL,
    id_producto  INT      NOT NULL,
    cantidad     INT      NOT NULL DEFAULT 1 CHECK (cantidad > 0),
    fecha_add    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_carrito),
    UNIQUE KEY uq_carrito (id_usuario, id_producto),
    CONSTRAINT fk_car_usuario  FOREIGN KEY (id_usuario)  REFERENCES usuarios(id_usuario) ON DELETE CASCADE,
    CONSTRAINT fk_car_producto FOREIGN KEY (id_producto) REFERENCES productos(id_producto) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- 9. ÓRDENES / COMPRAS
-- ============================================================
CREATE TABLE ordenes (
    id_orden        INT              NOT NULL AUTO_INCREMENT,
    id_cliente      INT              NOT NULL,
    subtotal        DECIMAL(12,2)    NOT NULL,
    iva             DECIMAL(12,2)    NOT NULL,       -- 19%
    total           DECIMAL(12,2)    NOT NULL,
    estado          ENUM('PENDIENTE','CONFIRMADA','CANCELADA','ENTREGADA')
                                     NOT NULL DEFAULT 'CONFIRMADA',
    fecha_orden     DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_orden),
    CONSTRAINT fk_orden_cliente FOREIGN KEY (id_cliente) REFERENCES usuarios(id_usuario)
) ENGINE=InnoDB;

-- ============================================================
-- 10. DETALLE DE ÓRDENES
-- ============================================================
CREATE TABLE orden_detalle (
    id_detalle      INT              NOT NULL AUTO_INCREMENT,
    id_orden        INT              NOT NULL,
    id_producto     INT              NOT NULL,
    id_vendedor     INT              NOT NULL,
    cantidad        INT              NOT NULL CHECK (cantidad > 0),
    precio_unitario DECIMAL(12,2)    NOT NULL,
    subtotal_linea  DECIMAL(12,2)    NOT NULL,
    PRIMARY KEY (id_detalle),
    CONSTRAINT fk_det_orden    FOREIGN KEY (id_orden)   REFERENCES ordenes(id_orden),
    CONSTRAINT fk_det_producto FOREIGN KEY (id_producto) REFERENCES productos(id_producto),
    CONSTRAINT fk_det_vendedor FOREIGN KEY (id_vendedor) REFERENCES usuarios(id_usuario)
) ENGINE=InnoDB;

-- ============================================================
-- 11. HISTORIAL RECIENTE (productos vistos)
-- ============================================================
CREATE TABLE historial_reciente (
    id_usuario   INT      NOT NULL,
    id_producto  INT      NOT NULL,
    fecha_vista  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_usuario, id_producto),
    CONSTRAINT fk_hr_usuario  FOREIGN KEY (id_usuario)  REFERENCES usuarios(id_usuario) ON DELETE CASCADE,
    CONSTRAINT fk_hr_producto FOREIGN KEY (id_producto) REFERENCES productos(id_producto) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- 12. NOTIFICACIONES
-- ============================================================
CREATE TABLE notificaciones (
    id_notif    INT          NOT NULL AUTO_INCREMENT,
    id_usuario  INT          NOT NULL,
    mensaje     VARCHAR(300) NOT NULL,
    tipo        ENUM('INFO','EXITO','ADVERTENCIA','ERROR') NOT NULL DEFAULT 'INFO',
    leida       TINYINT(1)   NOT NULL DEFAULT 0,
    fecha       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_notif),
    CONSTRAINT fk_notif_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- 13. PAGOS A VENDEDORES (liquidación)
-- ============================================================
CREATE TABLE pagos_vendedor (
    id_pago        INT              NOT NULL AUTO_INCREMENT,
    id_vendedor    INT              NOT NULL,
    id_orden       INT              NOT NULL,
    monto          DECIMAL(12,2)    NOT NULL,
    estado         ENUM('PENDIENTE','PAGADO') NOT NULL DEFAULT 'PENDIENTE',
    fecha_generado DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_pago     DATETIME         DEFAULT NULL,
    PRIMARY KEY (id_pago),
    CONSTRAINT fk_pago_vendedor FOREIGN KEY (id_vendedor) REFERENCES usuarios(id_usuario),
    CONSTRAINT fk_pago_orden    FOREIGN KEY (id_orden)    REFERENCES ordenes(id_orden)
) ENGINE=InnoDB;

-- ============================================================
-- 14. BÚSQUEDAS RECIENTES
-- ============================================================
CREATE TABLE busquedas_recientes (
    id_busqueda  INT          NOT NULL AUTO_INCREMENT,
    id_usuario   INT          NOT NULL,
    termino      VARCHAR(200) NOT NULL,
    fecha        DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_busqueda),
    CONSTRAINT fk_bus_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- ÍNDICES PARA PERFORMANCE
-- ============================================================
CREATE INDEX idx_productos_estado      ON productos(estado);
CREATE INDEX idx_productos_categoria   ON productos(id_categoria);
CREATE INDEX idx_productos_vistas      ON productos(vistas DESC);
CREATE INDEX idx_ordenes_cliente       ON ordenes(id_cliente);
CREATE INDEX idx_ordenes_fecha         ON ordenes(fecha_orden);
CREATE INDEX idx_orden_detalle_vendedor ON orden_detalle(id_vendedor);
CREATE INDEX idx_notif_usuario_leida   ON notificaciones(id_usuario, leida);
CREATE INDEX idx_pagos_vendedor        ON pagos_vendedor(id_vendedor, estado);

-- ============================================================
-- VISTA: Productos aprobados con info de vendedor y categoría
-- ============================================================
CREATE VIEW v_productos_catalogo AS
SELECT
    p.id_producto,
    p.nombre           AS producto_nombre,
    p.descripcion,
    p.precio,
    p.stock,
    p.vistas,
    p.fecha_creacion,
    c.id_categoria,
    c.nombre           AS categoria_nombre,
    pi.ruta            AS imagen_principal
FROM productos p
JOIN categorias c   ON p.id_categoria = c.id_categoria
LEFT JOIN producto_imagenes pi
    ON pi.id_producto = p.id_producto AND pi.es_principal = 1
WHERE p.estado = 'APROBADO'
  AND p.stock  > 0
  AND c.estado = 'ACTIVA';

-- ============================================================
-- VISTA: Resumen de ventas por vendedor
-- ============================================================
CREATE VIEW v_ventas_vendedor AS
SELECT
    od.id_vendedor,
    u.nombre      AS vendedor_nombre,
    COUNT(DISTINCT o.id_orden)  AS total_ordenes,
    SUM(od.cantidad)            AS total_unidades,
    SUM(od.subtotal_linea)      AS total_ingresos,
    MIN(o.fecha_orden)          AS primera_venta,
    MAX(o.fecha_orden)          AS ultima_venta
FROM orden_detalle od
JOIN ordenes  o ON od.id_orden    = o.id_orden
JOIN usuarios u ON od.id_vendedor = u.id_usuario
WHERE o.estado IN ('CONFIRMADA','ENTREGADA')
GROUP BY od.id_vendedor, u.nombre;

-- ============================================================
-- TRIGGER: Descontar stock al confirmar orden
-- ============================================================
DELIMITER $$
CREATE TRIGGER trg_descontar_stock
AFTER INSERT ON orden_detalle
FOR EACH ROW
BEGIN
    UPDATE productos
    SET stock = stock - NEW.cantidad
    WHERE id_producto = NEW.id_producto;
END$$
DELIMITER ;

-- ============================================================
-- TRIGGER: Generar pago a vendedor al crear detalle de orden
-- ============================================================
DELIMITER $$
CREATE TRIGGER trg_generar_pago
AFTER INSERT ON orden_detalle
FOR EACH ROW
BEGIN
    INSERT INTO pagos_vendedor (id_vendedor, id_orden, monto)
    VALUES (NEW.id_vendedor, NEW.id_orden, NEW.subtotal_linea);
END$$
DELIMITER ;

-- ============================================================
-- TRIGGER: Incrementar vistas al registrar historial reciente
-- ============================================================
DELIMITER $$
CREATE TRIGGER trg_incrementar_vistas
AFTER INSERT ON historial_reciente
FOR EACH ROW
BEGIN
    UPDATE productos
    SET vistas = vistas + 1
    WHERE id_producto = NEW.id_producto;
END$$
DELIMITER ;

-- ============================================================
-- STORED PROCEDURE: Registrar orden completa
-- ============================================================
DELIMITER $$
CREATE PROCEDURE sp_registrar_orden(
    IN p_id_cliente INT,
    IN p_subtotal   DECIMAL(12,2),
    IN p_iva        DECIMAL(12,2),
    IN p_total      DECIMAL(12,2),
    OUT p_id_orden  INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_id_orden = -1;
    END;

    START TRANSACTION;
        INSERT INTO ordenes (id_cliente, subtotal, iva, total, estado)
        VALUES (p_id_cliente, p_subtotal, p_iva, p_total, 'CONFIRMADA');
        SET p_id_orden = LAST_INSERT_ID();
    COMMIT;
END$$
DELIMITER ;

-- ============================================================
-- STORED PROCEDURE: Insertar detalle de orden
-- ============================================================
DELIMITER $$
CREATE PROCEDURE sp_insertar_detalle(
    IN p_id_orden        INT,
    IN p_id_producto     INT,
    IN p_id_vendedor     INT,
    IN p_cantidad        INT,
    IN p_precio_unitario DECIMAL(12,2)
)
BEGIN
    DECLARE v_subtotal DECIMAL(12,2);
    SET v_subtotal = p_cantidad * p_precio_unitario;

    INSERT INTO orden_detalle
        (id_orden, id_producto, id_vendedor, cantidad, precio_unitario, subtotal_linea)
    VALUES
        (p_id_orden, p_id_producto, p_id_vendedor, p_cantidad, p_precio_unitario, v_subtotal);
END$$
DELIMITER ;
