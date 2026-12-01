-- ============================================================================
-- 05. TechStore - 15 Periféricos + Especificaciones Técnicas (3FN)
-- Se crean con stock=0 y precio=0.00 para ser valorizados e ingresados en Kardex (07_kardex_entradas.sql).
-- ============================================================================
BEGIN;

WITH nuevos AS (
    INSERT INTO productos (nombre, categoria, precio, stock, vendidos, imagen, descripcion, activo, marca, usuario_registro, fecha_creacion)
    SELECT v.nombre, 'Periféricos', 0.00, 0, 0, v.imagen, v.descripcion, TRUE, v.marca, 'SISTEMA', CURRENT_TIMESTAMP
    FROM (
        VALUES
            ('Mouse Logitech G502 HERO Cableado', 'Logitech', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283457/techstore/productos/x0tf8pobbhkai8ja3rki.webp', 'Sensor óptico HERO 25K DPI, 11 botones programables y sistema de pesas ajustables.'),
            ('Mouse Logitech G Pro X Superlight 2', 'Logitech', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283457/techstore/productos/x0tf8pobbhkai8ja3rki.webp', 'Ultraligero de 60 gramos, switches híbridos LIGHTFORCE y sensor HERO 2 de 32K DPI.'),
            ('Mouse Logitech MX Master 3S Grafito', 'Logitech', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283457/techstore/productos/x0tf8pobbhkai8ja3rki.webp', 'Rueda electromagnética MagSpeed, clics silenciosos, 8000 DPI sobre cristal y multidispositivo.'),
            ('Teclado Redragon Fizz Pro K616 RGB', 'Redragon', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283650/techstore/productos/otje91i9tsezcdkaso9o.webp', 'Teclado mecánico compacto 60% tri-modo inalámbrico 2.4GHz/BT/USB-C con switches rojos.'),
            ('Teclado Redragon Kumara K552 RGB', 'Redragon', 'https://images.unsplash.com/photo-1636036817905-0d87619a3ee7?auto=format&fit=crop&w=900&q=80', 'Formato TKL compacto con base metálica reforzada, switches Outemu Blue y anti-ghosting completo.'),
            ('Mouse Razer DeathAdder Essential Blanco', 'Razer', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283457/techstore/productos/x0tf8pobbhkai8ja3rki.webp', 'Forma ergonómica clásica para diestros, sensor óptico de 6400 DPI y 5 botones Hyperesponse.'),
            ('Mouse Razer Viper V3 HyperSpeed', 'Razer', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283457/techstore/productos/x0tf8pobbhkai8ja3rki.webp', 'Sensor óptico Focus Pro 30K, hasta 280 horas de juego inalámbrico de baja latencia.'),
            ('Teclado Razer Huntsman Mini 60% Óptico', 'Razer', 'https://images.unsplash.com/photo-1636036817905-0d87619a3ee7?auto=format&fit=crop&w=900&q=80', 'Switches ópticos lineales ultrarrápidos, keycaps PBT de doble inyección y cable USB-C desmontable.'),
            ('Teclado HyperX Alloy Origins 65 RGB', 'HyperX', 'https://images.unsplash.com/photo-1636036817905-0d87619a3ee7?auto=format&fit=crop&w=900&q=80', 'Cuerpo completo de aluminio aeronáutico, switches mecánicos HyperX Red y teclas PBT.'),
            ('Teclado Keychron K2 V2 Wireless Mac/Win', 'Keychron', 'https://images.unsplash.com/photo-1636036817905-0d87619a3ee7?auto=format&fit=crop&w=900&q=80', 'Formato 75% hot-swappable, Bluetooth 5.1 para hasta 3 equipos y switches Gateron Brown.'),
            ('Webcam Logitech C920s Pro HD 1080p', 'Logitech', 'https://images.unsplash.com/photo-1636036817905-0d87619a3ee7?auto=format&fit=crop&w=900&q=80', 'Video Full HD 1080p a 30fps, lente de cristal, corrección automática de luz y tapa de privacidad.'),
            ('Webcam Logitech Brio 4K Pro Stream', 'Logitech', 'https://images.unsplash.com/photo-1636036817905-0d87619a3ee7?auto=format&fit=crop&w=900&q=80', 'Ultra HD 4K con tecnología RightLight 3 HDR y compatible con Windows Hello.'),
            ('Micrófono Fifine Ampligame AM8 XLR/USB', 'Fifine', 'https://images.unsplash.com/photo-1636036817905-0d87619a3ee7?auto=format&fit=crop&w=900&q=80', 'Micrófono dinámico dual USB-C/XLR con control de ganancia, botón mute táctil e iluminación RGB.'),
            ('Micrófono HyperX QuadCast S RGB', 'HyperX', 'https://images.unsplash.com/photo-1636036817905-0d87619a3ee7?auto=format&fit=crop&w=900&q=80', 'Cuatro patrones polares seleccionables, soporte antivibración integrado e iluminación RGB personalizable.'),
            ('Mouse Corsair Dark Core RGB Pro SE', 'Corsair', 'https://res.cloudinary.com/svlpcuhv/image/upload/v1794283457/techstore/productos/x0tf8pobbhkai8ja3rki.webp', 'Carga inalámbrica Qi, polling rate de 2000Hz SLIPSTREAM y sensor óptico de 18000 DPI.')
    ) AS v(nombre, marca, imagen, descripcion)
    WHERE NOT EXISTS (SELECT 1 FROM productos p WHERE p.nombre = v.nombre)
    RETURNING id_producto, nombre
)
INSERT INTO especificaciones_tecnicas (id_producto, caracteristica, valor, usuario_registro, activo, fecha_creacion)
SELECT p.id_producto, s.caracteristica, s.valor, 'SISTEMA', TRUE, CURRENT_TIMESTAMP
FROM productos p
JOIN (
    VALUES
        ('Mouse Logitech G502 HERO Cableado', 'Tipo de Periférico', 'Mouse Gamer'),
        ('Mouse Logitech G502 HERO Cableado', 'Conexión / Interfaz', 'Alámbrico USB-A'),
        ('Mouse Logitech G502 HERO Cableado', 'Iluminación', 'RGB Programable'),
        ('Mouse Logitech G Pro X Superlight 2', 'Tipo de Periférico', 'Mouse Gamer'),
        ('Mouse Logitech G Pro X Superlight 2', 'Conexión / Interfaz', 'Inalámbrico 2.4GHz'),
        ('Mouse Logitech MX Master 3S Grafito', 'Tipo de Periférico', 'Mouse Gamer'),
        ('Mouse Logitech MX Master 3S Grafito', 'Conexión / Interfaz', 'Bluetooth + Receptor 2.4GHz'),
        ('Teclado Redragon Fizz Pro K616 RGB', 'Tipo de Periférico', 'Teclado Mecánico'),
        ('Teclado Redragon Fizz Pro K616 RGB', 'Conexión / Interfaz', 'Tri-Modo (Cable / 2.4GHz / BT)'),
        ('Teclado Redragon Fizz Pro K616 RGB', 'Iluminación', 'RGB Programable'),
        ('Teclado Redragon Kumara K552 RGB', 'Tipo de Periférico', 'Teclado Mecánico'),
        ('Teclado Redragon Kumara K552 RGB', 'Conexión / Interfaz', 'Alámbrico USB-A'),
        ('Teclado Redragon Kumara K552 RGB', 'Iluminación', 'RGB Programable'),
        ('Mouse Razer DeathAdder Essential Blanco', 'Tipo de Periférico', 'Mouse Gamer'),
        ('Mouse Razer DeathAdder Essential Blanco', 'Conexión / Interfaz', 'Alámbrico USB-A'),
        ('Mouse Razer Viper V3 HyperSpeed', 'Tipo de Periférico', 'Mouse Gamer'),
        ('Mouse Razer Viper V3 HyperSpeed', 'Conexión / Interfaz', 'Inalámbrico 2.4GHz'),
        ('Teclado Razer Huntsman Mini 60% Óptico', 'Tipo de Periférico', 'Teclado Mecánico'),
        ('Teclado Razer Huntsman Mini 60% Óptico', 'Iluminación', 'RGB Programable'),
        ('Teclado HyperX Alloy Origins 65 RGB', 'Tipo de Periférico', 'Teclado Mecánico'),
        ('Teclado HyperX Alloy Origins 65 RGB', 'Iluminación', 'RGB Programable'),
        ('Teclado Keychron K2 V2 Wireless Mac/Win', 'Tipo de Periférico', 'Teclado Mecánico'),
        ('Teclado Keychron K2 V2 Wireless Mac/Win', 'Conexión / Interfaz', 'Bluetooth + Receptor 2.4GHz'),
        ('Webcam Logitech C920s Pro HD 1080p', 'Tipo de Periférico', 'Webcam FHD'),
        ('Webcam Logitech C920s Pro HD 1080p', 'Conexión / Interfaz', 'Alámbrico USB-A'),
        ('Webcam Logitech Brio 4K Pro Stream', 'Tipo de Periférico', 'Webcam FHD'),
        ('Webcam Logitech Brio 4K Pro Stream', 'Conexión / Interfaz', 'Alámbrico USB-C'),
        ('Micrófono Fifine Ampligame AM8 XLR/USB', 'Tipo de Periférico', 'Micrófono USB Gamer'),
        ('Micrófono Fifine Ampligame AM8 XLR/USB', 'Iluminación', 'RGB Programable'),
        ('Micrófono HyperX QuadCast S RGB', 'Tipo de Periférico', 'Micrófono USB Gamer'),
        ('Micrófono HyperX QuadCast S RGB', 'Iluminación', 'RGB Programable'),
        ('Mouse Corsair Dark Core RGB Pro SE', 'Tipo de Periférico', 'Mouse Gamer'),
        ('Mouse Corsair Dark Core RGB Pro SE', 'Conexión / Interfaz', 'Inalámbrico 2.4GHz')
) AS s(nombre, caracteristica, valor) ON p.nombre = s.nombre
WHERE NOT EXISTS (
    SELECT 1 FROM especificaciones_tecnicas e WHERE e.id_producto = p.id_producto AND e.caracteristica = s.caracteristica
);

COMMIT;
