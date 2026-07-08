
CREATE DATABASE IF NOT EXISTS artlink
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE artlink;


CREATE TABLE roles (
    id_rol          INT           AUTO_INCREMENT PRIMARY KEY,
    nombre_rol      VARCHAR(50)   NOT NULL UNIQUE,
    descripcion     VARCHAR(255)  NOT NULL,
    modulos         TEXT          NOT NULL COMMENT 'Lista de módulos permitidos separados por coma',
    estado          ENUM('activo','inactivo') NOT NULL DEFAULT 'activo',
    fecha_creacion  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_cambio    DATETIME      NULL,
    usuario_cambio  INT           NULL
) ENGINE=InnoDB COMMENT='RF-1.0 al RF-1.5 — Configuración de roles y permisos';

INSERT INTO roles (nombre_rol, descripcion, modulos) VALUES
('Administrador', 'Control total de la plataforma', 'usuarios,roles,catalogo,busqueda,tiendas,pedidos,reportes,moderacion'),
('Artista',       'Busqueda, comparacion y reserva de materiales', 'busqueda,tiendas,carrito,reservas,perfil'),
('Papeleria',     'Gestion de catalogo, tienda y pedidos recibidos', 'catalogo,tienda,pedidos,perfil');




CREATE TABLE usuarios (
    id_usuario      INT           AUTO_INCREMENT PRIMARY KEY,
    nombres         VARCHAR(100)  NOT NULL,
    apellidos       VARCHAR(100)  NOT NULL,
    correo          VARCHAR(150)  NOT NULL UNIQUE,
    contrasena      VARCHAR(255)  NOT NULL COMMENT 'Hash bcrypt',
    telefono        VARCHAR(15)   NULL,
    direccion       VARCHAR(255)  NULL,
    id_rol          INT           NOT NULL,
    estado          ENUM('activo','inactivo') NOT NULL DEFAULT 'activo',
    token_recuperacion  VARCHAR(255) NULL,
    token_expira        DATETIME     NULL,
    intentos_fallidos   TINYINT      NOT NULL DEFAULT 0,
    bloqueado_hasta     DATETIME     NULL,
    ultimo_login        DATETIME     NULL,
    fecha_registro      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_cambio        DATETIME     NULL,
    CONSTRAINT fk_usuarios_rol FOREIGN KEY (id_rol) REFERENCES roles(id_rol)
) ENGINE=InnoDB COMMENT='RF-2.0 al RF-2.7 — Gestión de usuarios';




CREATE TABLE sesiones (
    id_sesion       INT           AUTO_INCREMENT PRIMARY KEY,
    id_usuario      INT           NOT NULL,
    fecha_login     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_logout    DATETIME      NULL,
    ip_acceso       VARCHAR(45)   NULL,
    CONSTRAINT fk_sesiones_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
) ENGINE=InnoDB COMMENT='RF-2.4, RF-2.6 — Registro de sesiones';




CREATE TABLE tiendas (
    id_tienda           INT           AUTO_INCREMENT PRIMARY KEY,
    id_usuario          INT           NOT NULL UNIQUE COMMENT 'Usuario con rol Papelería',
    nombre_tienda       VARCHAR(150)  NOT NULL,
    descripcion         TEXT          NULL,
    direccion_textual   VARCHAR(255)  NOT NULL,
    barrio              VARCHAR(100)  NOT NULL,
    ciudad              VARCHAR(100)  NOT NULL DEFAULT 'Medellín',
    telefono            VARCHAR(15)   NOT NULL,
    correo_contacto     VARCHAR(150)  NULL,
    latitud             DECIMAL(10,7) NULL,
    longitud            DECIMAL(10,7) NULL,
    hora_apertura       TIME          NULL,
    hora_cierre         TIME          NULL,
    dias_atencion       VARCHAR(100)  NULL COMMENT 'Ej: Lunes a Viernes',
    observaciones_horario VARCHAR(255) NULL,
    estado              ENUM('activo','inactivo') NOT NULL DEFAULT 'activo',
    total_consultas     INT           NOT NULL DEFAULT 0,
    fecha_registro      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_ubicacion     DATETIME      NULL,
    CONSTRAINT fk_tiendas_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
) ENGINE=InnoDB COMMENT='RF-5.0 al RF-5.3 — Perfil y ubicación de tiendas';




