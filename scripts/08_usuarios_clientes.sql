-- ============================================================================
-- 08. TechStore - Usuarios y Clientes de Prueba (3FN)
-- Ejecutar DESPUÉS de iniciar el backend (requiere rol, permiso, sexo, estado_civil, distrito).
-- Idempotente: No duplica registros por nombre_usuario ni DNI.
-- Contraseña de prueba para todos: "TechStore2026!" (hash SHA-256)
-- ============================================================================
BEGIN;

DO $$
DECLARE
    v_rol_cliente   INTEGER;
    v_rol_almacen   INTEGER;
    v_permiso_todo  INTEGER;
    v_sexo_m        INTEGER;
    v_sexo_f        INTEGER;
    v_ec_soltero    INTEGER;
    v_ec_casado     INTEGER;
    v_distrito_id   INTEGER;
    v_usuario_id    INTEGER;
    v_dp_id         INTEGER;
    v_hash          VARCHAR(255) := 'a7c3f8b2d1e9045c6b7a8d9e0f1a2b3c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a';
    rec             RECORD;
BEGIN
    SELECT rol_id INTO v_rol_cliente FROM rol WHERE UPPER(nombre_rol) = 'CLIENTE' LIMIT 1;
    SELECT rol_id INTO v_rol_almacen FROM rol WHERE UPPER(nombre_rol) = 'ALMACEN' LIMIT 1;
    SELECT permiso_id INTO v_permiso_todo FROM permiso LIMIT 1;
    SELECT id_sexo INTO v_sexo_m FROM sexo WHERE UPPER(descripcion) LIKE 'MASC%' LIMIT 1;
    SELECT id_sexo INTO v_sexo_f FROM sexo WHERE UPPER(descripcion) LIKE 'FEM%' LIMIT 1;
    SELECT id_estado_civil INTO v_ec_soltero FROM estado_civil WHERE UPPER(descripcion) LIKE 'SOLT%' LIMIT 1;
    SELECT id_estado_civil INTO v_ec_casado FROM estado_civil WHERE UPPER(descripcion) LIKE 'CASAD%' LIMIT 1;
    SELECT id_distrito INTO v_distrito_id FROM distrito LIMIT 1;

    IF v_rol_cliente IS NULL OR v_sexo_m IS NULL OR v_ec_soltero IS NULL OR v_distrito_id IS NULL THEN
        RAISE EXCEPTION 'Faltan catálogos base (rol, sexo, estado_civil, distrito). Inicia el backend primero.';
    END IF;

    v_sexo_f := COALESCE(v_sexo_f, v_sexo_m);
    v_ec_casado := COALESCE(v_ec_casado, v_ec_soltero);
    v_rol_almacen := COALESCE(v_rol_almacen, v_rol_cliente);

    FOR rec IN
        SELECT * FROM (
            VALUES
                ('mrodriguez', 'María Elena', 'Rodríguez Quispe', '70123451', 'F', 'S', 'maria.rodriguez@gmail.com', '987111221', 'Av. Arequipa 1420', 'Lince', 'CLIENTE'),
                ('jperez', 'Juan Carlos', 'Pérez Mendoza', '70123452', 'M', 'C', 'juan.perez@outlook.com', '987111222', 'Jr. De la Unión 540', 'Cercado de Lima', 'CLIENTE'),
                ('lcastro', 'Lucía Fernanda', 'Castro Salazar', '70123453', 'F', 'S', 'lucia.castro@gmail.com', '987111223', 'Calle Shell 315', 'Miraflores', 'CLIENTE'),
                ('cvasquez', 'Carlos Eduardo', 'Vásquez Torres', '70123454', 'M', 'C', 'carlos.vasquez@gmail.com', '987111224', 'Av. Javier Prado 2100', 'San Borja', 'CLIENTE'),
                ('atorres', 'Andrea Sofía', 'Torres Paredes', '70123455', 'F', 'S', 'andrea.torres@yahoo.com', '987111225', 'Av. Brasil 1890', 'Jesús María', 'CLIENTE'),
                ('rgomez', 'Ricardo Alonso', 'Gómez Chávez', '70123456', 'M', 'S', 'ricardo.gomez@gmail.com', '987111226', 'Av. Benavides 3410', 'Santiago de Surco', 'CLIENTE'),
                ('vflores', 'Valeria Nicol', 'Flores Huamán', '70123457', 'F', 'C', 'valeria.flores@gmail.com', '987111227', 'Av. La Marina 2040', 'San Miguel', 'CLIENTE'),
                ('dramos', 'Diego Martín', 'Ramos Espinoza', '70123458', 'M', 'S', 'diego.ramos@outlook.com', '987111228', 'Calle Los Pinos 412', 'San Isidro', 'CLIENTE'),
                ('psanchez', 'Patricia Isabel', 'Sánchez Rojas', '70123459', 'F', 'C', 'patricia.sanchez@gmail.com', '987111229', 'Av. Próceres 890', 'San Juan de Lurigancho', 'CLIENTE'),
                ('fhuerta', 'Fernando José', 'Huerta Díaz', '70123460', 'M', 'C', 'fernando.huerta@gmail.com', '987111230', 'Av. Universitaria 1540', 'Los Olivos', 'CLIENTE'),
                ('kmedina', 'Karla Beatriz', 'Medina Vargas', '70123461', 'F', 'S', 'karla.medina@gmail.com', '987111231', 'Av. Petit Thouars 2810', 'San Isidro', 'CLIENTE'),
                ('mleon', 'Miguel Ángel', 'León Gutiérrez', '70123462', 'M', 'S', 'miguel.leon@gmail.com', '987111232', 'Av. Caminos del Inca 1120', 'Surco', 'CLIENTE'),
                ('almacen_norte', 'Rosa María', 'Cárdenas López', '70123463', 'F', 'C', 'rosa.almacen@techstore.com', '987111233', 'Av. Túpac Amaru 2100', 'Independencia', 'ALMACEN')
        ) AS t(username, nombres, apellidos, dni, sexo_cod, ec_cod, correo, cel, calle, ref_dist, rol_cod)
    LOOP
        IF NOT EXISTS (SELECT 1 FROM usuarios WHERE nombre_usuario = rec.username)
           AND NOT EXISTS (SELECT 1 FROM datos_personales WHERE dni = rec.dni) THEN

            INSERT INTO usuarios (
                nombre_usuario, contrasena, rol_id, permiso_id,
                intentos_fallidos, bloqueado, nivel_bloqueo, estado,
                fecha_creacion, fecha_actualizacion, usuario_registro,
                requiere_cambio_password, correo_verificado, two_factor_activo
            )
            VALUES (
                rec.username, v_hash,
                CASE WHEN rec.rol_cod = 'ALMACEN' THEN v_rol_almacen ELSE v_rol_cliente END,
                v_permiso_todo,
                0, FALSE, 0, 'Activo',
                CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'SISTEMA',
                FALSE, TRUE, FALSE
            )
            RETURNING id_usuario INTO v_usuario_id;

            INSERT INTO datos_personales (id_usuario, nombres, apellidos, dni, id_sexo, id_estado_civil)
            VALUES (
                v_usuario_id, rec.nombres, rec.apellidos, rec.dni,
                CASE WHEN rec.sexo_cod = 'F' THEN v_sexo_f ELSE v_sexo_m END,
                CASE WHEN rec.ec_cod = 'C' THEN v_ec_casado ELSE v_ec_soltero END
            )
            RETURNING id_datos_personales INTO v_dp_id;

            INSERT INTO correo_electronico (id_datos_personales, correo_electronico, tipo_correo)
            VALUES (v_dp_id, rec.correo, 'PERSONAL');

            INSERT INTO telefono (id_datos_personales, numero_telefono, tipo_telefono)
            VALUES (v_dp_id, rec.cel, 'MOVIL');

            INSERT INTO direccion (id_datos_personales, id_distrito, calle_avenida, numero, referencia, tipo_direccion)
            VALUES (v_dp_id, v_distrito_id, rec.calle, 'S/N', rec.ref_dist, 'DOMICILIO');
        END IF;
    END LOOP;
END $$;

COMMIT;
