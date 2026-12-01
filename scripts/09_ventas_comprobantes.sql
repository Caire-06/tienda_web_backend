-- ============================================================================
-- 09. TechStore - 28 Ventas, Detalles y Comprobantes (Boletas y Facturas 3FN)
-- Ejecutar DESPUÉS de: 01..07 y 08_usuarios_clientes.sql
--
-- Incluye:
-- - Ventas repartidas en Hoy, Esta semana, Este mes y Mes anterior.
-- - Boletas (serie B001) y Facturas (serie F001) con Base Imponible + IGV 18%.
-- - Métodos de pago variados: tarjeta, yape, transferencia.
-- - Estados variados: Entregado/Pagado, Pendiente/Por verificar, Cancelado/Rechazado.
-- - Descuenta stock y suma vendidos únicamente en ventas no canceladas.
-- - Idempotente: omite pedidos cuyo numero (VTA-1xx) ya exista.
-- ============================================================================
BEGIN;

DO $$
DECLARE
    v_usuario_id   INTEGER;
    v_pedido_id    INTEGER;
    v_prod1_id     INTEGER;
    v_prod1_nom    VARCHAR(200);
    v_prod1_pre    NUMERIC(12,2);
    v_prod1_img    VARCHAR(300);
    v_prod2_id     INTEGER;
    v_prod2_nom    VARCHAR(200);
    v_prod2_pre    NUMERIC(12,2);
    v_prod2_img    VARCHAR(300);
    v_total        NUMERIC(12,2);
    v_subtotal     NUMERIC(12,2);
    v_igv          NUMERIC(12,2);
    v_fecha        TIMESTAMP;
    v_serie        VARCHAR(10);
    v_corr         INTEGER;
    v_es_anulado   BOOLEAN;
    rec            RECORD;