CREATE TABLE categorias (
    id_categoria    INT           AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(100)  NOT NULL UNIQUE,
    descripcion     VARCHAR(255)  NULL,
    estado          ENUM('activo','inactivo') NOT NULL DEFAULT 'activo'
) ENGINE=InnoDB COMMENT='RF-3.0, RF-4.2 — Categorías de productos';

INSERT INTO categorias (nombre, descripcion) VALUES
('Pinturas',          'Acrílicos, óleos, acuarelas y afines'),
('Papelería técnica', 'Hojas, cartulinas, papel especial, bitácoras'),
('Lienzos',           'Lienzos de tela, madera y cartón'),
('Herramientas',      'Pinceles, espátulas, delineadores, lápices'),
('Sketchbooks',       'Cuadernos de bocetos y libretas de dibujo'),
('Otros',             'Materiales que no entran en las categorías anteriores');



CREATE TABLE productos (
    id_producto     INT           AUTO_INCREMENT PRIMARY KEY,
    id_tienda       INT           NOT NULL,
    id_categoria    INT           NOT NULL,
    nombre          VARCHAR(150)  NOT NULL,
    descripcion     TEXT          NULL,
    marca           VARCHAR(100)  NULL,
    precio          DECIMAL(10,2) NOT NULL,
    stock           INT           NOT NULL DEFAULT 0,
    disponibilidad  ENUM('activo','inactivo') NOT NULL DEFAULT 'activo',
    fecha_publicacion DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion DATETIME  NULL,
    CONSTRAINT fk_productos_tienda    FOREIGN KEY (id_tienda)    REFERENCES tiendas(id_tienda),
    CONSTRAINT fk_productos_categoria FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria),
    CONSTRAINT chk_precio_positivo    CHECK (precio > 0),
    CONSTRAINT chk_stock_positivo     CHECK (stock >= 0)
) ENGINE=InnoDB COMMENT='RF-3.0 al RF-3.4 — Catálogo de productos';




CREATE TABLE busquedas (
    id_busqueda     INT           AUTO_INCREMENT PRIMARY KEY,
    id_usuario      INT           NULL COMMENT 'NULL si no inició sesión',
    termino         VARCHAR(255)  NOT NULL,
    id_categoria    INT           NULL,
    precio_min      DECIMAL(10,2) NULL,
    precio_max      DECIMAL(10,2) NULL,
    distancia_max_km DECIMAL(5,2) NULL,
    latitud_usuario DECIMAL(10,7) NULL,
    longitud_usuario DECIMAL(10,7) NULL,
    resultados_encontrados INT    NOT NULL DEFAULT 0,
    fecha_busqueda  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_busquedas_usuario   FOREIGN KEY (id_usuario)   REFERENCES usuarios(id_usuario),
    CONSTRAINT fk_busquedas_categoria FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria)
) ENGINE=InnoDB COMMENT='RF-4.0, RF-4.4 — Registro de búsquedas para reportes';




CREATE TABLE consultas_tienda (
    id_consulta     INT           AUTO_INCREMENT PRIMARY KEY,
    id_tienda       INT           NOT NULL,
    id_usuario      INT           NULL,
    fecha_consulta  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_consultas_tienda   FOREIGN KEY (id_tienda)  REFERENCES tiendas(id_tienda),
    CONSTRAINT fk_consultas_usuario  FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
) ENGINE=InnoDB COMMENT='RF-5.2 — Registro de visitas a perfiles de tienda';




CREATE TABLE carritos (
    id_carrito      INT           AUTO_INCREMENT PRIMARY KEY,
    id_usuario      INT           NOT NULL UNIQUE COMMENT 'Un carrito activo por artista',
    fecha_creacion  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion DATETIME  NULL,
    CONSTRAINT fk_carrito_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
) ENGINE=InnoDB COMMENT='RF-6.0 al RF-6.3 — Carrito de reserva del artista';


            

