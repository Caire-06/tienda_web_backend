-- ============================================================================
-- 07. TechStore - Historial Kardex (Entradas de Mercadería con Proveedores)
-- Ejecutar DESPUÉS de:
--   01_proveedores.sql y 02..06_productos_*.sql (y teniendo al menos 1 usuario)
--
-- ¿Qué hace este script?
-- 1. Crea movimientos reales en 'entradas' y 'detalle_entradas' con proveedor,
--    costo unitario de compra, factura, guía de remisión y fechas escalonadas.
-- 2. Para 10 productos estrella (2 por categoría) registra 2 lotes de compra
--    en distintas fechas y costos para demostrar el Costo Promedio Ponderado.
-- 3. Actualiza exactamente 'productos.stock' y asigna el PVP 'productos.precio'.
-- 4. Es idempotente: omite productos que ya tengan movimientos en 'detalle_entradas'.
-- ============================================================================
BEGIN;

DO $$
DECLARE
    v_usuario_id   INTEGER;
    v_entrada_id   INTEGER;
    v_producto_id  INTEGER;
    v_proveedor_id INTEGER;
    v_idx          INTEGER := 0;
    rec            RECORD;
BEGIN
    -- 1. Buscar un usuario válido de Almacén o Administrador
    SELECT u.id_usuario
      INTO v_usuario_id
      FROM usuarios u
      LEFT JOIN rol r ON r.rol_id = u.rol_id
     WHERE UPPER(COALESCE(r.nombre_rol, '')) IN ('ALMACEN', 'ADMINISTRADOR', 'ADMIN')
     ORDER BY u.id_usuario ASC
     LIMIT 1;

    IF v_usuario_id IS NULL THEN
        SELECT id_usuario INTO v_usuario_id FROM usuarios ORDER BY id_usuario ASC LIMIT 1;
    END IF;

    IF v_usuario_id IS NULL THEN
        RAISE EXCEPTION 'No existe ningún usuario en la tabla usuarios. Crea un usuario (o ejecuta insertar_usuarios_prueba.sql) antes de cargar el Kardex.';
    END IF;

    -- 2. Recorrer los 75 productos con su proveedor, lote 1, lote 2 opcional y PVP
    FOR rec IN
        SELECT *
        FROM (
            VALUES
                -- ================= SMARTPHONES (15) =================
                ('Apple iPhone 15 128GB Negro', '20548291034', 18, 2950.00, 3699.00, 48, 8, 2990.00, 5),
                ('Apple iPhone 15 Pro Max 256GB Titanio', '20548291034', 12, 4450.00, 5499.00, 46, 0, 0.00, 0),
                ('Apple iPhone 14 128GB Azul Medianoche', '20548291034', 18, 2350.00, 2999.00, 45, 0, 0.00, 0),
                ('Apple iPhone 16 128GB Ultramarino', '20548291034', 14, 3450.00, 4299.00, 45, 0, 0.00, 0),
                ('Samsung Galaxy A55 5G 8GB / 256GB', '20506910421', 20, 1120.00, 1481.00, 47, 10, 1150.00, 4),
                ('Samsung Galaxy S24 Ultra 12GB / 512GB', '20506910421', 12, 3850.00, 4799.00, 44, 0, 0.00, 0),
                ('Samsung Galaxy S24 FE 8GB / 256GB', '20506910421', 15, 2150.00, 2699.00, 43, 0, 0.00, 0),
                ('Samsung Galaxy A35 5G 8GB / 128GB', '20506910421', 22, 890.00, 1199.00, 42, 0, 0.00, 0),
                ('Xiaomi Redmi Note 13 Pro 5G 256GB', '20604819283', 28, 960.00, 1299.00, 45, 0, 0.00, 0),
                ('Xiaomi 14T Pro 12GB / 512GB', '20604819283', 15, 2290.00, 2899.00, 44, 0, 0.00, 0),
                ('Xiaomi POCO X6 Pro 5G 12GB / 512GB', '20604819283', 20, 1080.00, 1449.00, 42, 0, 0.00, 0),
                ('HONOR Magic6 Lite 5G 256GB', '20512847391', 25, 840.00, 1149.00, 43, 0, 0.00, 0),
                ('HONOR 200 5G 12GB / 512GB', '20512847391', 16, 1490.00, 1899.00, 41, 0, 0.00, 0),
                ('Motorola Edge 50 Fusion 8GB / 256GB', '20254921612', 20, 1050.00, 1399.00, 42, 0, 0.00, 0),
                ('Motorola Moto G84 5G 8GB / 256GB', '20254921612', 22, 720.00, 949.00, 41, 0, 0.00, 0),

                -- ================= AUDIO (15) =================
                ('Audífonos Sony WH-1000XM4 ANC', '20607731942', 16, 790.00, 1049.00, 48, 8, 810.00, 5),
                ('Audífonos Sony WH-1000XM5 Negros', '20607731942', 14, 1080.00, 1399.00, 46, 0, 0.00, 0),
                ('Audífonos Sony WF-C700N TWS', '20607731942', 22, 250.00, 349.00, 45, 0, 0.00, 0),
                ('Parlante JBL Flip 7 Bluetooth', '20607731942', 24, 240.00, 329.00, 47, 18, 248.00, 2),
                ('Parlante JBL Charge 5 Wi-Fi / BT', '20607731942', 16, 460.00, 629.00, 44, 0, 0.00, 0),
                ('Audífonos JBL Tune 770NC Over-Ear', '20607731942', 20, 290.00, 399.00, 43, 0, 0.00, 0),
                ('Apple AirPods Pro (2da Gen) USB-C', '20548291034', 18, 790.00, 999.00, 45, 0, 0.00, 0),
                ('Apple AirPods 4 con ANC', '20548291034', 18, 590.00, 769.00, 44, 0, 0.00, 0),
                ('Audífonos Samsung Galaxy Buds FE', '20506910421', 25, 210.00, 289.00, 43, 0, 0.00, 0),
                ('Audífonos Samsung Galaxy Buds3 Pro', '20506910421', 15, 620.00, 829.00, 42, 0, 0.00, 0),
                ('Audífonos HyperX Cloud III Cableados', '20607731942', 20, 270.00, 369.00, 42, 0, 0.00, 0),
                ('Audífonos HyperX Cloud Alpha Wireless', '20607731942', 14, 540.00, 729.00, 41, 0, 0.00, 0),
                ('Barra de Sonido LG S40T 2.1 Canales 300W', '20254921612', 14, 440.00, 599.00, 41, 0, 0.00, 0),
                ('Parlante Marshall Emberton II Portátil', '20607731942', 15, 490.00, 679.00, 42, 0, 0.00, 0),
                ('Audífonos Logitech G733 Lightspeed RGB', '20607731942', 18, 410.00, 559.00, 41, 0, 0.00, 0),

                -- ================= LAPTOPS (15) =================
                ('Laptop Lenovo IdeaPad Slim 3 Ryzen 7', '20212301465', 12, 1980.00, 2599.00, 48, 6, 2020.00, 4),
                ('Laptop Lenovo LOQ 15 RTX 4050 Core i5', '20212301465', 10, 3150.00, 3999.00, 46, 0, 0.00, 0),
                ('Laptop Lenovo ThinkPad E14 Gen 5 Core i7', '20387532671', 12, 3490.00, 4399.00, 45, 0, 0.00, 0),
                ('Apple MacBook Air 13" M3 16GB / 256GB', '20548291034', 10, 4150.00, 5199.00, 44, 5, 4200.00, 2),
                ('Apple MacBook Pro 14" M3 Pro 18GB / 512GB', '20548291034', 8, 7100.00, 8699.00, 43, 0, 0.00, 0),
                ('Laptop ASUS ZenBook 14 OLED Core Ultra 7', '20387532671', 12, 3850.00, 4899.00, 43, 0, 0.00, 0),
                ('Laptop ASUS ROG Strix G16 RTX 4060 Core i7', '20601948273', 10, 4950.00, 6299.00, 42, 0, 0.00, 0),
                ('Laptop ASUS TUF Gaming A15 Ryzen 7 RTX 4050', '20212301465', 12, 3350.00, 4299.00, 42, 0, 0.00, 0),
                ('Laptop HP Victus 15 RTX 4050 Core i5', '20387532671', 14, 2890.00, 3699.00, 41, 0, 0.00, 0),
                ('Laptop HP Pavilion 15 Ryzen 5 16GB / 512GB', '20212301465', 16, 1750.00, 2299.00, 44, 0, 0.00, 0),
                ('Laptop HP Envy x360 14" OLED Táctil', '20601948273', 10, 3390.00, 4299.00, 45, 0, 0.00, 0),
                ('Laptop Acer Nitro V 15 Core i5 RTX 4050', '20512847391', 14, 2750.00, 3499.00, 42, 0, 0.00, 0),
                ('Laptop Acer Aspire 5 Core i5 16GB / 512GB', '20512847391', 18, 1690.00, 2199.00, 45, 0, 0.00, 0),
                ('Laptop Dell XPS 13 Core Ultra 7 16GB / 1TB', '20601948273', 10, 4750.00, 5999.00, 41, 0, 0.00, 0),
                ('Laptop MSI Katana 15 Core i7 RTX 4060', '20100357891', 10, 4490.00, 5699.00, 43, 0, 0.00, 0),

                -- ================= PERIFÉRICOS (15) =================
                ('Mouse Logitech G502 HERO Cableado', '20607731942', 24, 165.00, 229.00, 48, 12, 170.00, 4),
                ('Mouse Logitech G Pro X Superlight 2', '20607731942', 15, 430.00, 569.00, 45, 0, 0.00, 0),
                ('Mouse Logitech MX Master 3S Grafito', '20387532671', 16, 310.00, 419.00, 44, 0, 0.00, 0),
                ('Teclado Redragon Fizz Pro K616 RGB', '20100357891', 20, 148.00, 215.00, 46, 12, 152.00, 3),
                ('Teclado Redragon Kumara K552 RGB', '20100357891', 24, 130.00, 189.00, 44, 0, 0.00, 0),
                ('Mouse Razer DeathAdder Essential Blanco', '20607731942', 30, 85.00, 129.00, 43, 0, 0.00, 0),
                ('Mouse Razer Viper V3 HyperSpeed', '20607731942', 18, 210.00, 289.00, 43, 0, 0.00, 0),
                ('Teclado Razer Huntsman Mini 60% Óptico', '20607731942', 15, 360.00, 479.00, 42, 0, 0.00, 0),
                ('Teclado HyperX Alloy Origins 65 RGB', '20607731942', 16, 295.00, 399.00, 42, 0, 0.00, 0),
                ('Teclado Keychron K2 V2 Wireless Mac/Win', '20100357891', 15, 290.00, 389.00, 41, 0, 0.00, 0),
                ('Webcam Logitech C920s Pro HD 1080p', '20212301465', 20, 220.00, 299.00, 43, 0, 0.00, 0),
                ('Webcam Logitech Brio 4K Pro Stream', '20387532671', 14, 520.00, 699.00, 42, 0, 0.00, 0),
                ('Micrófono Fifine Ampligame AM8 XLR/USB', '20607731942', 20, 175.00, 249.00, 42, 0, 0.00, 0),
                ('Micrófono HyperX QuadCast S RGB', '20607731942', 15, 440.00, 589.00, 41, 0, 0.00, 0),
                ('Mouse Corsair Dark Core RGB Pro SE', '20100357891', 14, 280.00, 379.00, 41, 0, 0.00, 0),

                -- ================= ACCESORIOS (15) =================
                ('Kit Cargador Xiaomi 65W USB-C', '20604819283', 40, 35.00, 59.00, 48, 20, 37.00, 2),
                ('Power Bank Xiaomi 20000mAh 50W Pro', '20604819283', 24, 135.00, 199.00, 46, 0, 0.00, 0),
                ('Hub USB-C UGREEN 6 en 1 HDMI 4K', '20512847391', 28, 92.00, 139.00, 46, 12, 95.00, 3),
                ('Cargador UGREEN Nexode 100W GaN 4 Puertos', '20512847391', 22, 145.00, 219.00, 44, 0, 0.00, 0),
                ('Cable USB-C a USB-C UGREEN 100W 2m', '20512847391', 50, 22.00, 45.00, 44, 0, 0.00, 0),
                ('Cargador Anker Nano II 65W GaN II', '20254921612', 26, 120.00, 179.00, 45, 0, 0.00, 0),
                ('Power Bank Anker 737 24000mAh 140W', '20254921612', 14, 390.00, 529.00, 43, 0, 0.00, 0),
                ('Cargador Apple USB-C 20W Original', '20548291034', 35, 62.00, 99.00, 45, 0, 0.00, 0),
                ('Cargador Inalámbrico MagSafe Apple 15W', '20548291034', 22, 125.00, 179.00, 43, 0, 0.00, 0),
                ('Cargador Samsung Super Fast 45W USB-C', '20506910421', 28, 85.00, 139.00, 43, 0, 0.00, 0),
                ('Base Enfriadora Laptop Cooler 6 Ventiladores', '20100357891', 24, 75.00, 119.00, 42, 0, 0.00, 0),
                ('Soporte Plegable Aluminio para Laptop', '20512847391', 35, 48.00, 79.00, 42, 0, 0.00, 0),
                ('Mochila Antirrobo TechStore Laptop 16"', '20100357891', 20, 110.00, 169.00, 41, 0, 0.00, 0),
                ('Memoria SSD Externa Kingston XS1000 1TB', '20212301465', 18, 240.00, 329.00, 41, 0, 0.00, 0),
                ('Hub USB-C Belkin 7 en 1 con Lector SD', '20387532671', 20, 160.00, 229.00, 41, 0, 0.00, 0)
        ) AS t(nombre_prod, ruc_prov, cant1, costo1, pvp, dias_atras1, cant2, costo2, dias_atras2)
    LOOP
        SELECT id_producto INTO v_producto_id FROM productos WHERE nombre = rec.nombre_prod LIMIT 1;
        SELECT id_proveedor INTO v_proveedor_id FROM proveedores WHERE ruc = rec.ruc_prov LIMIT 1;

        IF v_producto_id IS NOT NULL AND v_proveedor_id IS NOT NULL THEN
            -- Evitar duplicar si este producto ya tiene movimientos en detalle_entradas
            IF NOT EXISTS (SELECT 1 FROM detalle_entradas de WHERE de.producto_id = v_producto_id) THEN
                v_idx := v_idx + 1;

                -- LOTE 1
                INSERT INTO entradas (fecha, id_usuario)
                VALUES (CURRENT_TIMESTAMP - (rec.dias_atras1 || ' days')::interval, v_usuario_id)
                RETURNING id_entrada INTO v_entrada_id;

                INSERT INTO detalle_entradas (id_entrada, id_proveedor, producto_id, nombre, costo_unitario, cantidad, factura, guia)
                VALUES (
                    v_entrada_id,
                    v_proveedor_id,
                    v_producto_id,
                    rec.nombre_prod,
                    rec.costo1,
                    rec.cant1,
                    'F001-' || LPAD(v_idx::text, 6, '0'),
                    'T001-' || LPAD(v_idx::text, 6, '0')
                );

                -- LOTE 2 (si aplica, para demostrar Costo Promedio Ponderado)
                IF rec.cant2 > 0 THEN
                    v_idx := v_idx + 1;

                    INSERT INTO entradas (fecha, id_usuario)
                    VALUES (CURRENT_TIMESTAMP - (rec.dias_atras2 || ' days')::interval, v_usuario_id)
                    RETURNING id_entrada INTO v_entrada_id;

                    INSERT INTO detalle_entradas (id_entrada, id_proveedor, producto_id, nombre, costo_unitario, cantidad, factura, guia)
                    VALUES (
                        v_entrada_id,
                        v_proveedor_id,
                        v_producto_id,
                        rec.nombre_prod,
                        rec.costo2,
                        rec.cant2,
                        'F001-' || LPAD(v_idx::text, 6, '0'),
                        'T001-' || LPAD(v_idx::text, 6, '0')
                    );
                END IF;

                -- Actualizar stock exacto y PVP vigente del producto
                UPDATE productos
                   SET stock = rec.cant1 + rec.cant2,
                       precio = rec.pvp,
                       fecha_actualizacion = CURRENT_TIMESTAMP
                 WHERE id_producto = v_producto_id;
            END IF;
        END IF;
    END LOOP;
END $$;

COMMIT;
