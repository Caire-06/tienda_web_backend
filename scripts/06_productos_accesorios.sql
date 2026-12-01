-- ============================================================================
-- 06. TechStore - 15 Accesorios + Especificaciones Técnicas (3FN)
-- Se crean con stock=0 y precio=0.00 para ser valorizados e ingresados en Kardex (07_kardex_entradas.sql).
-- ============================================================================
BEGIN;

WITH nuevos AS (
    INSERT INTO productos (nombre, categoria, precio, stock, vendidos, imagen, descripcion, activo, marca, usuario_registro, fecha_creacion)
    SELECT v.nombre, 'Accesorios', 0.00, 0, 0, v.imagen, v.descripcion, TRUE, v.marca, 'SISTEMA', CURRENT_TIMESTAMP
    FROM (
        VALUES
            ('Kit Cargador Xiaomi 65W USB-C', 'Xiaomi', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283243/techstore/productos/tptqy0iyesqri08kaof4.webp', 'Cargador rápido GaN 65W compatible con laptops y smartphones, incluye cable USB-C a USB-C.'),
            ('Power Bank Xiaomi 20000mAh 50W Pro', 'Xiaomi', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283243/techstore/productos/tptqy0iyesqri08kaof4.webp', 'Batería externa de alta capacidad con salida USB-C de 50W capaz de cargar notebooks y tablets.'),
            ('Hub USB-C UGREEN 6 en 1 HDMI 4K', 'UGREEN', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283243/techstore/productos/tptqy0iyesqri08kaof4.webp', 'Adaptador multipuerto aluminio con HDMI 4K@60Hz, Ethernet Gigabit, USB 3.0 y carga PD 100W.'),
            ('Cargador UGREEN Nexode 100W GaN 4 Puertos', 'UGREEN', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283243/techstore/productos/tptqy0iyesqri08kaof4.webp', '3 puertos USB-C y 1 USB-A con distribución inteligente de energía hasta 100W.'),
            ('Cable USB-C a USB-C UGREEN 100W 2m', 'UGREEN', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283243/techstore/productos/tptqy0iyesqri08kaof4.webp', 'Cable trenzado en nylon de alta resistencia con chip E-Marker para carga rápida segura de 5A.'),
            ('Cargador Anker Nano II 65W GaN II', 'Anker', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283243/techstore/productos/tptqy0iyesqri08kaof4.webp', 'Tamaño ultracompacto con tecnología GaN II para MacBook, iPad y smartphones Android/iPhone.'),
            ('Power Bank Anker 737 24000mAh 140W', 'Anker', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283243/techstore/productos/tptqy0iyesqri08kaof4.webp', 'Pantalla digital inteligente en tiempo real y potencia bidireccional USB-C de hasta 140W.'),
            ('Cargador Apple USB-C 20W Original', 'Apple', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283243/techstore/productos/tptqy0iyesqri08kaof4.webp', 'Adaptador de corriente oficial Apple para carga rápida de iPhone, iPad y AirPods.'),
            ('Cargador Inalámbrico MagSafe Apple 15W', 'Apple', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283243/techstore/productos/tptqy0iyesqri08kaof4.webp', 'Acoplamiento magnético perfecto para iPhone serie 12 al 16 con cable USB-C de 1 metro.'),
            ('Cargador Samsung Super Fast 45W USB-C', 'Samsung', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283243/techstore/productos/tptqy0iyesqri08kaof4.webp', 'Tecnología Super Fast Charging 2.0 original Samsung con cable de 5A incluido.'),
            ('Base Enfriadora Laptop Cooler 6 Ventiladores', 'Baseus', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283243/techstore/productos/tptqy0iyesqri08kaof4.webp', 'Soporte ergonómico de aluminio con 6 ventiladores silenciosos y 5 niveles de inclinación.'),
            ('Soporte Plegable Aluminio para Laptop', 'UGREEN', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283243/techstore/productos/tptqy0iyesqri08kaof4.webp', 'Soporte portátil ultradelgado con almohadillas de silicona antideslizantes para 11" a 17".'),
            ('Mochila Antirrobo TechStore Laptop 16"', 'Baseus', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283243/techstore/productos/tptqy0iyesqri08kaof4.webp', 'Tela impermeable, puerto de carga USB externo y compartimento acolchado antigolpes.'),
            ('Memoria SSD Externa Kingston XS1000 1TB', 'Kingston', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283243/techstore/productos/tptqy0iyesqri08kaof4.webp', 'Unidad de estado sólido portátil de bolsillo con velocidades de lectura de hasta 1050 MB/s.'),
            ('Hub USB-C Belkin 7 en 1 con Lector SD', 'Belkin', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283243/techstore/productos/tptqy0iyesqri08kaof4.webp', 'Estación compacta con ranuras SD/MicroSD, HDMI 4K, 2x USB-A y carga Pass-Through 100W.')
    ) AS v(nombre, marca, imagen, descripcion)
    WHERE NOT EXISTS (SELECT 1 FROM productos p WHERE p.nombre = v.nombre)
    RETURNING id_producto, nombre
)
INSERT INTO especificaciones_tecnicas (id_producto, caracteristica, valor, usuario_registro, activo, fecha_creacion)
SELECT p.id_producto, s.caracteristica, s.valor, 'SISTEMA', TRUE, CURRENT_TIMESTAMP
FROM productos p
JOIN (
    VALUES
        ('Kit Cargador Xiaomi 65W USB-C', 'Tipo de Accesorio', 'Cargador de Pared USB-C'),
        ('Kit Cargador Xiaomi 65W USB-C', 'Potencia Máxima', '65W GaN'),
        ('Power Bank Xiaomi 20000mAh 50W Pro', 'Tipo de Accesorio', 'Batería Portátil (Power Bank)'),
        ('Power Bank Xiaomi 20000mAh 50W Pro', 'Capacidad / Longitud', '20000 mAh'),
        ('Hub USB-C UGREEN 6 en 1 HDMI 4K', 'Tipo de Accesorio', 'Hub / Adaptador Multipuerto'),
        ('Hub USB-C UGREEN 6 en 1 HDMI 4K', 'Material Principal', 'Aleación de Aluminio'),
        ('Cargador UGREEN Nexode 100W GaN 4 Puertos', 'Tipo de Accesorio', 'Cargador de Pared USB-C'),
        ('Cargador UGREEN Nexode 100W GaN 4 Puertos', 'Potencia Máxima', '100W GaN'),
        ('Cable USB-C a USB-C UGREEN 100W 2m', 'Tipo de Accesorio', 'Cable de Carga y Datos'),
        ('Cable USB-C a USB-C UGREEN 100W 2m', 'Capacidad / Longitud', '2.0 metros'),
        ('Cable USB-C a USB-C UGREEN 100W 2m', 'Material Principal', 'Nylon Trenzado Reforzado'),
        ('Cargador Anker Nano II 65W GaN II', 'Tipo de Accesorio', 'Cargador de Pared USB-C'),
        ('Cargador Anker Nano II 65W GaN II', 'Potencia Máxima', '65W GaN'),
        ('Power Bank Anker 737 24000mAh 140W', 'Tipo de Accesorio', 'Batería Portátil (Power Bank)'),
        ('Power Bank Anker 737 24000mAh 140W', 'Potencia Máxima', '140W GaN'),
        ('Cargador Apple USB-C 20W Original', 'Tipo de Accesorio', 'Cargador de Pared USB-C'),
        ('Cargador Apple USB-C 20W Original', 'Potencia Máxima', '20W'),
        ('Cargador Inalámbrico MagSafe Apple 15W', 'Tipo de Accesorio', 'Cargador de Pared USB-C'),
        ('Cargador Inalámbrico MagSafe Apple 15W', 'Capacidad / Longitud', '1.0 metro'),
        ('Cargador Samsung Super Fast 45W USB-C', 'Tipo de Accesorio', 'Cargador de Pared USB-C'),
        ('Cargador Samsung Super Fast 45W USB-C', 'Potencia Máxima', '65W GaN'),
        ('Base Enfriadora Laptop Cooler 6 Ventiladores', 'Tipo de Accesorio', 'Base Enfriadora / Soporte'),
        ('Base Enfriadora Laptop Cooler 6 Ventiladores', 'Material Principal', 'Aleación de Aluminio'),
        ('Soporte Plegable Aluminio para Laptop', 'Tipo de Accesorio', 'Base Enfriadora / Soporte'),
        ('Soporte Plegable Aluminio para Laptop', 'Material Principal', 'Aleación de Aluminio'),
        ('Mochila Antirrobo TechStore Laptop 16"', 'Tipo de Accesorio', 'Funda / Mochila Protectora'),
        ('Memoria SSD Externa Kingston XS1000 1TB', 'Tipo de Accesorio', 'Hub / Adaptador Multipuerto'),
        ('Hub USB-C Belkin 7 en 1 con Lector SD', 'Tipo de Accesorio', 'Hub / Adaptador Multipuerto')
) AS s(nombre, caracteristica, valor) ON p.nombre = s.nombre
WHERE NOT EXISTS (
    SELECT 1 FROM especificaciones_tecnicas e WHERE e.id_producto = p.id_producto AND e.caracteristica = s.caracteristica
);

COMMIT;