CREATE TABLE carrito_items (
    id_item         INT           AUTO_INCREMENT PRIMARY KEY,
    id_carrito      INT           NOT NULL,
    id_producto     INT           NOT NULL,
    id_tienda       INT           NOT NULL,
    cantidad        INT           NOT NULL DEFAULT 1,
    precio_unitario DECIMAL(10,2) NOT NULL COMMENT 'Precio al momento de agregar',
    subtotal        DECIMAL(10,2) GENERATED ALWAYS AS (cantidad * precio_unitario) STORED,
    fecha_agregado  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_item_carrito   FOREIGN KEY (id_carrito)  REFERENCES carritos(id_carrito) ON DELETE CASCADE,
    CONSTRAINT fk_item_producto  FOREIGN KEY (id_producto) REFERENCES productos(id_producto),
    CONSTRAINT fk_item_tienda    FOREIGN KEY (id_tienda)   REFERENCES tiendas(id_tienda),
    CONSTRAINT chk_cantidad_positiva CHECK (cantidad > 0),
    UNIQUE KEY uk_carrito_producto (id_carrito, id_producto)
) ENGINE=InnoDB COMMENT='RF-6.0 al RF-6.3 — Ítems del carrito';




CREATE TABLE pedidos (
    id_pedido       INT           AUTO_INCREMENT PRIMARY KEY,
    id_artista      INT           NOT NULL,
    id_tienda       INT           NOT NULL,
    estado          ENUM('Pendiente','Confirmado','Listo para recoger','Cancelado')
                NOT NULL DEFAULT 'Pendiente',
    total           DECIMAL(10,2) NOT NULL,
    fecha_reserva   DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_cambio_estado DATETIME  NULL,
    usuario_cambio_estado INT     NULL,
    notificacion_enviada  TINYINT(1) NOT NULL DEFAULT 0,
    CONSTRAINT fk_pedido_artista FOREIGN KEY (id_artista) REFERENCES usuarios(id_usuario),
    CONSTRAINT fk_pedido_tienda  FOREIGN KEY (id_tienda)  REFERENCES tiendas(id_tienda)
) ENGINE=InnoDB COMMENT='RF-6.4 al RF-6.8 — Pedidos/Reservas';


CREATE TABLE pedido_items (
    id_item_pedido  INT           AUTO_INCREMENT PRIMARY KEY,
    id_pedido       INT           NOT NULL,
    id_producto     INT           NOT NULL,
    nombre_producto VARCHAR(150)  NOT NULL COMMENT 'Snapshot del nombre al momento de la reserva',
    cantidad        INT           NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    subtotal        DECIMAL(10,2) GENERATED ALWAYS AS (cantidad * precio_unitario) STORED,
    CONSTRAINT fk_pedido_item_pedido   FOREIGN KEY (id_pedido)   REFERENCES pedidos(id_pedido) ON DELETE CASCADE,
    CONSTRAINT fk_pedido_item_producto FOREIGN KEY (id_producto) REFERENCES productos(id_producto)
) ENGINE=InnoDB COMMENT='RF-6.4, RF-6.7 — Detalle de productos en cada pedido';




CREATE TABLE notificaciones (
    id_notificacion INT           AUTO_INCREMENT PRIMARY KEY,
    id_usuario      INT           NOT NULL COMMENT 'Papelería que recibe la notificación',
    id_pedido       INT           NOT NULL,
    mensaje         TEXT          NOT NULL,
    leida           TINYINT(1)    NOT NULL DEFAULT 0,
    fecha_creacion  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_lectura   DATETIME      NULL,
    CONSTRAINT fk_notif_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario),
    CONSTRAINT fk_notif_pedido  FOREIGN KEY (id_pedido)  REFERENCES pedidos(id_pedido)
) ENGINE=InnoDB COMMENT='RF-6.6 — Notificaciones de reserva para la papelería';




CREATE TABLE moderacion (
    id_moderacion   INT           AUTO_INCREMENT PRIMARY KEY,
    id_administrador INT          NOT NULL,
    id_producto     INT           NOT NULL,
    motivo          TEXT          NOT NULL,
    accion          ENUM('desactivado','reactivado') NOT NULL,
    fecha_accion    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_moderacion_admin    FOREIGN KEY (id_administrador) REFERENCES usuarios(id_usuario),
    CONSTRAINT fk_moderacion_producto FOREIGN KEY (id_producto)      REFERENCES productos(id_producto)
) ENGINE=InnoDB COMMENT='RF-7.0 — Moderación de productos por el administrador';