BEGIN
    FOR rec IN
        SELECT * FROM (
            VALUES
                -- (num, username, dias_atras, estado, estado_pago, metodo_pago, tipo_entrega, tipo_comp, doc, razon_social, prod1, cant1, prod2, cant2)
                -- HOY (0 días)
                ('VTA-101', 'mrodriguez', 0, 'Entregado', 'Pagado', 'yape', 'delivery_propio', 'Boleta', '70123451', 'María Elena Rodríguez Quispe', 'Apple iPhone 15 128GB Negro', 1, 'Cargador Apple USB-C 20W Original', 1),
                ('VTA-102', 'jperez', 0, 'Pendiente', 'Por verificar', 'transferencia', 'delivery_propio', 'Factura', '20601234561', 'Soluciones Digitales Lima S.A.C.', 'Laptop Lenovo ThinkPad E14 Gen 5 Core i7', 1, 'Mouse Logitech MX Master 3S Grafito', 1),
                ('VTA-103', 'lcastro', 0, 'Procesando', 'Pagado', 'tarjeta', 'recojo', 'Boleta', '70123453', 'Lucía Fernanda Castro Salazar', 'Audífonos Sony WH-1000XM5 Negros', 1, NULL, 0),
                ('VTA-104', 'cvasquez', 0, 'Pendiente', 'Pendiente', 'yape', 'delivery_propio', 'Boleta', '70123454', 'Carlos Eduardo Vásquez Torres', 'Teclado Redragon Fizz Pro K616 RGB', 2, 'Mouse Logitech G502 HERO Cableado', 1),

                -- ESTA SEMANA (1 - 3 días)
                ('VTA-105', 'atorres', 1, 'Entregado', 'Pagado', 'tarjeta', 'delivery_propio', 'Factura', '20548192011', 'Consultora Andina TI S.R.L.', 'Apple MacBook Air 13" M3 16GB / 256GB', 1, 'Hub USB-C UGREEN 6 en 1 HDMI 4K', 1),
                ('VTA-106', 'rgomez', 1, 'Enviado', 'Pagado', 'yape', 'agencia_destino', 'Boleta', '70123456', 'Ricardo Alonso Gómez Chávez', 'Samsung Galaxy S24 Ultra 12GB / 512GB', 1, 'Cargador Samsung Super Fast 45W USB-C', 1),
                ('VTA-107', 'vflores', 2, 'Entregado', 'Pagado', 'tarjeta', 'recojo', 'Boleta', '70123457', 'Valeria Nicol Flores Huamán', 'Parlante JBL Flip 7 Bluetooth', 2, NULL, 0),
                ('VTA-108', 'dramos', 2, 'Cancelado', 'Rechazado', 'transferencia', 'delivery_propio', 'Factura', '20609988771', 'Inversiones Tech Norte S.A.C.', 'Laptop ASUS ROG Strix G16 RTX 4060 Core i7', 1, NULL, 0),
                ('VTA-109', 'psanchez', 3, 'Entregado', 'Pagado', 'yape', 'delivery_propio', 'Boleta', '70123459', 'Patricia Isabel Sánchez Rojas', 'Xiaomi Redmi Note 13 Pro 5G 256GB', 1, 'Power Bank Xiaomi 20000mAh 50W Pro', 1),
                ('VTA-110', 'fhuerta', 3, 'Pendiente', 'Por verificar', 'transferencia', 'agencia_destino', 'Factura', '20519922334', 'Corporación Huerta & Asociados S.A.C.', 'Laptop HP Pavilion 15 Ryzen 5 16GB / 512GB', 2, 'Mochila Antirrobo TechStore Laptop 16"', 2),

                -- ESTE MES (4 - 12 días)
                ('VTA-111', 'kmedina', 4, 'Entregado', 'Pagado', 'tarjeta', 'delivery_propio', 'Boleta', '70123461', 'Karla Beatriz Medina Vargas', 'Apple AirPods Pro (2da Gen) USB-C', 1, 'Cargador Inalámbrico MagSafe Apple 15W', 1),
                ('VTA-112', 'mleon', 5, 'Entregado', 'Pagado', 'yape', 'recojo', 'Boleta', '70123462', 'Miguel Ángel León Gutiérrez', 'Mouse Razer Viper V3 HyperSpeed', 1, 'Teclado Razer Huntsman Mini 60% Óptico', 1),
                ('VTA-113', 'mrodriguez', 6, 'Entregado', 'Pagado', 'transferencia', 'delivery_propio', 'Factura', '20603344552', 'Estudio Creativo Surco S.A.C.', 'Apple MacBook Pro 14" M3 Pro 18GB / 512GB', 1, 'Hub USB-C Belkin 7 en 1 con Lector SD', 1),
                ('VTA-114', 'jperez', 7, 'Entregado', 'Pagado', 'tarjeta', 'delivery_propio', 'Boleta', '70123452', 'Juan Carlos Pérez Mendoza', 'Laptop Lenovo LOQ 15 RTX 4050 Core i5', 1, 'Base Enfriadora Laptop Cooler 6 Ventiladores', 1),
                ('VTA-115', 'lcastro', 8, 'Entregado', 'Pagado', 'yape', 'delivery_propio', 'Boleta', '70123453', 'Lucía Fernanda Castro Salazar', 'Parlante Marshall Emberton II Portátil', 1, NULL, 0),
                ('VTA-116', 'cvasquez', 9, 'Cancelado', 'Rechazado', 'yape', 'recojo', 'Boleta', '70123454', 'Carlos Eduardo Vásquez Torres', 'Samsung Galaxy A55 5G 8GB / 256GB', 1, NULL, 0),
                ('VTA-117', 'atorres', 10, 'Entregado', 'Pagado', 'tarjeta', 'delivery_propio', 'Factura', '20551122339', 'Arquitectura & Diseño Perú S.A.C.', 'Laptop Dell XPS 13 Core Ultra 7 16GB / 1TB', 1, 'Memoria SSD Externa Kingston XS1000 1TB', 1),
                ('VTA-118', 'rgomez', 11, 'Entregado', 'Pagado', 'transferencia', 'agencia_destino', 'Boleta', '70123456', 'Ricardo Alonso Gómez Chávez', 'Micrófono HyperX QuadCast S RGB', 1, 'Webcam Logitech Brio 4K Pro Stream', 1),

                -- MES ANTERIOR (22 - 40 días)
                ('VTA-119', 'vflores', 22, 'Entregado', 'Pagado', 'tarjeta', 'delivery_propio', 'Boleta', '70123457', 'Valeria Nicol Flores Huamán', 'HONOR Magic6 Lite 5G 256GB', 1, 'Kit Cargador Xiaomi 65W USB-C', 2),
                ('VTA-120', 'dramos', 24, 'Entregado', 'Pagado', 'transferencia', 'delivery_propio', 'Factura', '20604455667', 'Logística Integral Pacífico S.A.C.', 'Laptop Acer Aspire 5 Core i5 16GB / 512GB', 3, 'Mouse Logitech G502 HERO Cableado', 3),
                ('VTA-121', 'psanchez', 26, 'Entregado', 'Pagado', 'yape', 'recojo', 'Boleta', '70123459', 'Patricia Isabel Sánchez Rojas', 'Motorola Edge 50 Fusion 8GB / 256GB', 1, 'Audífonos Samsung Galaxy Buds FE', 1),
                ('VTA-122', 'fhuerta', 28, 'Entregado', 'Pagado', 'tarjeta', 'delivery_propio', 'Factura', '20519922334', 'Corporación Huerta & Asociados S.A.C.', 'Laptop ASUS ZenBook 14 OLED Core Ultra 7', 1, 'Soporte Plegable Aluminio para Laptop', 2),
                ('VTA-123', 'kmedina', 30, 'Entregado', 'Pagado', 'yape', 'delivery_propio', 'Boleta', '70123461', 'Karla Beatriz Medina Vargas', 'Audífonos JBL Tune 770NC Over-Ear', 1, 'Cable USB-C a USB-C UGREEN 100W 2m', 2),
                ('VTA-124', 'mleon', 32, 'Entregado', 'Pagado', 'tarjeta', 'recojo', 'Boleta', '70123462', 'Miguel Ángel León Gutiérrez', 'Laptop MSI Katana 15 Core i7 RTX 4060', 1, 'Audífonos HyperX Cloud Alpha Wireless', 1),
                ('VTA-125', 'mrodriguez', 34, 'Entregado', 'Pagado', 'yape', 'delivery_propio', 'Boleta', '70123451', 'María Elena Rodríguez Quispe', 'Xiaomi 14T Pro 12GB / 512GB', 1, 'Cargador UGREEN Nexode 100W GaN 4 Puertos', 1),
                ('VTA-126', 'jperez', 36, 'Entregado', 'Pagado', 'transferencia', 'delivery_propio', 'Factura', '20601234561', 'Soluciones Digitales Lima S.A.C.', 'Webcam Logitech C920s Pro HD 1080p', 2, 'Micrófono Fifine Ampligame AM8 XLR/USB', 2),
                ('VTA-127', 'lcastro', 38, 'Entregado', 'Pagado', 'tarjeta', 'delivery_propio', 'Boleta', '70123453', 'Lucía Fernanda Castro Salazar', 'Apple iPhone 16 128GB Ultramarino', 1, 'Apple AirPods 4 con ANC', 1),
                ('VTA-128', 'atorres', 40, 'Pendiente', 'Pendiente', 'transferencia', 'delivery_propio', 'Factura', '20551122339', 'Arquitectura & Diseño Perú S.A.C.', 'Laptop HP Envy x360 14" OLED Táctil', 1, 'Cargador Anker Nano II 65W GaN II', 1)
        ) AS t(num, username, dias_atras, estado, estado_pago, metodo_pago, tipo_entrega, tipo_comp, doc, razon_social, prod1, cant1, prod2, cant2)
    LOOP
        IF NOT EXISTS (SELECT 1 FROM pedidos WHERE numero = rec.num) THEN
            SELECT id_usuario INTO v_usuario_id FROM usuarios WHERE nombre_usuario = rec.username LIMIT 1;
            IF v_usuario_id IS NULL THEN
                SELECT id_usuario INTO v_usuario_id FROM usuarios ORDER BY id_usuario ASC LIMIT 1;
            END IF;

            SELECT id_producto, nombre, precio, imagen
              INTO v_prod1_id, v_prod1_nom, v_prod1_pre, v_prod1_img
              FROM productos WHERE nombre = rec.prod1 LIMIT 1;

            IF v_prod1_id IS NOT NULL THEN
                v_total := v_prod1_pre * rec.cant1;

                v_prod2_id := NULL;
                IF rec.prod2 IS NOT NULL AND rec.cant2 > 0 THEN
                    SELECT id_producto, nombre, precio, imagen
                      INTO v_prod2_id, v_prod2_nom, v_prod2_pre, v_prod2_img
                      FROM productos WHERE nombre = rec.prod2 LIMIT 1;
                    IF v_prod2_id IS NOT NULL THEN
                        v_total := v_total + (v_prod2_pre * rec.cant2);
                    END IF;
                END IF;

                v_fecha := CURRENT_TIMESTAMP - (rec.dias_atras || ' days')::interval;
                v_es_anulado := LOWER(rec.estado) LIKE '%cancel%' OR LOWER(rec.estado) LIKE '%anul%';

                INSERT INTO pedidos (
                    numero, fecha, id_usuario, estado, tipo_entrega, costo_envio,
                    fecha_procesando, fecha_envio, fecha_entrega,
                    metodo_pago, estado_pago, usuario_confirmo_pago,
                    correo_contacto, celular_contacto, direccion_envio, distrito_envio, total
                )
                VALUES (
                    rec.num, v_fecha, v_usuario_id, rec.estado, rec.tipo_entrega, 0.00,
                    CASE WHEN rec.estado IN ('Procesando','Enviado','Entregado') THEN v_fecha + interval '1 hour' ELSE NULL END,
                    CASE WHEN rec.estado IN ('Enviado','Entregado') THEN v_fecha + interval '4 hours' ELSE NULL END,
                    CASE WHEN rec.estado = 'Entregado' THEN v_fecha + interval '1 day' ELSE NULL END,
                    rec.metodo_pago, rec.estado_pago,
                    CASE WHEN rec.estado_pago = 'Pagado' THEN 'admin' ELSE NULL END,
                    'clientes@techstore.com', '987654321', 'Av. Principal 456', 'Lima', v_total
                )
                RETURNING id_pedido INTO v_pedido_id;

                -- Detalle 1
                INSERT INTO detalle_pedidos (id_pedido, producto_id, nombre, precio_unitario, cantidad, imagen)
                VALUES (v_pedido_id, v_prod1_id, v_prod1_nom, v_prod1_pre, rec.cant1, v_prod1_img);

                IF NOT v_es_anulado THEN
                    UPDATE productos
                       SET stock = GREATEST(0, COALESCE(stock, 0) - rec.cant1),
                           vendidos = COALESCE(vendidos, 0) + rec.cant1
                     WHERE id_producto = v_prod1_id;
                END IF;

                -- Detalle 2
                IF v_prod2_id IS NOT NULL THEN
                    INSERT INTO detalle_pedidos (id_pedido, producto_id, nombre, precio_unitario, cantidad, imagen)
                    VALUES (v_pedido_id, v_prod2_id, v_prod2_nom, v_prod2_pre, rec.cant2, v_prod2_img);

                    IF NOT v_es_anulado THEN
                        UPDATE productos
                           SET stock = GREATEST(0, COALESCE(stock, 0) - rec.cant2),
                               vendidos = COALESCE(vendidos, 0) + rec.cant2
                         WHERE id_producto = v_prod2_id;
                    END IF;
                END IF;

                -- Comprobante (3FN) con serie, correlativo secuencial y fecha_emision
                v_serie := CASE WHEN rec.tipo_comp = 'Factura' THEN 'F001' ELSE 'B001' END;
                SELECT COUNT(*) + 1 INTO v_corr FROM comprobantes_pedido WHERE serie = v_serie;

                v_subtotal := ROUND(v_total / 1.18, 2);
                v_igv := ROUND(v_total - v_subtotal, 2);

                INSERT INTO comprobantes_pedido (
                    id_pedido, tipo, serie, correlativo, fecha_emision,
                    documento, nombre_razon_social, direccion_fiscal,
                    subtotal, igv, total
                )
                VALUES (
                    v_pedido_id, rec.tipo_comp, v_serie, LPAD(v_corr::text, 6, '0'), v_fecha,
                    rec.doc, rec.razon_social, 'Av. Comercial 789, Lima',
                    v_subtotal, v_igv, v_total
                );
            END IF;
        END IF;
    END LOOP;
END $$;

COMMIT;
