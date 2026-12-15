-- ============================================================================
-- Pedidos Che - Script de inicialización de Base de Datos (3FN)
-- Ejecutar en phpMyAdmin con una cuenta con privilegios de administrador.
-- ============================================================================

CREATE DATABASE IF NOT EXISTS tp1_web_dinamica
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

CREATE USER IF NOT EXISTS 'tp1_app'@'localhost'
    IDENTIFIED BY 'T1pV7mQ3zX8rB5nK2wH9cD4fG6jL1sA0';

GRANT ALL PRIVILEGES ON tp1_web_dinamica.* TO 'tp1_app'@'localhost';
FLUSH PRIVILEGES;

USE tp1_web_dinamica;

-- ----------------------------------------------------------------------------
-- Catálogo de roles de usuario
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS roles (
    id TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(30) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Usuarios del sistema (clientes, dueños de restaurante, administradores)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS usuarios (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    rol_id TINYINT UNSIGNED NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    telefono VARCHAR(30) NULL,
    activo TINYINT(1) NOT NULL DEFAULT 1,
    creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_usuarios_rol
        FOREIGN KEY (rol_id) REFERENCES roles(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Direcciones de entrega de los clientes
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS direcciones (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    usuario_id INT UNSIGNED NOT NULL,
    alias VARCHAR(50) NOT NULL,
    calle VARCHAR(120) NOT NULL,
    numero VARCHAR(20) NOT NULL,
    piso_depto VARCHAR(30) NULL,
    localidad VARCHAR(80) NOT NULL,
    referencias VARCHAR(200) NULL,
    es_principal TINYINT(1) NOT NULL DEFAULT 0,
    CONSTRAINT fk_direcciones_usuario
        FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Categorías gastronómicas de restaurantes
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS categorias_restaurante (
    id SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(60) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Restaurantes registrados en la plataforma
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS restaurantes (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    usuario_id INT UNSIGNED NOT NULL UNIQUE,
    categoria_id SMALLINT UNSIGNED NOT NULL,
    nombre VARCHAR(120) NOT NULL,
    descripcion TEXT NULL,
    direccion VARCHAR(180) NOT NULL,
    telefono VARCHAR(30) NOT NULL,
    horario_apertura TIME NULL,
    horario_cierre TIME NULL,
    activo TINYINT(1) NOT NULL DEFAULT 1,
    creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_restaurantes_usuario
        FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_restaurantes_categoria
        FOREIGN KEY (categoria_id) REFERENCES categorias_restaurante(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Secciones del menú propias de cada restaurante
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS categorias_producto (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    restaurante_id INT UNSIGNED NOT NULL,
    nombre VARCHAR(60) NOT NULL,
    orden SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    CONSTRAINT uq_categoria_restaurante UNIQUE (restaurante_id, nombre),
    CONSTRAINT fk_cat_prod_restaurante
        FOREIGN KEY (restaurante_id) REFERENCES restaurantes(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Productos / platos del menú de cada restaurante
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS productos (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    restaurante_id INT UNSIGNED NOT NULL,
    categoria_producto_id INT UNSIGNED NOT NULL,
    nombre VARCHAR(120) NOT NULL,
    descripcion TEXT NULL,
    precio DECIMAL(10, 2) NOT NULL,
    imagen_url VARCHAR(255) NULL,
    disponible TINYINT(1) NOT NULL DEFAULT 1,
    creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_productos_restaurante
        FOREIGN KEY (restaurante_id) REFERENCES restaurantes(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_productos_categoria
        FOREIGN KEY (categoria_producto_id) REFERENCES categorias_producto(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Carrito de compras persistente por cliente
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS carrito_items (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT UNSIGNED NOT NULL,
    producto_id INT UNSIGNED NOT NULL,
    cantidad SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    agregado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_carrito_cliente_producto UNIQUE (cliente_id, producto_id),
    CONSTRAINT fk_carrito_cliente
        FOREIGN KEY (cliente_id) REFERENCES usuarios(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_carrito_producto
        FOREIGN KEY (producto_id) REFERENCES productos(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Catálogo de estados posibles de un pedido
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS estados_pedido (
    id TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(30) NOT NULL UNIQUE,
    descripcion VARCHAR(150) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Pedidos realizados por clientes a un restaurante
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS pedidos (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT UNSIGNED NOT NULL,
    restaurante_id INT UNSIGNED NOT NULL,
    direccion_id INT UNSIGNED NOT NULL,
    estado_id TINYINT UNSIGNED NOT NULL,
    notas VARCHAR(255) NULL,
    creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    actualizado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_pedidos_cliente
        FOREIGN KEY (cliente_id) REFERENCES usuarios(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_pedidos_restaurante
        FOREIGN KEY (restaurante_id) REFERENCES restaurantes(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_pedidos_direccion
        FOREIGN KEY (direccion_id) REFERENCES direcciones(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_pedidos_estado
        FOREIGN KEY (estado_id) REFERENCES estados_pedido(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Ítems incluidos en cada pedido (histórico de precio unitario)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS detalle_pedido (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    pedido_id INT UNSIGNED NOT NULL,
    producto_id INT UNSIGNED NOT NULL,
    cantidad SMALLINT UNSIGNED NOT NULL,
    precio_unitario DECIMAL(10, 2) NOT NULL,
    CONSTRAINT uq_detalle_pedido_producto UNIQUE (pedido_id, producto_id),
    CONSTRAINT fk_detalle_pedido
        FOREIGN KEY (pedido_id) REFERENCES pedidos(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_detalle_producto
        FOREIGN KEY (producto_id) REFERENCES productos(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Datos semilla iniciales (catálogos base)
-- ----------------------------------------------------------------------------
INSERT IGNORE INTO roles (id, nombre) VALUES
    (1, 'cliente'),
    (2, 'restaurante'),
    (3, 'admin');

INSERT IGNORE INTO estados_pedido (id, nombre, descripcion) VALUES
    (1, 'pendiente', 'Pedido recibido y pendiente de confirmación del restaurante'),
    (2, 'en_preparacion', 'El restaurante está preparando el pedido'),
    (3, 'enviado', 'El pedido salió hacia el domicilio del cliente'),
    (4, 'entregado', 'Pedido entregado al cliente'),
    (5, 'cancelado', 'Pedido cancelado');

INSERT IGNORE INTO categorias_restaurante (id, nombre) VALUES
    (1, 'Pizzería'),
    (2, 'Hamburguesería'),
    (3, 'Empanadas y Tartas'),
    (4, 'Comida Saludable'),
    (5, 'Postres y Heladería');