CREATE TABLE historial_cambios_pedido (
    id_historial    INT           AUTO_INCREMENT PRIMARY KEY,
    id_pedido       INT           NOT NULL,
    estado_anterior ENUM('Pendiente','Confirmado','Listo para recoger','Cancelado'),
    estado_nuevo    ENUM('Pendiente','Confirmado','Listo para recoger','Cancelado') NOT NULL,
    id_usuario      INT           NOT NULL,
    fecha_cambio    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_historial_pedido  FOREIGN KEY (id_pedido)  REFERENCES pedidos(id_pedido),
    CONSTRAINT fk_historial_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
) ENGINE=InnoDB COMMENT='RF-6.8 — Auditoría de cambios de estado de pedidos';






DELIMITER $$



CREATE TRIGGER trg_bloqueo_intentos_fallidos
BEFORE UPDATE ON usuarios
FOR EACH ROW
BEGIN
    IF NEW.intentos_fallidos >= 5 AND OLD.intentos_fallidos < 5 THEN
        SET NEW.bloqueado_hasta = DATE_ADD(NOW(), INTERVAL 15 MINUTE);
    END IF;
   
    IF NEW.intentos_fallidos = 0 THEN
        SET NEW.bloqueado_hasta = NULL;
    END IF;
END$$



CREATE TRIGGER trg_registrar_fecha_cambio_usuario
BEFORE UPDATE ON usuarios
FOR EACH ROW
BEGIN
    SET NEW.fecha_cambio = NOW();
END$$


CREATE TRIGGER trg_validar_stock_carrito
BEFORE INSERT ON carrito_items
FOR EACH ROW
BEGIN
    DECLARE stock_disponible INT;
    DECLARE disponibilidad_prod VARCHAR(10);

    SELECT stock, disponibilidad
    INTO stock_disponible, disponibilidad_prod
    FROM productos
    WHERE id_producto = NEW.id_producto;

    IF disponibilidad_prod = 'inactivo' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El producto no está disponible en este momento.';
    END IF;

    IF NEW.cantidad > stock_disponible THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La cantidad solicitada supera el stock disponible.';
    END IF;
END$$


CREATE TRIGGER trg_validar_stock_modificacion_carrito
BEFORE UPDATE ON carrito_items
FOR EACH ROW
BEGIN
    DECLARE stock_disponible INT;

    SELECT stock INTO stock_disponible
    FROM productos
    WHERE id_producto = NEW.id_producto;

    IF NEW.cantidad > stock_disponible THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La cantidad solicitada supera el stock disponible.';
    END IF;

    IF NEW.cantidad <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La cantidad debe ser mayor a cero.';
    END IF;
END$$




CREATE TRIGGER trg_actualizar_carrito_fecha
AFTER UPDATE ON carrito_items
FOR EACH ROW
BEGIN
    UPDATE carritos
    SET fecha_actualizacion = NOW()
    WHERE id_carrito = NEW.id_carrito;
END$$



CREATE TRIGGER trg_notificar_papeleria_nueva_reserva
AFTER INSERT ON pedidos
FOR EACH ROW
BEGIN
    DECLARE id_usuario_tienda INT;
    DECLARE nombre_artista VARCHAR(255);

    
    SELECT id_usuario INTO id_usuario_tienda
    FROM tiendas
    WHERE id_tienda = NEW.id_tienda;

    
    SELECT CONCAT(nombres, ' ', apellidos) INTO nombre_artista
    FROM usuarios
    WHERE id_usuario = NEW.id_artista;


    INSERT INTO notificaciones (id_usuario, id_pedido, mensaje)
    VALUES (
        id_usuario_tienda,
        NEW.id_pedido,
        CONCAT(
            'Nueva reserva #', NEW.id_pedido,
            ' del artista ', nombre_artista,
            '. Total: $', FORMAT(NEW.total, 0),
            '. Fecha: ', DATE_FORMAT(NEW.fecha_reserva, '%d/%m/%Y %H:%i')
        )
    );

    
    UPDATE pedidos SET notificacion_enviada = 1 WHERE id_pedido = NEW.id_pedido;
