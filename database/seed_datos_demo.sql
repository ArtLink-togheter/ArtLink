

USE artlink;


SET @pass = '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi';


INSERT INTO usuarios (nombres, apellidos, correo, contrasena, telefono, id_rol, estado) VALUES
('Admin',           'Sistema',      'admin@artlink.co',       @pass, '3000000000', 1, 'activo'),
('Papelería',       'El Artista',   'elartista@correo.com',   @pass, '3001234567', 3, 'activo'),
('Distribuidora',   'Bellas Artes', 'bellasartes@correo.com', @pass, '3019876543', 3, 'activo'),
('María',           'Artista',      'maria@artlink.co',       @pass, '3101112233', 2, 'activo'),
('Valentina',       'Ríos',         'valentina@artlink.co',   @pass, '3102223344', 2, 'activo');


INSERT INTO tiendas (id_usuario, nombre_tienda, direccion_textual, barrio, ciudad, telefono, correo_contacto, latitud, longitud, hora_apertura, hora_cierre, dias_atencion, observaciones_horario) VALUES
(2, 'Papelería El Artista',       'Cr 45 #52-30',      'Laureles',  'Medellín', '3001234567', 'elartista@correo.com',   6.2442030, -75.5812120, '08:00:00', '19:00:00', 'Lun – Sáb', NULL),
(3, 'Distribuidora Bellas Artes', 'Av El Poblado #16-43','El Poblado','Medellín', '3019876543', 'bellasartes@correo.com', 6.2087000, -75.5675000, '09:00:00', '18:00:00', 'Lun – Vie', NULL);

-- Productos (categorías: 1=Pinturas, 2=Papelería técnica, 3=Lienzos, 4=Herramientas, 5=Sketchbooks, 6=Otros)
INSERT INTO productos (id_tienda, id_categoria, nombre, descripcion, marca, precio, stock, disponibilidad) VALUES
(1, 3, 'Lienzo 40x50 cm — Tela tensada',     'Lienzo profesional con tela tensada',  'ArtPro',    18500.00, 24, 'activo'),
(1, 4, 'Delineador negro permanente',         'Delineador de punta fina',             'Pilot',      4200.00, 58, 'activo'),
(1, 5, 'Sketchbook A4 — 120 hojas',         'Cuaderno de bocetos A4',               'Canson',    28000.00,  3, 'activo'),
(1, 1, 'Acrílico Titan 200ml — Blanco',       'Pintura acrílica blanca',              'Titan',     32000.00,  0, 'inactivo'),
(1, 2, 'Bitácora cuero A5 — 200 hojas',      'Bitácora de cuero sintético',          'Moleskine', 45000.00, 11, 'activo'),
(2, 1, 'Acrílico Titan 200ml — Azul cobalto', 'Pintura acrílica azul',                'Titan',     32000.00, 15, 'activo'),
(2, 3, 'Lienzo 40x50 cm — Cartón entelado',   'Lienzo económico cartón entelado',     'Local',     14900.00, 30, 'activo');

-- Carrito demo para artista María (id_usuario=4)
INSERT INTO carritos (id_usuario) VALUES (4);
INSERT INTO carrito_items (id_carrito, id_producto, id_tienda, cantidad, precio_unitario) VALUES
(1, 1, 1, 2, 18500.00),
(1, 2, 1, 5,  4200.00),
(1, 6, 2, 2, 32000.00);

-- Pedidos demo
INSERT INTO pedidos (id_artista, id_tienda, estado, total) VALUES
(5, 1, 'Pendiente',          52000.00),
(4, 1, 'Confirmado',        124000.00),
(5, 1, 'Listo para recoger', 90000.00);

INSERT INTO pedido_items (id_pedido, id_producto, nombre_producto, cantidad, precio_unitario) VALUES
(1, 1, 'Lienzo 40x50 cm — Tela tensada', 2, 18500.00),
(1, 2, 'Delineador negro permanente',    5,  4200.00),
(2, 3, 'Sketchbook A4 — 120 hojas',      1, 28000.00),
(2, 1, 'Acrílico Titan 200ml — Blanco',  3, 32000.00),
(3, 5, 'Bitácora cuero A5 — 200 hojas',  2, 45000.00);

-- Búsquedas demo (RF-4.4)
INSERT INTO busquedas (id_usuario, termino, id_categoria, precio_min, precio_max, distancia_max_km, resultados_encontrados) VALUES
(4, 'lienzo 40x50', 3, 5000, 80000, 5.00, 8),
(4, 'delineador',     4, NULL, NULL,  NULL, 12),
(5, 'sketchbook',     5, 10000, 50000, 3.00, 5),
(4, 'acrílico',       1, 20000, 40000, 10.00, 6);
