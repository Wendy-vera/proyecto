-- ============================================================
--  NIRAMI — Datos de prueba
--  Ejecutar DESPUÉS de nirami_db.sql
--  Contraseñas de prueba: Test@1234  (debes generar el hash real
--  con PasswordUtil.hashear("Test@1234") y reemplazar el placeholder)
-- ============================================================

USE nirami_db;

-- ────────────────────────────────────────────────────────────
-- USUARIOS DE PRUEBA
-- Contraseña para todos: Test@1234
-- Reemplaza HASH_PLACEHOLDER con el hash generado por
-- util.GenerarHashAdmin (o usa la misma lógica de PasswordUtil)
-- ────────────────────────────────────────────────────────────

INSERT INTO usuarios (nombre, correo, telefono, contrasena_hash, id_rol, estado) VALUES
('María Tejidos',    'maria@test.co',    '3101111111', 'HASH_PLACEHOLDER', 2, 'ACTIVO'),
('Carlos Madera',    'carlos@test.co',   '3102222222', 'HASH_PLACEHOLDER', 2, 'ACTIVO'),
('Lucía Compradora', 'lucia@test.co',    '3103333333', 'HASH_PLACEHOLDER', 3, 'ACTIVO'),
('Pedro Cliente',    'pedro@test.co',    '3104444444', 'HASH_PLACEHOLDER', 3, 'ACTIVO');

-- ────────────────────────────────────────────────────────────
-- PRODUCTOS DE PRUEBA (vendedor IDs 2 y 3 = María y Carlos)
-- ────────────────────────────────────────────────────────────

INSERT INTO productos (nombre, descripcion, precio, stock, id_categoria, id_vendedor, estado, vistas) VALUES
('Mochila Wayuu Colorida',
 'Mochila artesanal tejida a mano por mujeres wayuu de la Guajira. Colores vibrantes, 100% algodón natural. Tamaño mediano, perfecta para el día a día.',
 185000, 8, 1, 2, 'APROBADO', 142),

('Aretes Chaquira Multicolor',
 'Hermosos aretes elaborados con chaquiras de vidrio en colores tropicales. Técnica ancestral indígena. Pesan muy poco, ideales para uso diario.',
 35000, 25, 2, 2, 'APROBADO', 87),

('Manilla Hilo Macramé',
 'Manilla tejida en hilo encerado con técnica de macramé. Cierre ajustable. Disponible en varios colores a pedido.',
 18000, 40, 2, 2, 'APROBADO', 65),

('Figura Elefante en Madera',
 'Elefante tallado a mano en madera de cedro, pintado con pigmentos naturales. Decoración única para tu hogar. Tamaño: 15cm de alto.',
 95000, 5, 3, 3, 'APROBADO', 203),

('Taza Cerámica Artesanal',
 'Taza hecha en cerámica de alta temperatura, decorada con diseños geométricos precolombinos. Capacidad 350ml. Apta para microondas.',
 55000, 12, 4, 3, 'APROBADO', 118),

('Cuadro Bordado Mariposas',
 'Cuadro elaborado en tela lino con bordado a mano de mariposas colombianas. Marco de madera natural. Medidas: 30x40cm.',
 120000, 3, 5, 2, 'PENDIENTE', 0),

('Llavero Crochet Flor',
 'Adorable llavero elaborado en crochet con forma de flor. Disponible en rosa, amarillo y lila. Hecho con hilo de algodón.',
 12000, 50, 6, 2, 'APROBADO', 95),

('Bolso Fique Tejido',
 'Bolso elaborado en fique, fibra natural colombiana. Resistente y ecológico. Diseño exclusivo con motivos de la flora andina.',
 145000, 6, 1, 3, 'APROBADO', 177);

-- ────────────────────────────────────────────────────────────
-- NOTIFICACIONES DE PRUEBA
-- ────────────────────────────────────────────────────────────
INSERT INTO notificaciones (id_usuario, mensaje, tipo) VALUES
(2, '¡Bienvenida a Nirami, María! Empieza subiendo tus primeros productos.', 'EXITO'),
(3, '¡Bienvenido a Nirami, Carlos! Empieza subiendo tus primeros productos.', 'EXITO'),
(4, '¡Bienvenida a Nirami, Lucía! Descubre miles de artesanías colombianas.', 'EXITO'),
(2, 'Tu producto "Mochila Wayuu Colorida" fue aprobado y ya está en la tienda.', 'EXITO'),
(2, 'Tu producto "Cuadro Bordado Mariposas" está pendiente de revisión.', 'INFO');

-- ────────────────────────────────────────────────────────────
-- FAVORITOS DE PRUEBA
-- ────────────────────────────────────────────────────────────
INSERT INTO favoritos (id_usuario, id_producto) VALUES
(4, 1), (4, 4), (4, 7),
(5, 2), (5, 5);

-- ────────────────────────────────────────────────────────────
-- HISTORIAL DE VISTAS
-- ────────────────────────────────────────────────────────────
INSERT INTO historial_reciente (id_usuario, id_producto) VALUES
(4, 1), (4, 2), (4, 4), (4, 7),
(5, 3), (5, 5), (5, 8);

-- ────────────────────────────────────────────────────────────
-- ORDEN DE PRUEBA (cliente Lucía compra a María y Carlos)
-- ────────────────────────────────────────────────────────────
INSERT INTO ordenes (id_cliente, subtotal, iva, total, estado) VALUES
(4, 220000.00, 41800.00, 261800.00, 'CONFIRMADA');

SET @id_orden = LAST_INSERT_ID();

INSERT INTO orden_detalle (id_orden, id_producto, id_vendedor, cantidad, precio_unitario, subtotal_linea) VALUES
(@id_orden, 1, 2, 1, 185000.00, 185000.00),
(@id_orden, 7, 2, 1,  12000.00,  12000.00),
(@id_orden, 5, 3, 1,  23000.00,  23000.00);

-- Nota: los triggers generarán automáticamente los registros en pagos_vendedor
-- y decrementarán el stock al insertar los detalles.

SELECT '✅ Datos de prueba insertados correctamente.' AS resultado;
