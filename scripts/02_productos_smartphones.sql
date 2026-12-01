-- ============================================================================
-- 02. TechStore - 15 Smartphones + Especificaciones Técnicas (3FN)
-- Se crean con stock=0 y precio=0.00 para ser valorizados e ingresados en Kardex (07_kardex_entradas.sql).
-- ============================================================================
BEGIN;

ALTER TABLE productos ADD COLUMN IF NOT EXISTS marca VARCHAR(100) DEFAULT 'Genérico';
ALTER TABLE productos ADD COLUMN IF NOT EXISTS fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE productos ADD COLUMN IF NOT EXISTS fecha_actualizacion TIMESTAMP;
ALTER TABLE productos ADD COLUMN IF NOT EXISTS usuario_registro VARCHAR(50) DEFAULT 'SISTEMA';

WITH nuevos AS (
    INSERT INTO productos (nombre, categoria, precio, stock, vendidos, imagen, descripcion, activo, marca, usuario_registro, fecha_creacion)
    SELECT v.nombre, 'Smartphones', 0.00, 0, 0, v.imagen, v.descripcion, TRUE, v.marca, 'SISTEMA', CURRENT_TIMESTAMP
    FROM (
        VALUES
            ('Apple iPhone 15 128GB Negro', 'Apple', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283605/techstore/productos/vdjvpqg0bp7c3155bkns.webp', 'Chip A16 Bionic, Dynamic Island, pantalla Super Retina XDR OLED de 6.1" y puerto USB-C.'),
            ('Apple iPhone 15 Pro Max 256GB Titanio', 'Apple', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283605/techstore/productos/vdjvpqg0bp7c3155bkns.webp', 'Chasis de titanio aeroespacial, chip A17 Pro, teleobjetivo 5x y botón de acción personalizable.'),
            ('Apple iPhone 14 128GB Azul Medianoche', 'Apple', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283605/techstore/productos/vdjvpqg0bp7c3155bkns.webp', 'Cámara dual avanzada de 12MP con Photonic Engine, detección de choques y chip A15 Bionic.'),
            ('Apple iPhone 16 128GB Ultramarino', 'Apple', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283605/techstore/productos/vdjvpqg0bp7c3155bkns.webp', 'Procesador A18 con Apple Intelligence, control de cámara lateral y fotografía macro mejorada.'),
            ('Samsung Galaxy A55 5G 8GB / 256GB', 'Samsung', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283605/techstore/productos/vdjvpqg0bp7c3155bkns.webp', 'Marco metálico, pantalla Super AMOLED 120Hz de 6.6", cámara 50MP OIS y resistencia IP67.'),
            ('Samsung Galaxy S24 Ultra 12GB / 512GB', 'Samsung', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283605/techstore/productos/vdjvpqg0bp7c3155bkns.webp', 'Snapdragon 8 Gen 3, S-Pen integrado, cámara de 200MP con Galaxy AI y pantalla QHD+ 120Hz.'),
            ('Samsung Galaxy S24 FE 8GB / 256GB', 'Samsung', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283605/techstore/productos/vdjvpqg0bp7c3155bkns.webp', 'Experiencia flagship con Galaxy AI, pantalla Dynamic AMOLED 2X 6.7" y triple cámara profesional.'),
            ('Samsung Galaxy A35 5G 8GB / 128GB', 'Samsung', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283605/techstore/productos/vdjvpqg0bp7c3155bkns.webp', 'Diseño en cristal Gorilla Glass Victus+, pantalla AMOLED 120Hz y batería de 5000mAh.'),
            ('Xiaomi Redmi Note 13 Pro 5G 256GB', 'Xiaomi', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283605/techstore/productos/vdjvpqg0bp7c3155bkns.webp', 'Cámara principal de 200MP con OIS, pantalla AMOLED 1.5K 120Hz y carga turbo de 67W.'),
            ('Xiaomi 14T Pro 12GB / 512GB', 'Xiaomi', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283605/techstore/productos/vdjvpqg0bp7c3155bkns.webp', 'Óptica Leica Summilux, Dimensity 9300+, pantalla AMOLED 144Hz y carga HyperCharge de 120W.'),
            ('Xiaomi POCO X6 Pro 5G 12GB / 512GB', 'Xiaomi', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283605/techstore/productos/vdjvpqg0bp7c3155bkns.webp', 'Rendimiento extremo Dimensity 8300-Ultra, pantalla CrystalRes AMOLED 120Hz y refrigeración LiquidCool.'),
            ('HONOR Magic6 Lite 5G 256GB', 'HONOR', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283605/techstore/productos/vdjvpqg0bp7c3155bkns.webp', 'Pantalla ultrarresistente anti-caídas 1.5K, batería de 5800mAh y cámara triple de 108MP.'),
            ('HONOR 200 5G 12GB / 512GB', 'HONOR', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283605/techstore/productos/vdjvpqg0bp7c3155bkns.webp', 'Retrato Studio Harcourt con triple cámara de 50MP, Snapdragon 7 Gen 3 y carga de 100W.'),
            ('Motorola Edge 50 Fusion 8GB / 256GB', 'Motorola', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283605/techstore/productos/vdjvpqg0bp7c3155bkns.webp', 'Acabado en cuero vegano, protección IP68, pantalla pOLED curva 144Hz y carga TurboPower 68W.'),
            ('Motorola Moto G84 5G 8GB / 256GB', 'Motorola', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283605/techstore/productos/vdjvpqg0bp7c3155bkns.webp', 'Pantalla pOLED de 120Hz, audio Dolby Atmos, cámara de 50MP con estabilización óptica OIS.')
    ) AS v(nombre, marca, imagen, descripcion)
    WHERE NOT EXISTS (SELECT 1 FROM productos p WHERE p.nombre = v.nombre)
    RETURNING id_producto, nombre
)
INSERT INTO especificaciones_tecnicas (id_producto, caracteristica, valor, usuario_registro, activo, fecha_creacion)
SELECT p.id_producto, s.caracteristica, s.valor, 'SISTEMA', TRUE, CURRENT_TIMESTAMP
FROM productos p
JOIN (
    VALUES
        ('Apple iPhone 15 128GB Negro', 'Memoria RAM', '6 GB'),
        ('Apple iPhone 15 128GB Negro', 'Almacenamiento Interno', '128 GB'),
        ('Apple iPhone 15 128GB Negro', 'Capacidad de Batería', '3349 mAh'),
        ('Apple iPhone 15 128GB Negro', 'Tipo y Tasa de Pantalla', '6.1" Super Retina XDR'),
        ('Apple iPhone 15 128GB Negro', 'Conectividad Móvil', '5G + eSIM'),
        ('Apple iPhone 15 Pro Max 256GB Titanio', 'Memoria RAM', '8 GB'),
        ('Apple iPhone 15 Pro Max 256GB Titanio', 'Almacenamiento Interno', '256 GB'),
        ('Apple iPhone 15 Pro Max 256GB Titanio', 'Capacidad de Batería', '4422 mAh'),
        ('Apple iPhone 15 Pro Max 256GB Titanio', 'Tipo y Tasa de Pantalla', '6.7" Dynamic AMOLED 2X 120Hz'),
        ('Apple iPhone 15 Pro Max 256GB Titanio', 'Conectividad Móvil', '5G + eSIM'),
        ('Apple iPhone 14 128GB Azul Medianoche', 'Memoria RAM', '6 GB'),
        ('Apple iPhone 14 128GB Azul Medianoche', 'Almacenamiento Interno', '128 GB'),
        ('Apple iPhone 14 128GB Azul Medianoche', 'Capacidad de Batería', '3279 mAh'),
        ('Apple iPhone 14 128GB Azul Medianoche', 'Tipo y Tasa de Pantalla', '6.1" Super Retina XDR'),
        ('Apple iPhone 16 128GB Ultramarino', 'Memoria RAM', '8 GB'),
        ('Apple iPhone 16 128GB Ultramarino', 'Almacenamiento Interno', '128 GB'),
        ('Apple iPhone 16 128GB Ultramarino', 'Tipo y Tasa de Pantalla', '6.1" Super Retina XDR'),
        ('Apple iPhone 16 128GB Ultramarino', 'Conectividad Móvil', '5G + eSIM'),
        ('Samsung Galaxy A55 5G 8GB / 256GB', 'Memoria RAM', '8 GB'),
        ('Samsung Galaxy A55 5G 8GB / 256GB', 'Almacenamiento Interno', '256 GB'),
        ('Samsung Galaxy A55 5G 8GB / 256GB', 'Capacidad de Batería', '5000 mAh'),
        ('Samsung Galaxy A55 5G 8GB / 256GB', 'Tipo y Tasa de Pantalla', '6.67" AMOLED 120Hz'),
        ('Samsung Galaxy A55 5G 8GB / 256GB', 'Potencia de Carga Rápida', '25W'),
        ('Samsung Galaxy S24 Ultra 12GB / 512GB', 'Memoria RAM', '12 GB'),
        ('Samsung Galaxy S24 Ultra 12GB / 512GB', 'Almacenamiento Interno', '512 GB'),
        ('Samsung Galaxy S24 Ultra 12GB / 512GB', 'Capacidad de Batería', '5000 mAh'),
        ('Samsung Galaxy S24 Ultra 12GB / 512GB', 'Tipo y Tasa de Pantalla', '6.8" QHD+ AMOLED 120Hz'),
        ('Samsung Galaxy S24 Ultra 12GB / 512GB', 'Potencia de Carga Rápida', '45W'),
        ('Samsung Galaxy S24 FE 8GB / 256GB', 'Memoria RAM', '8 GB'),
        ('Samsung Galaxy S24 FE 8GB / 256GB', 'Almacenamiento Interno', '256 GB'),
        ('Samsung Galaxy S24 FE 8GB / 256GB', 'Capacidad de Batería', '4700 mAh'),
        ('Samsung Galaxy S24 FE 8GB / 256GB', 'Tipo y Tasa de Pantalla', '6.7" Dynamic AMOLED 2X 120Hz'),
        ('Samsung Galaxy A35 5G 8GB / 128GB', 'Memoria RAM', '8 GB'),
        ('Samsung Galaxy A35 5G 8GB / 128GB', 'Almacenamiento Interno', '128 GB'),
        ('Samsung Galaxy A35 5G 8GB / 128GB', 'Capacidad de Batería', '5000 mAh'),
        ('Xiaomi Redmi Note 13 Pro 5G 256GB', 'Memoria RAM', '8 GB'),
        ('Xiaomi Redmi Note 13 Pro 5G 256GB', 'Almacenamiento Interno', '256 GB'),
        ('Xiaomi Redmi Note 13 Pro 5G 256GB', 'Capacidad de Batería', '5100 mAh'),
        ('Xiaomi Redmi Note 13 Pro 5G 256GB', 'Potencia de Carga Rápida', '67W'),
        ('Xiaomi 14T Pro 12GB / 512GB', 'Memoria RAM', '12 GB'),
        ('Xiaomi 14T Pro 12GB / 512GB', 'Almacenamiento Interno', '512 GB'),
        ('Xiaomi 14T Pro 12GB / 512GB', 'Capacidad de Batería', '5000 mAh'),
        ('Xiaomi 14T Pro 12GB / 512GB', 'Potencia de Carga Rápida', '120W'),
        ('Xiaomi POCO X6 Pro 5G 12GB / 512GB', 'Memoria RAM', '12 GB'),
        ('Xiaomi POCO X6 Pro 5G 12GB / 512GB', 'Almacenamiento Interno', '512 GB'),
        ('Xiaomi POCO X6 Pro 5G 12GB / 512GB', 'Capacidad de Batería', '5000 mAh'),
        ('Xiaomi POCO X6 Pro 5G 12GB / 512GB', 'Potencia de Carga Rápida', '67W'),
        ('HONOR Magic6 Lite 5G 256GB', 'Memoria RAM', '8 GB'),
        ('HONOR Magic6 Lite 5G 256GB', 'Almacenamiento Interno', '256 GB'),
        ('HONOR Magic6 Lite 5G 256GB', 'Capacidad de Batería', '5800 mAh'),
        ('HONOR Magic6 Lite 5G 256GB', 'Potencia de Carga Rápida', '33W'),
        ('HONOR 200 5G 12GB / 512GB', 'Memoria RAM', '12 GB'),
        ('HONOR 200 5G 12GB / 512GB', 'Almacenamiento Interno', '512 GB'),
        ('HONOR 200 5G 12GB / 512GB', 'Capacidad de Batería', '5200 mAh'),
        ('Motorola Edge 50 Fusion 8GB / 256GB', 'Memoria RAM', '8 GB'),
        ('Motorola Edge 50 Fusion 8GB / 256GB', 'Almacenamiento Interno', '256 GB'),
        ('Motorola Edge 50 Fusion 8GB / 256GB', 'Capacidad de Batería', '5000 mAh'),
        ('Motorola Edge 50 Fusion 8GB / 256GB', 'Potencia de Carga Rápida', '67W'),
        ('Motorola Moto G84 5G 8GB / 256GB', 'Memoria RAM', '8 GB'),
        ('Motorola Moto G84 5G 8GB / 256GB', 'Almacenamiento Interno', '256 GB'),
        ('Motorola Moto G84 5G 8GB / 256GB', 'Capacidad de Batería', '5000 mAh')
) AS s(nombre, caracteristica, valor) ON p.nombre = s.nombre
WHERE NOT EXISTS (
    SELECT 1 FROM especificaciones_tecnicas e WHERE e.id_producto = p.id_producto AND e.caracteristica = s.caracteristica
);

COMMIT;
