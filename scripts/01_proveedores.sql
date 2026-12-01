-- ============================================================================
-- 01. TechStore - Proveedores Tecnológicos Mayoristas (Perú) - 3FN
-- Base de datos objetivo: bd_sistema_negocio (PostgreSQL / Neon Tech)
-- Idempotente: No duplica registros (filtra por RUC).
-- ============================================================================
BEGIN;

CREATE TABLE IF NOT EXISTS proveedores (
    id_proveedor        SERIAL PRIMARY KEY,
    nombre              VARCHAR(200) NOT NULL,
    ruc                 VARCHAR(20) UNIQUE,
    contacto            VARCHAR(100),
    telefono            VARCHAR(30),
    email               VARCHAR(120),
    direccion           VARCHAR(300),
    activo              BOOLEAN NOT NULL DEFAULT TRUE,
    fecha_creacion      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP
);

ALTER TABLE proveedores ADD COLUMN IF NOT EXISTS activo BOOLEAN NOT NULL DEFAULT TRUE;
ALTER TABLE proveedores ADD COLUMN IF NOT EXISTS fecha_creacion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE proveedores ADD COLUMN IF NOT EXISTS fecha_actualizacion TIMESTAMP;

INSERT INTO proveedores (nombre, ruc, contacto, telefono, email, direccion, activo, fecha_creacion, fecha_actualizacion)
SELECT v.nombre, v.ruc, v.contacto, v.telefono, v.email, v.direccion, TRUE, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM (
    VALUES
        ('Grupo Deltron S.A.', '20212301465', 'Carlos Mendoza', '+51 (01) 415-0100', 'ventas@deltron.com.pe', 'Av. Manuel Gómez 245, Lince, Lima'),
        ('Ingram Micro Perú S.A.C.', '20387532671', 'Mariana Silva', '+51 (01) 618-9000', 'contacto.peru@ingrammicro.com', 'Av. Rivera Navarrete 501 Piso 14, San Isidro, Lima'),
        ('Máxima Internacional S.A.', '20254921612', 'Jorge Ramos', '+51 (01) 619-3300', 'ventas@maximainternacional.com', 'Calle Los Ficus 180, Miraflores, Lima'),
        ('Intcomex Perú S.A.C.', '20512847391', 'Lucía Fernández', '+51 (01) 705-4400', 'compras.pe@intcomex.com', 'Av. Nicolás Arriola 740, La Victoria, Lima'),
        ('Compudiskett S.R.L.', '20100357891', 'Ricardo Paredes', '+51 (01) 421-8800', 'corporativo@compudiskett.com.pe', 'Av. Garcilaso de la Vega 1250, Cercado de Lima'),
        ('TechData Perú Distribución S.A.C.', '20601948273', 'Valeria Quispe', '+51 (01) 630-2200', 'pedidos@techdataperu.com', 'Av. Javier Prado Este 4403, Santiago de Surco, Lima'),
        ('iShop Distribución Autorizada S.A.C.', '20548291034', 'Andrés Salazar', '+51 (01) 712-9000', 'b2b@ishopperu.com', 'Av. Santa Cruz 855, Miraflores, Lima'),
        ('Xiaomi Perú Mayorista S.A.C.', '20604819283', 'Diego Torres', '+51 998 450 210', 'mayorista@miperustore.pe', 'Av. República de Panamá 3418, San Isidro, Lima'),
        ('Samsung Electronics Perú S.A.C.', '20506910421', 'Sofía Vargas', '+51 (01) 611-7700', 'b2b.pe@samsung.com', 'Av. Pardo y Aliaga 640 Piso 10, San Isidro, Lima'),
        ('Periféricos & Audio Gaming S.A.C.', '20607731942', 'Fernando Castro', '+51 987 612 340', 'distribucion@audiogaming.pe', 'Jr. Camaná 615 Int. 204, Cercado de Lima')
) AS v(nombre, ruc, contacto, telefono, email, direccion)
WHERE NOT EXISTS (SELECT 1 FROM proveedores p WHERE p.ruc = v.ruc);

COMMIT;