END$$




CREATE TRIGGER trg_registrar_historial_cambio_pedido
AFTER UPDATE ON pedidos
FOR EACH ROW
BEGIN
    IF OLD.estado <> NEW.estado THEN
        INSERT INTO historial_cambios_pedido
            (id_pedido, estado_anterior, estado_nuevo, id_usuario)
        VALUES
            (NEW.id_pedido, OLD.estado, NEW.estado, NEW.usuario_cambio_estado);

       
        UPDATE pedidos
        SET fecha_cambio_estado = NOW()
        WHERE id_pedido = NEW.id_pedido;
    END IF;
END$$


CREATE TRIGGER trg_bloquear_reversion_cancelado
BEFORE UPDATE ON pedidos
FOR EACH ROW
BEGIN
    IF OLD.estado = 'Cancelado' AND NEW.estado <> 'Cancelado' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se puede cambiar el estado de un pedido cancelado.';
    END IF;
END$$


CREATE TRIGGER trg_descontar_stock_al_confirmar
AFTER UPDATE ON pedidos
FOR EACH ROW
BEGIN
    IF OLD.estado = 'Pendiente' AND NEW.estado = 'Confirmado' THEN
        UPDATE productos p
        INNER JOIN pedido_items pi ON p.id_producto = pi.id_producto
        SET p.stock = p.stock - pi.cantidad
        WHERE pi.id_pedido = NEW.id_pedido;

       
        UPDATE productos p
        INNER JOIN pedido_items pi ON p.id_producto = pi.id_producto
        SET p.disponibilidad = 'inactivo'
        WHERE pi.id_pedido = NEW.id_pedido
          AND p.stock <= 0;
    END IF;
END$$



CREATE TRIGGER trg_contador_consultas_tienda
AFTER INSERT ON consultas_tienda
FOR EACH ROW
BEGIN
    UPDATE tiendas
    SET total_consultas = total_consultas + 1
    WHERE id_tienda = NEW.id_tienda;
END$$



CREATE TRIGGER trg_registrar_ubicacion_tienda
BEFORE UPDATE ON tiendas
FOR EACH ROW
BEGIN
    IF (NEW.latitud IS NOT NULL AND OLD.latitud IS NULL)
    OR (NEW.longitud IS NOT NULL AND OLD.longitud IS NULL)
    OR (NEW.latitud <> OLD.latitud)
    OR (NEW.longitud <> OLD.longitud) THEN
        SET NEW.fecha_ubicacion = NOW();
    END IF;
END$$



CREATE TRIGGER trg_actualizar_fecha_producto
BEFORE UPDATE ON productos
FOR EACH ROW
BEGIN
    SET NEW.fecha_actualizacion = NOW();
END$$



CREATE TRIGGER trg_validar_precio_producto
BEFORE INSERT ON productos
FOR EACH ROW
BEGIN
    IF NEW.precio <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El precio del producto debe ser mayor a cero.';
    END IF;
    IF NEW.stock < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El stock no puede ser un valor negativo.';
    END IF;
END$$

CREATE TRIGGER trg_moderacion_desactiva_producto
AFTER INSERT ON moderacion
FOR EACH ROW
BEGIN
    IF NEW.accion = 'desactivado' THEN
        UPDATE productos
        SET disponibilidad = 'inactivo'
        WHERE id_producto = NEW.id_producto;
    ELSEIF NEW.accion = 'reactivado' THEN
        UPDATE productos
        SET disponibilidad = 'activo'
        WHERE id_producto = NEW.id_producto;
    END IF;
END$$

DELIMITER ;



CREATE VIEW vista_reporte_roles AS
SELECT
    r.id_rol,
    r.nombre_rol,
    r.descripcion,
    r.estado,
    COUNT(u.id_usuario) AS total_usuarios,
    r.fecha_creacion
