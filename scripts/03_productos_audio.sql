-- ============================================================================
-- 03. TechStore - 15 Productos de Audio + Especificaciones Técnicas (3FN)
-- Se crean con stock=0 y precio=0.00 para ser valorizados e ingresados en Kardex (07_kardex_entradas.sql).
-- ============================================================================
BEGIN;

WITH nuevos AS (
    INSERT INTO productos (nombre, categoria, precio, stock, vendidos, imagen, descripcion, activo, marca, usuario_registro, fecha_creacion)
    SELECT v.nombre, 'Audio', 0.00, 0, 0, v.imagen, v.descripcion, TRUE, v.marca, 'SISTEMA', CURRENT_TIMESTAMP
    FROM (
        VALUES
            ('Audífonos Sony WH-1000XM4 ANC', 'Sony', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794282995/techstore/productos/wq2rgb2dqa3brrbeqxjj.webp', 'Cancelación activa de ruido líder en la industria, hasta 30 horas de batería y audio Hi-Res.'),
            ('Audífonos Sony WH-1000XM5 Negros', 'Sony', 'https://images.unsplash.com/photo-1481207801830-97f0f9a1337e?auto=format&fit=crop&w=900&q=80', '8 micrófonos para ANC adaptativa, procesador V1 integrado y diseño ultraligero.'),
            ('Audífonos Sony WF-C700N TWS', 'Sony', 'https://images.unsplash.com/photo-1754142654807-1dfcdc3f7f22?auto=format&fit=crop&w=900&q=80', 'In-ear inalámbricos compactos con cancelación de ruido digital y resistencia IPX4.'),
            ('Parlante JBL Flip 7 Bluetooth', 'JBL', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283548/techstore/productos/bfowowyk2orloct81aqe.webp', 'Sonido potente JBL Original Pro, resistencia al agua IP67 y 14 horas de autonomía.'),
            ('Parlante JBL Charge 5 Wi-Fi / BT', 'JBL', 'https://images.unsplash.com/photo-1613688536463-84a7716c39a2?auto=format&fit=crop&w=900&q=80', 'Powerbank integrado de 7500mAh, hasta 20 horas de reproducción y bajos profundos.'),
            ('Audífonos JBL Tune 770NC Over-Ear', 'JBL', 'https://images.unsplash.com/photo-1481207801830-97f0f9a1337e?auto=format&fit=crop&w=900&q=80', 'Cancelación de ruido adaptativa, Bluetooth 5.3 multipunto y hasta 70 horas de batería.'),
            ('Apple AirPods Pro (2da Gen) USB-C', 'Apple', 'https://images.unsplash.com/photo-1754142654807-1dfcdc3f7f22?auto=format&fit=crop&w=900&q=80', 'Chip H2, cancelación activa de ruido el doble de potente y audio espacial personalizado.'),
            ('Apple AirPods 4 con ANC', 'Apple', 'https://images.unsplash.com/photo-1754142654807-1dfcdc3f7f22?auto=format&fit=crop&w=900&q=80', 'Diseño abierto renovado con aislamiento de voz, chip H2 y estuche de carga USB-C.'),
            ('Audífonos Samsung Galaxy Buds FE', 'Samsung', 'https://images.unsplash.com/photo-1754142654807-1dfcdc3f7f22?auto=format&fit=crop&w=900&q=80', 'Ajuste ergonómico con aletas, ANC activa y hasta 30 horas totales con estuche.'),
            ('Audífonos Samsung Galaxy Buds3 Pro', 'Samsung', 'https://images.unsplash.com/photo-1754142654807-1dfcdc3f7f22?auto=format&fit=crop&w=900&q=80', 'Audio Hi-Fi de 24 bits, luces Blade LED, traductor en tiempo real con Galaxy AI e IP57.'),
            ('Audífonos HyperX Cloud III Cableados', 'HyperX', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794282995/techstore/productos/wq2rgb2dqa3brrbeqxjj.webp', 'Drivers angulados de 53mm sintonizados para gaming y micrófono desmontable con filtro antipop.'),
            ('Audífonos HyperX Cloud Alpha Wireless', 'HyperX', 'https://images.unsplash.com/photo-1481207801830-97f0f9a1337e?auto=format&fit=crop&w=900&q=80', 'Hasta 300 horas de batería con una sola carga, audio DTS Spatial y drivers de doble cámara.'),
            ('Barra de Sonido LG S40T 2.1 Canales 300W', 'LG', 'https://images.unsplash.com/photo-1613688536463-84a7716c39a2?auto=format&fit=crop&w=900&q=80', 'Subwoofer inalámbrico incluido, Dolby Digital, HDMI ARC y Bluetooth 5.3.'),
            ('Parlante Marshall Emberton II Portátil', 'Marshall', 'https://images.unsplash.com/photo-1732141365459-f9691ba723dd?auto=format&fit=crop&w=900&q=80', 'Sonido multidireccional True Stereophonic de 360°, diseño icónico y más de 30 horas de batería.'),
            ('Audífonos Logitech G733 Lightspeed RGB', 'Logitech', 'https://images.unsplash.com/photo-1481207801830-97f0f9a1337e?auto=format&fit=crop&w=900&q=80', 'Inalámbricos RF Lightspeed de 278g, iluminación LIGHTSYNC RGB y micrófono Blue VO!CE.')
    ) AS v(nombre, marca, imagen, descripcion)
    WHERE NOT EXISTS (SELECT 1 FROM productos p WHERE p.nombre = v.nombre)
    RETURNING id_producto, nombre
)
INSERT INTO especificaciones_tecnicas (id_producto, caracteristica, valor, usuario_registro, activo, fecha_creacion)
SELECT p.id_producto, s.caracteristica, s.valor, 'SISTEMA', TRUE, CURRENT_TIMESTAMP
FROM productos p
JOIN (
    VALUES
        ('Audífonos Sony WH-1000XM4 ANC', 'Tipo de Diseño', 'Over-Ear (Diadema)'),
        ('Audífonos Sony WH-1000XM4 ANC', 'Conectividad Principal', 'Bluetooth 5.2'),
        ('Audífonos Sony WH-1000XM4 ANC', 'Cancelación Activa de Ruido', 'Sí (ANC Activa)'),
        ('Audífonos Sony WH-1000XM4 ANC', 'Autonomía Total', '30 horas'),
        ('Audífonos Sony WH-1000XM5 Negros', 'Tipo de Diseño', 'Over-Ear (Diadema)'),
        ('Audífonos Sony WH-1000XM5 Negros', 'Conectividad Principal', 'Bluetooth 5.3'),
        ('Audífonos Sony WH-1000XM5 Negros', 'Cancelación Activa de Ruido', 'Sí (ANC Activa)'),
        ('Audífonos Sony WF-C700N TWS', 'Tipo de Diseño', 'In-Ear (Intraural)'),
        ('Audífonos Sony WF-C700N TWS', 'Cancelación Activa de Ruido', 'Sí (ANC Activa)'),
        ('Audífonos Sony WF-C700N TWS', 'Resistencia al Agua', 'IPX4 (Salpicaduras y Sudor)'),
        ('Parlante JBL Flip 7 Bluetooth', 'Tipo de Diseño', 'Parlante Portátil'),
        ('Parlante JBL Flip 7 Bluetooth', 'Conectividad Principal', 'Bluetooth 5.3'),
        ('Parlante JBL Flip 7 Bluetooth', 'Resistencia al Agua', 'IPX7 (Sumergible)'),
        ('Parlante JBL Charge 5 Wi-Fi / BT', 'Tipo de Diseño', 'Parlante Portátil'),
        ('Parlante JBL Charge 5 Wi-Fi / BT', 'Resistencia al Agua', 'IPX7 (Sumergible)'),
        ('Audífonos JBL Tune 770NC Over-Ear', 'Tipo de Diseño', 'Over-Ear (Diadema)'),
        ('Audífonos JBL Tune 770NC Over-Ear', 'Cancelación Activa de Ruido', 'Sí (ANC Activa)'),
        ('Apple AirPods Pro (2da Gen) USB-C', 'Tipo de Diseño', 'In-Ear (Intraural)'),
        ('Apple AirPods Pro (2da Gen) USB-C', 'Cancelación Activa de Ruido', 'Sí (ANC Activa)'),
        ('Apple AirPods Pro (2da Gen) USB-C', 'Resistencia al Agua', 'IP54 (Polvo y Salpicaduras)'),
        ('Apple AirPods 4 con ANC', 'Tipo de Diseño', 'In-Ear (Intraural)'),
        ('Apple AirPods 4 con ANC', 'Cancelación Activa de Ruido', 'Sí (ANC Activa)'),
        ('Audífonos Samsung Galaxy Buds FE', 'Tipo de Diseño', 'In-Ear (Intraural)'),
        ('Audífonos Samsung Galaxy Buds FE', 'Cancelación Activa de Ruido', 'Sí (ANC Activa)'),
        ('Audífonos Samsung Galaxy Buds3 Pro', 'Tipo de Diseño', 'In-Ear (Intraural)'),
        ('Audífonos Samsung Galaxy Buds3 Pro', 'Cancelación Activa de Ruido', 'Sí (ANC Activa)'),
        ('Audífonos HyperX Cloud III Cableados', 'Tipo de Diseño', 'Over-Ear (Diadema)'),
        ('Audífonos HyperX Cloud III Cableados', 'Conectividad Principal', 'Cable Jack 3.5mm'),
        ('Audífonos HyperX Cloud Alpha Wireless', 'Tipo de Diseño', 'Over-Ear (Diadema)'),
        ('Audífonos HyperX Cloud Alpha Wireless', 'Conectividad Principal', 'Inalámbrico RF 2.4GHz + Bluetooth'),
        ('Barra de Sonido LG S40T 2.1 Canales 300W', 'Tipo de Diseño', 'Parlante Portátil'),
        ('Barra de Sonido LG S40T 2.1 Canales 300W', 'Conectividad Principal', 'Bluetooth 5.3'),
        ('Parlante Marshall Emberton II Portátil', 'Tipo de Diseño', 'Parlante Portátil'),
        ('Parlante Marshall Emberton II Portátil', 'Resistencia al Agua', 'IPX7 (Sumergible)'),
        ('Audífonos Logitech G733 Lightspeed RGB', 'Tipo de Diseño', 'Over-Ear (Diadema)'),
        ('Audífonos Logitech G733 Lightspeed RGB', 'Conectividad Principal', 'Inalámbrico RF 2.4GHz + Bluetooth')
) AS s(nombre, caracteristica, valor) ON p.nombre = s.nombre
WHERE NOT EXISTS (
    SELECT 1 FROM especificaciones_tecnicas e WHERE e.id_producto = p.id_producto AND e.caracteristica = s.caracteristica
);

COMMIT;
