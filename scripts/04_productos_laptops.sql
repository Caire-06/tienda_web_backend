-- ============================================================================
-- 04. TechStore - 15 Laptops + Especificaciones Técnicas (3FN)
-- Se crean con stock=0 y precio=0.00 para ser valorizados e ingresados en Kardex (07_kardex_entradas.sql).
-- ============================================================================
BEGIN;

WITH nuevos AS (
    INSERT INTO productos (nombre, categoria, precio, stock, vendidos, imagen, descripcion, activo, marca, usuario_registro, fecha_creacion)
    SELECT v.nombre, 'Laptops', 0.00, 0, 0, v.imagen, v.descripcion, TRUE, v.marca, 'SISTEMA', CURRENT_TIMESTAMP
    FROM (
        VALUES
            ('Laptop Lenovo IdeaPad Slim 3 Ryzen 7', 'Lenovo', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283309/techstore/productos/pqnx12wxjenwsjti2t6k.webp', '15.6" FHD IPS, AMD Ryzen 7 serie 7000, 16GB RAM DDR5 y 512GB SSD NVMe.'),
            ('Laptop Lenovo LOQ 15 RTX 4050 Core i5', 'Lenovo', 'https://images.unsplash.com/photo-1684127987312-43455fd95925?auto=format&fit=crop&w=900&q=80', 'Laptop gamer con Intel Core i5-13420H, NVIDIA RTX 4050 6GB y pantalla 144Hz.'),
            ('Laptop Lenovo ThinkPad E14 Gen 5 Core i7', 'Lenovo', 'https://images.unsplash.com/photo-1551902675-a415b7df1ba1?auto=format&fit=crop&w=900&q=80', 'Chasis de aluminio empresarial, Core i7 13va Gen, 16GB RAM y lector de huellas.'),
            ('Apple MacBook Air 13" M3 16GB / 256GB', 'Apple', 'https://images.unsplash.com/photo-1745595820691-595a31dbae87?auto=format&fit=crop&w=900&q=80', 'Chip Apple M3 de 8 núcleos, pantalla Liquid Retina de 13.6", diseño sin ventilador y 18h de batería.'),
            ('Apple MacBook Pro 14" M3 Pro 18GB / 512GB', 'Apple', 'https://images.unsplash.com/photo-1551902675-a415b7df1ba1?auto=format&fit=crop&w=900&q=80', 'Pantalla Liquid Retina XDR ProMotion 120Hz, chip M3 Pro y puertos Thunderbolt 4 / HDMI.'),
            ('Laptop ASUS ZenBook 14 OLED Core Ultra 7', 'ASUS', 'https://images.unsplash.com/photo-1745595820691-595a31dbae87?auto=format&fit=crop&w=900&q=80', 'Ultrabook ultraligera de 1.2kg con pantalla 14" OLED 2.8K 120Hz y 16GB LPDDR5X.'),
            ('Laptop ASUS ROG Strix G16 RTX 4060 Core i7', 'ASUS', 'https://images.unsplash.com/photo-1684127987312-43455fd95925?auto=format&fit=crop&w=900&q=80', 'Intel Core i7-13650HX, GeForce RTX 4060 8GB, pantalla ROG Nebula 165Hz y triple ventilación.'),
            ('Laptop ASUS TUF Gaming A15 Ryzen 7 RTX 4050', 'ASUS', 'https://images.unsplash.com/photo-1684127987312-43455fd95925?auto=format&fit=crop&w=900&q=80', 'Certificación militar MIL-STD-810H, Ryzen 7 7735HS, 16GB DDR5 y pantalla 144Hz.'),
            ('Laptop HP Victus 15 RTX 4050 Core i5', 'HP', 'https://images.unsplash.com/photo-1684127987312-43455fd95925?auto=format&fit=crop&w=900&q=80', 'Diseñada para gaming y diseño, Intel Core i5-13420H, RTX 4050 6GB y audio B&O.'),
            ('Laptop HP Pavilion 15 Ryzen 5 16GB / 512GB', 'HP', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283309/techstore/productos/pqnx12wxjenwsjti2t6k.webp', 'Ideal para estudio y oficina, pantalla antirreflejo FHD y carga rápida HP Fast Charge.'),
            ('Laptop HP Envy x360 14" OLED Táctil', 'HP', 'https://images.unsplash.com/photo-1745595820691-595a31dbae87?auto=format&fit=crop&w=900&q=80', 'Convertible 2 en 1 con bisagra 360°, pantalla táctil OLED y soporte para lápiz óptico.'),
            ('Laptop Acer Nitro V 15 Core i5 RTX 4050', 'Acer', 'https://images.unsplash.com/photo-1684127987312-43455fd95925?auto=format&fit=crop&w=900&q=80', 'Intel Core i5-13420H, 16GB DDR5, 512GB SSD Gen4 y doble ventilador de refrigeración.'),
            ('Laptop Acer Aspire 5 Core i5 16GB / 512GB', 'Acer', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283309/techstore/productos/pqnx12wxjenwsjti2t6k.webp', 'Portátil versátil con teclado retroiluminado, Wi-Fi 6E y puerto Thunderbolt 4.'),
            ('Laptop Dell XPS 13 Core Ultra 7 16GB / 1TB', 'Dell', 'https://images.unsplash.com/photo-1551902675-a415b7df1ba1?auto=format&fit=crop&w=900&q=80', 'Aluminio CNC mecanizado, pantalla InfinityEdge sin bordes y batería para todo el día.'),
            ('Laptop MSI Katana 15 Core i7 RTX 4060', 'MSI', 'https://images.unsplash.com/photo-1684127987312-43455fd95925?auto=format&fit=crop&w=900&q=80', 'Core i7 13va Gen, RTX 4060 8GB, teclado RGB de 4 zonas y Cooler Boost 5.')
    ) AS v(nombre, marca, imagen, descripcion)
    WHERE NOT EXISTS (SELECT 1 FROM productos p WHERE p.nombre = v.nombre)
    RETURNING id_producto, nombre
)
INSERT INTO especificaciones_tecnicas (id_producto, caracteristica, valor, usuario_registro, activo, fecha_creacion)
SELECT p.id_producto, s.caracteristica, s.valor, 'SISTEMA', TRUE, CURRENT_TIMESTAMP
FROM productos p
JOIN (
    VALUES
        ('Laptop Lenovo IdeaPad Slim 3 Ryzen 7', 'Tipo de Laptop', 'Laptop para Trabajo / Oficina'),
        ('Laptop Lenovo IdeaPad Slim 3 Ryzen 7', 'Memoria RAM', '16 GB DDR5'),
        ('Laptop Lenovo IdeaPad Slim 3 Ryzen 7', 'Almacenamiento SSD', '512 GB SSD NVMe'),
        ('Laptop Lenovo IdeaPad Slim 3 Ryzen 7', 'Procesador', 'AMD Ryzen 7 Serie 7000'),
        ('Laptop Lenovo IdeaPad Slim 3 Ryzen 7', 'Sistema Operativo', 'Windows 11 Home'),
        ('Laptop Lenovo LOQ 15 RTX 4050 Core i5', 'Tipo de Laptop', 'Laptop Gamer'),
        ('Laptop Lenovo LOQ 15 RTX 4050 Core i5', 'Memoria RAM', '16 GB DDR5'),
        ('Laptop Lenovo LOQ 15 RTX 4050 Core i5', 'Almacenamiento SSD', '512 GB SSD NVMe'),
        ('Laptop Lenovo LOQ 15 RTX 4050 Core i5', 'Tarjeta Gráfica (GPU)', 'NVIDIA GeForce RTX 4050 6GB'),
        ('Laptop Lenovo ThinkPad E14 Gen 5 Core i7', 'Tipo de Laptop', 'Laptop para Trabajo / Oficina'),
        ('Laptop Lenovo ThinkPad E14 Gen 5 Core i7', 'Memoria RAM', '16 GB DDR4'),
        ('Laptop Lenovo ThinkPad E14 Gen 5 Core i7', 'Sistema Operativo', 'Windows 11 Pro'),
        ('Apple MacBook Air 13" M3 16GB / 256GB', 'Tipo de Laptop', 'Laptop Ultrabook'),
        ('Apple MacBook Air 13" M3 16GB / 256GB', 'Memoria RAM', '16 GB DDR5'),
        ('Apple MacBook Air 13" M3 16GB / 256GB', 'Procesador', 'Apple M3'),
        ('Apple MacBook Air 13" M3 16GB / 256GB', 'Sistema Operativo', 'macOS'),
        ('Apple MacBook Pro 14" M3 Pro 18GB / 512GB', 'Tipo de Laptop', 'Laptop Ultrabook'),
        ('Apple MacBook Pro 14" M3 Pro 18GB / 512GB', 'Almacenamiento SSD', '512 GB SSD NVMe'),
        ('Apple MacBook Pro 14" M3 Pro 18GB / 512GB', 'Sistema Operativo', 'macOS'),
        ('Laptop ASUS ZenBook 14 OLED Core Ultra 7', 'Tipo de Laptop', 'Laptop Ultrabook'),
        ('Laptop ASUS ZenBook 14 OLED Core Ultra 7', 'Memoria RAM', '16 GB DDR5'),
        ('Laptop ASUS ZenBook 14 OLED Core Ultra 7', 'Almacenamiento SSD', '1 TB SSD NVMe M.2'),
        ('Laptop ASUS ROG Strix G16 RTX 4060 Core i7', 'Tipo de Laptop', 'Laptop Gamer'),
        ('Laptop ASUS ROG Strix G16 RTX 4060 Core i7', 'Memoria RAM', '16 GB DDR5'),
        ('Laptop ASUS ROG Strix G16 RTX 4060 Core i7', 'Tarjeta Gráfica (GPU)', 'NVIDIA GeForce RTX 4060 8GB'),
        ('Laptop ASUS TUF Gaming A15 Ryzen 7 RTX 4050', 'Tipo de Laptop', 'Laptop Gamer'),
        ('Laptop ASUS TUF Gaming A15 Ryzen 7 RTX 4050', 'Tarjeta Gráfica (GPU)', 'NVIDIA GeForce RTX 4050 6GB'),
        ('Laptop HP Victus 15 RTX 4050 Core i5', 'Tipo de Laptop', 'Laptop Gamer'),
        ('Laptop HP Victus 15 RTX 4050 Core i5', 'Memoria RAM', '16 GB DDR4'),
        ('Laptop HP Pavilion 15 Ryzen 5 16GB / 512GB', 'Tipo de Laptop', 'Laptop para Trabajo / Oficina'),
        ('Laptop HP Pavilion 15 Ryzen 5 16GB / 512GB', 'Memoria RAM', '16 GB DDR4'),
        ('Laptop HP Envy x360 14" OLED Táctil', 'Tipo de Laptop', 'Laptop 2 en 1 Convertible'),
        ('Laptop HP Envy x360 14" OLED Táctil', 'Memoria RAM', '16 GB DDR5'),
        ('Laptop Acer Nitro V 15 Core i5 RTX 4050', 'Tipo de Laptop', 'Laptop Gamer'),
        ('Laptop Acer Nitro V 15 Core i5 RTX 4050', 'Tarjeta Gráfica (GPU)', 'NVIDIA GeForce RTX 4050 6GB'),
        ('Laptop Acer Aspire 5 Core i5 16GB / 512GB', 'Tipo de Laptop', 'Laptop para Trabajo / Oficina'),
        ('Laptop Dell XPS 13 Core Ultra 7 16GB / 1TB', 'Tipo de Laptop', 'Laptop Ultrabook'),
        ('Laptop Dell XPS 13 Core Ultra 7 16GB / 1TB', 'Almacenamiento SSD', '1 TB SSD NVMe M.2'),
        ('Laptop MSI Katana 15 Core i7 RTX 4060', 'Tipo de Laptop', 'Laptop Gamer'),
        ('Laptop MSI Katana 15 Core i7 RTX 4060', 'Tarjeta Gráfica (GPU)', 'NVIDIA GeForce RTX 4060 8GB')
) AS s(nombre, caracteristica, valor) ON p.nombre = s.nombre
WHERE NOT EXISTS (
    SELECT 1 FROM especificaciones_tecnicas e WHERE e.id_producto = p.id_producto AND e.caracteristica = s.caracteristica
);

COMMIT;