FROM roles r
LEFT JOIN usuarios u ON r.id_rol = u.id_rol AND u.estado = 'activo'
GROUP BY r.id_rol;


CREATE VIEW vista_reporte_usuarios AS
SELECT
    u.id_usuario,
    CONCAT(u.nombres, ' ', u.apellidos) AS nombre_completo,
    u.correo,
    r.nombre_rol AS rol,
    u.estado,
    u.ultimo_login,
    u.fecha_registro
FROM usuarios u
INNER JOIN roles r ON u.id_rol = r.id_rol;


CREATE VIEW vista_productos_tienda AS
SELECT
    p.id_producto,
    p.nombre AS producto,
    p.descripcion,
    p.precio,
    p.stock,
    p.disponibilidad,
    c.nombre AS categoria,
    p.marca,
    t.id_tienda,
    t.nombre_tienda,
    t.direccion_textual,
    t.barrio,
    t.ciudad,
    t.telefono,
    t.latitud,
    t.longitud,
    t.hora_apertura,
    t.hora_cierre,
    t.dias_atencion
FROM productos p
INNER JOIN tiendas t    ON p.id_tienda    = t.id_tienda
INNER JOIN categorias c ON p.id_categoria = c.id_categoria
WHERE p.disponibilidad = 'activo'
  AND t.estado         = 'activo';


CREATE VIEW vista_tiendas_mas_consultadas AS
SELECT
    t.id_tienda,
    t.nombre_tienda,
    t.ciudad,
    t.total_consultas,
    COUNT(ct.id_consulta) AS consultas_periodo
FROM tiendas t
LEFT JOIN consultas_tienda ct ON t.id_tienda = ct.id_tienda
GROUP BY t.id_tienda
ORDER BY t.total_consultas DESC;


CREATE VIEW vista_pedidos_papeleria AS
SELECT
    p.id_pedido,
    p.id_tienda,
    t.nombre_tienda,
    CONCAT(u.nombres, ' ', u.apellidos) AS nombre_artista,
    u.telefono AS telefono_artista,
    p.estado,
    p.total,
    p.fecha_reserva,
    p.fecha_cambio_estado
FROM pedidos p
INNER JOIN tiendas   t ON p.id_tienda  = t.id_tienda
INNER JOIN usuarios  u ON p.id_artista = u.id_usuario
ORDER BY p.fecha_reserva DESC;


CREATE VIEW vista_terminos_mas_buscados AS
SELECT
    termino,
    COUNT(*)          AS frecuencia,
    c.nombre          AS categoria,
    MAX(fecha_busqueda) AS ultima_busqueda
FROM busquedas b
LEFT JOIN categorias c ON b.id_categoria = c.id_categoria
GROUP BY termino, c.nombre
ORDER BY frecuencia DESC;


CREATE VIEW vista_informe_general AS
SELECT
    (SELECT COUNT(*) FROM usuarios WHERE estado = 'activo')          AS total_usuarios_activos,
    (SELECT COUNT(*) FROM usuarios u INNER JOIN roles r ON u.id_rol = r.id_rol WHERE r.nombre_rol = 'Artista')     AS total_artistas,
    (SELECT COUNT(*) FROM usuarios u INNER JOIN roles r ON u.id_rol = r.id_rol WHERE r.nombre_rol = 'Papeleria')   AS total_papelerias,
    (SELECT COUNT(*) FROM tiendas  WHERE estado = 'activo')          AS total_tiendas_activas,
    (SELECT COUNT(*) FROM productos WHERE disponibilidad = 'activo') AS total_productos_activos,
    (SELECT COUNT(*) FROM pedidos)                                   AS total_reservas,
    (SELECT COUNT(*) FROM pedidos WHERE estado = 'Pendiente')        AS reservas_pendientes,
    (SELECT COUNT(*) FROM pedidos WHERE estado = 'Confirmado')       AS reservas_confirmadas,
    (SELECT COUNT(*) FROM pedidos WHERE estado = 'Listo para recoger') AS reservas_listas,
    (SELECT COUNT(*) FROM pedidos WHERE estado = 'Cancelado')        AS reservas_canceladas,
    NOW()                                                            AS fecha_generacion;
