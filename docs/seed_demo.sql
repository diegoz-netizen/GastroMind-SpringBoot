-- ============================================================
-- GASTROMIND — Datos semilla de DEMO (HU-02 Login, HU-05 Insumos, HU-06 Carta y recetas,
-- datos de prueba por rol y de HU-07, y del Sprint 3: mesas, proveedores, compras con
-- vencimiento, pedidos, mermas y el kardex de cada insumo). Es la semilla de los tres
-- programas: Spring y Django leen esta misma base, y la app Kotlin la ve a traves de sus APIs.
-- Ejecutar DESPUES de script_database.sql (los roles ya existen ahi,
-- por eso NO se reinsertan; se referencian por nombre).
--
-- Credenciales demo (solo entorno local/demo):
--   admin.central@gastromind.demo  /  Demo2026!
--   admin.norte@gastromind.demo    /  Demo2026!
--   mozo.central@gastromind.demo, cocina.central@gastromind.demo,
--   almacen.central@gastromind.demo, mozo.norte@gastromind.demo,
--   cocina.norte@gastromind.demo   /  Demo2026!  (uno por rol)
--   mozo.inactivo@gastromind.demo  /  Demo2026!  (INACTIVO: el login lo rechaza)
--   PIN de la app (HU-27): 1234 para mozo, cocina y almacen de las dos sedes
--   Personal del seed (misma clave y PIN): lucia.ramos, carlos.huaman, rosa.quispe (mozos),
--   jorge.mendoza, ana.torres (cocina), miguel.salazar (almacén) de Central; patricia.vega (mozo),
--   sofia.herrera (cocina), luis.paredes (almacén) de Norte, más andrea.flores, renzo.gutierrez,
--   milagros.ccori (mozos) y julio.navarro (cocina) de Norte (02/12); diana.chavez queda INACTIVA. Todos @gastromind.demo
--   Restaurantes del seed (28/11): Sede Central (criollo), Sede Norte (cevichería), Pollería La Brasa,
--   Chifa Dragón Dorado y Parrillas El Carbón. En los 3 últimos (<cod> = brasa, chifa, parrilla):
--   admin.<cod>, mozo1..8.<cod>, cocina1..4.<cod> y almacen1..2.<cod> @gastromind.demo (misma clave y PIN)
-- Hash BCrypt (cost 10) generado con BCryptPasswordEncoder de Spring Security.
--
-- Regla del equipo: todo dato de demo, test o Postman va en este archivo,
-- nunca cargado a mano (si no, una BD creada desde el repo queda incompleta).
-- ============================================================

BEGIN;

WITH r1 AS (
    INSERT INTO restaurante (nombre) VALUES ('GastroMind Demo - Sede Central') RETURNING id
), r2 AS (
    INSERT INTO restaurante (nombre) VALUES ('GastroMind Demo - Sede Norte') RETURNING id
)
INSERT INTO empleado (restaurante_id, rol_id, nombre_completo, correo, password_hash, estado)
SELECT r1.id, (SELECT id FROM rol WHERE nombre = 'ADMINISTRADOR'),
       'Administrador Sede Central', 'admin.central@gastromind.demo',
       '$2a$10$cahPqSeDX3.MH6ROtNPAc.rFurkPmsdPwS1wnxF94RZIrb/F5inba', 'ACTIVO'
FROM r1
UNION ALL
SELECT r2.id, (SELECT id FROM rol WHERE nombre = 'ADMINISTRADOR'),
       'Administrador Sede Norte', 'admin.norte@gastromind.demo',
       '$2a$10$cahPqSeDX3.MH6ROtNPAc.rFurkPmsdPwS1wnxF94RZIrb/F5inba', 'ACTIVO'
FROM r2;

-- HU-05: insumos de la demo. Se buscan los restaurantes por nombre (los id
-- dependen del orden de carga) y se insertan en orden fijo. Tomate (Central) y Pescado (Norte) quedan
-- bajo su stock minimo a proposito: muestran la alerta "Bajo minimo".
INSERT INTO ingrediente (restaurante_id, nombre, unidad_medida, stock_actual, stock_minimo, costo_unitario, tipo_control)
SELECT r.id, v.nombre, v.unidad, v.stock, v.minimo, v.costo, 'RECETA'
FROM (VALUES
    (1, 'GastroMind Demo - Sede Central', 'Aceite vegetal', 'l',  6.00,  4.00,  9.90),
    (2, 'GastroMind Demo - Sede Central', 'Pollo',          'kg', 12.00, 8.00,  11.50),
    (3, 'GastroMind Demo - Sede Central', 'Arroz',          'kg', 25.00, 10.00, 3.80),
    (4, 'GastroMind Demo - Sede Central', 'Tomate',         'kg', 2.00,  5.00,  4.50),
    (5, 'GastroMind Demo - Sede Norte',   'Limón',          'kg', 8.00,  3.00,  4.20),
    (6, 'GastroMind Demo - Sede Norte',   'Pescado',        'kg', 3.00,  5.00,  18.00)
) AS v(orden, restaurante, nombre, unidad, stock, minimo, costo)
JOIN restaurante r ON r.nombre = v.restaurante
ORDER BY v.orden;   -- mismo orden (y mismos id en una BD nueva) que la demo

-- HU-06: insumos que usan las recetas de la demo (se agregan despues de los 6 de HU-05,
-- asi esos conservan sus id: la coleccion de Postman y los tests los buscan por nombre).
INSERT INTO ingrediente (restaurante_id, nombre, unidad_medida, stock_actual, stock_minimo, costo_unitario, tipo_control)
SELECT r.id, v.nombre, v.unidad, v.stock, v.minimo, v.costo, 'RECETA'
FROM (VALUES
    (7,  'GastroMind Demo - Sede Central', 'Cebolla roja',  'kg', 10.00, 3.00, 3.20),
    (8,  'GastroMind Demo - Sede Central', 'Papa amarilla', 'kg', 30.00, 8.00, 2.80),
    (9,  'GastroMind Demo - Sede Central', 'Ají amarillo',  'kg', 2.00,  1.00, 12.00),
    (10, 'GastroMind Demo - Sede Central', 'Lomo de res',   'kg', 8.00,  3.00, 38.00),
    (11, 'GastroMind Demo - Sede Norte',   'Cebolla roja',  'kg', 6.00,  2.00, 3.20),
    (12, 'GastroMind Demo - Sede Norte',   'Ají limo',      'kg', 1.00,  0.50, 14.00),
    (13, 'GastroMind Demo - Sede Norte',   'Camote',        'kg', 15.00, 5.00, 2.50)
) AS v(orden, restaurante, nombre, unidad, stock, minimo, costo)
JOIN restaurante r ON r.nombre = v.restaurante
ORDER BY v.orden;

-- HU-06: carta de la demo (categorias y platillos por sede). La chicha no lleva receta.
INSERT INTO categoria (restaurante_id, nombre)
SELECT r.id, v.nombre
FROM (VALUES
    (1, 'GastroMind Demo - Sede Central', 'Fondos'),
    (2, 'GastroMind Demo - Sede Central', 'Bebidas'),
    (3, 'GastroMind Demo - Sede Norte',   'Entradas'),
    (4, 'GastroMind Demo - Sede Norte',   'Bebidas')
) AS v(orden, restaurante, nombre)
JOIN restaurante r ON r.nombre = v.restaurante
ORDER BY v.orden;

INSERT INTO producto (categoria_id, nombre, precio, requiere_receta)
SELECT c.id, v.nombre, v.precio, v.requiere_receta
FROM (VALUES
    (1, 'GastroMind Demo - Sede Central', 'Fondos',   'Arroz con pollo',       22.00, TRUE),
    (2, 'GastroMind Demo - Sede Central', 'Fondos',   'Lomo saltado',          32.00, TRUE),
    (3, 'GastroMind Demo - Sede Central', 'Bebidas',  'Chicha morada (jarra)', 12.00, FALSE),
    (4, 'GastroMind Demo - Sede Norte',   'Entradas', 'Ceviche de pescado',    35.00, TRUE),
    (5, 'GastroMind Demo - Sede Norte',   'Bebidas',  'Limonada',              8.00,  TRUE)
) AS v(orden, restaurante, categoria, nombre, precio, requiere_receta)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN categoria c ON c.restaurante_id = r.id AND c.nombre = v.categoria
ORDER BY v.orden;

-- HU-06: recetas (BOM). Cantidad por porcion, en la unidad del insumo (kg o l).
INSERT INTO receta_detalle (producto_id, ingrediente_id, cantidad_requerida)
SELECT p.id, i.id, v.cantidad
FROM (VALUES
    ('GastroMind Demo - Sede Central', 'Arroz con pollo',    'Arroz',          0.200),
    ('GastroMind Demo - Sede Central', 'Arroz con pollo',    'Pollo',          0.250),
    ('GastroMind Demo - Sede Central', 'Arroz con pollo',    'Aceite vegetal', 0.020),
    ('GastroMind Demo - Sede Central', 'Arroz con pollo',    'Ají amarillo',   0.030),
    ('GastroMind Demo - Sede Central', 'Arroz con pollo',    'Cebolla roja',   0.050),
    ('GastroMind Demo - Sede Central', 'Lomo saltado',       'Lomo de res',    0.200),
    ('GastroMind Demo - Sede Central', 'Lomo saltado',       'Tomate',         0.100),
    ('GastroMind Demo - Sede Central', 'Lomo saltado',       'Cebolla roja',   0.080),
    ('GastroMind Demo - Sede Central', 'Lomo saltado',       'Papa amarilla',  0.250),
    ('GastroMind Demo - Sede Central', 'Lomo saltado',       'Aceite vegetal', 0.030),
    ('GastroMind Demo - Sede Central', 'Lomo saltado',       'Arroz',          0.150),
    ('GastroMind Demo - Sede Norte',   'Ceviche de pescado', 'Pescado',        0.250),
    ('GastroMind Demo - Sede Norte',   'Ceviche de pescado', 'Limón',          0.150),
    ('GastroMind Demo - Sede Norte',   'Ceviche de pescado', 'Cebolla roja',   0.080),
    ('GastroMind Demo - Sede Norte',   'Ceviche de pescado', 'Ají limo',       0.010),
    ('GastroMind Demo - Sede Norte',   'Ceviche de pescado', 'Camote',         0.150),
    ('GastroMind Demo - Sede Norte',   'Limonada',           'Limón',          0.100)
) AS v(restaurante, producto, insumo, cantidad)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN categoria c ON c.restaurante_id = r.id
JOIN producto p ON p.categoria_id = c.id AND p.nombre = v.producto
JOIN ingrediente i ON i.restaurante_id = r.id AND i.nombre = v.insumo;

-- Datos de prueba (21/10): un empleado por rol y un INACTIVO, mas casos de HU-07.
-- Este bloque se puede correr solo sobre una BD que ya tiene la demo de arriba:
-- cada INSERT revisa que el dato no exista (se buscan por nombre o correo).

-- Empleados por rol: permisos de cada pantalla (el cocinero consulta la carta pero no la
-- edita, el almacenero registra insumos, el mozo de otra sede no ve lo de Central).
INSERT INTO empleado (restaurante_id, rol_id, nombre_completo, correo, password_hash, estado)
SELECT r.id, (SELECT id FROM rol WHERE nombre = v.rol), v.nombre, v.correo,
       '$2a$10$cahPqSeDX3.MH6ROtNPAc.rFurkPmsdPwS1wnxF94RZIrb/F5inba', v.estado
FROM (VALUES
    (1, 'GastroMind Demo - Sede Central', 'MOZO',       'Mozo Sede Central',       'mozo.central@gastromind.demo',    'ACTIVO'),
    (2, 'GastroMind Demo - Sede Central', 'COCINERO',   'Cocinero Sede Central',   'cocina.central@gastromind.demo',  'ACTIVO'),
    (3, 'GastroMind Demo - Sede Central', 'ALMACENERO', 'Almacenero Sede Central', 'almacen.central@gastromind.demo', 'ACTIVO'),
    (4, 'GastroMind Demo - Sede Central', 'MOZO',       'Mozo Inactivo',           'mozo.inactivo@gastromind.demo',   'INACTIVO'),
    (5, 'GastroMind Demo - Sede Norte',   'MOZO',       'Mozo Sede Norte',         'mozo.norte@gastromind.demo',      'ACTIVO'),
    (6, 'GastroMind Demo - Sede Norte',   'COCINERO',   'Cocinero Sede Norte',     'cocina.norte@gastromind.demo',    'ACTIVO')
) AS v(orden, restaurante, rol, nombre, correo, estado)
JOIN restaurante r ON r.nombre = v.restaurante
WHERE NOT EXISTS (SELECT 1 FROM empleado e WHERE e.correo = v.correo)
ORDER BY v.orden;

-- HU-27 (28/10): PIN 1234 de los empleados de la app, con hash BCrypt (cost 10). Solo si no tienen uno.
UPDATE empleado SET pin_acceso = '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46'
WHERE pin_acceso IS NULL
  AND correo IN ('mozo.central@gastromind.demo', 'cocina.central@gastromind.demo', 'almacen.central@gastromind.demo',
                 'mozo.inactivo@gastromind.demo', 'mozo.norte@gastromind.demo', 'cocina.norte@gastromind.demo');

-- HU-07: categoria Postres (el seed le pone platillos; la categoría vacía de HU-07 es "Promociones").
INSERT INTO categoria (restaurante_id, nombre)
SELECT r.id, 'Postres'
FROM restaurante r
WHERE r.nombre = 'GastroMind Demo - Sede Central'
  AND NOT EXISTS (SELECT 1 FROM categoria c WHERE c.restaurante_id = r.id AND c.nombre = 'Postres');

-- HU-07: platillo INACTIVO con su receta (no sale en ?estado=ACTIVO, pero conserva la receta).
INSERT INTO producto (categoria_id, nombre, precio, requiere_receta, estado)
SELECT c.id, 'Ají de gallina', 26.00, TRUE, 'INACTIVO'
FROM categoria c
JOIN restaurante r ON r.id = c.restaurante_id
WHERE r.nombre = 'GastroMind Demo - Sede Central' AND c.nombre = 'Fondos'
  AND NOT EXISTS (SELECT 1 FROM producto p WHERE p.categoria_id = c.id AND p.nombre = 'Ají de gallina');

INSERT INTO receta_detalle (producto_id, ingrediente_id, cantidad_requerida)
SELECT p.id, i.id, v.cantidad
FROM (VALUES
    ('Pollo',         0.200),
    ('Ají amarillo',  0.040),
    ('Papa amarilla', 0.200),
    ('Arroz',         0.150)
) AS v(insumo, cantidad)
JOIN restaurante r ON r.nombre = 'GastroMind Demo - Sede Central'
JOIN categoria c ON c.restaurante_id = r.id
JOIN producto p ON p.categoria_id = c.id AND p.nombre = 'Ají de gallina'
JOIN ingrediente i ON i.restaurante_id = r.id AND i.nombre = v.insumo
WHERE NOT EXISTS (SELECT 1 FROM receta_detalle d WHERE d.producto_id = p.id AND d.ingrediente_id = i.id);

-- ============================================================
-- Sprint 3 (28/10): datos para pedidos, compras, mermas, alertas y kardex
-- (HU-09 a HU-17). Igual que el bloque del 21/10: se puede correr sobre una BD
-- que ya tiene la demo de arriba, y cada INSERT revisa que el dato no exista.
-- El stock_actual de los insumos NO cambia: el kardex se arma hacia atrás, con un
-- saldo inicial (AJUSTE) que hace que la suma de los movimientos dé el stock actual.
-- ============================================================

-- HU-09 / HU-26: mesas del salón, con su capacidad y zona. La 3 de Central queda OCUPADA con un pedido en cocina.
INSERT INTO mesa (restaurante_id, numero, estado, capacidad, zona)
SELECT r.id, v.numero, v.estado, v.capacidad, v.zona
FROM (VALUES
    ('GastroMind Demo - Sede Central', 1, 'LIBRE',   2, 'Salón'),
    ('GastroMind Demo - Sede Central', 2, 'LIBRE',   4, 'Salón'),
    ('GastroMind Demo - Sede Central', 3, 'OCUPADA', 4, 'Salón'),
    ('GastroMind Demo - Sede Central', 4, 'LIBRE',   4, 'Salón'),
    ('GastroMind Demo - Sede Central', 5, 'LIBRE',   6, 'Salón'),
    ('GastroMind Demo - Sede Central', 6, 'LIBRE',   4, 'Terraza'),
    ('GastroMind Demo - Sede Central', 7, 'LIBRE',   4, 'Terraza'),
    ('GastroMind Demo - Sede Central', 8, 'LIBRE',   8, 'Terraza'),
    ('GastroMind Demo - Sede Norte',   1, 'LIBRE',   2, 'Salón'),
    ('GastroMind Demo - Sede Norte',   2, 'LIBRE',   4, 'Salón'),
    ('GastroMind Demo - Sede Norte',   3, 'LIBRE',   4, 'Salón'),
    ('GastroMind Demo - Sede Norte',   4, 'LIBRE',   6, 'Salón'),
    ('GastroMind Demo - Sede Norte',   5, 'LIBRE',   4, 'Barra')
) AS v(restaurante, numero, estado, capacidad, zona)
JOIN restaurante r ON r.nombre = v.restaurante
WHERE NOT EXISTS (SELECT 1 FROM mesa m WHERE m.restaurante_id = r.id AND m.numero = v.numero)
ORDER BY r.id, v.numero;

-- HU-14 / HU-22: proveedores de cada sede (datos inventados, dominio .demo).
INSERT INTO proveedor (restaurante_id, nombre, contacto)
SELECT r.id, v.nombre, v.contacto
FROM (VALUES
    (1, 'GastroMind Demo - Sede Central', 'Avícola Santa Rosa',            'ventas@avicolasantarosa.demo · 987 654 321'),
    (2, 'GastroMind Demo - Sede Central', 'Mercado Mayorista - Puesto 14', 'Sr. Quispe · 912 345 678'),
    (3, 'GastroMind Demo - Sede Central', 'Carnes del Valle',              'pedidos@carnesdelvalle.demo'),
    (4, 'GastroMind Demo - Sede Norte',   'Pescados del Litoral',          'Sra. Huamán · 955 111 222'),
    (5, 'GastroMind Demo - Sede Norte',   'Frutas y Cítricos del Norte',   'ventas@citricosnorte.demo')
) AS v(orden, restaurante, nombre, contacto)
JOIN restaurante r ON r.nombre = v.restaurante
WHERE NOT EXISTS (SELECT 1 FROM proveedor p WHERE p.restaurante_id = r.id AND p.nombre = v.nombre)
ORDER BY v.orden;

-- HU-22: precio, tiempo de entrega y flete de cada proveedor por insumo.
-- El Pollo de la Sede Central tiene dos proveedores (CA-22): con 10 kg sale más barato Avícola
-- (S/ 112,00 contra S/ 117,00) y con 20 kg el Mercado (S/ 222,00 contra S/ 224,00), por el flete.
INSERT INTO proveedor_insumo (proveedor_id, ingrediente_id, precio_unitario, tiempo_entrega_dias, flete)
SELECT p.id, i.id, v.precio, v.dias, v.flete
FROM (VALUES
    ('GastroMind Demo - Sede Central', 'Avícola Santa Rosa',            'Pollo',          11.20, 1,  0.00),
    ('GastroMind Demo - Sede Central', 'Mercado Mayorista - Puesto 14', 'Pollo',          10.50, 2, 12.00),
    ('GastroMind Demo - Sede Central', 'Mercado Mayorista - Puesto 14', 'Tomate',          4.30, 1,  0.00),
    ('GastroMind Demo - Sede Central', 'Mercado Mayorista - Puesto 14', 'Cebolla roja',    3.00, 1,  0.00),
    ('GastroMind Demo - Sede Central', 'Mercado Mayorista - Puesto 14', 'Papa amarilla',   2.60, 1,  0.00),
    ('GastroMind Demo - Sede Central', 'Mercado Mayorista - Puesto 14', 'Arroz',           3.70, 2,  0.00),
    ('GastroMind Demo - Sede Central', 'Mercado Mayorista - Puesto 14', 'Ají amarillo',   11.50, 1,  0.00),
    ('GastroMind Demo - Sede Central', 'Carnes del Valle',              'Lomo de res',    37.50, 2,  5.00),
    ('GastroMind Demo - Sede Norte',   'Pescados del Litoral',          'Pescado',        17.50, 0,  0.00),
    ('GastroMind Demo - Sede Norte',   'Frutas y Cítricos del Norte',   'Limón',           4.00, 1,  0.00),
    ('GastroMind Demo - Sede Norte',   'Frutas y Cítricos del Norte',   'Camote',          2.40, 1,  0.00)
) AS v(restaurante, proveedor, insumo, precio, dias, flete)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN proveedor p ON p.restaurante_id = r.id AND p.nombre = v.proveedor
JOIN ingrediente i ON i.restaurante_id = r.id AND i.nombre = v.insumo
WHERE NOT EXISTS (SELECT 1 FROM proveedor_insumo x WHERE x.proveedor_id = p.id AND x.ingrediente_id = i.id);

-- HU-14 / HU-16: compras recibidas. El vencimiento es relativo a HOY, así la alerta siempre
-- tiene algo que mostrar: Pollo vence en 2 días, Pescado mañana y el Tomate ya venció
-- (sale mientras quede stock). Lomo (10 días) y Limón (6) no alertan; el Arroz no vence.
INSERT INTO registro_ingreso_proveedor
    (empleado_id, proveedor_id, ingrediente_id, lote, fecha_vencimiento, cantidad_recibida, costo_total, fecha_registro)
SELECT e.id, p.id, i.id, v.lote, CURRENT_DATE + v.vence_en_dias, v.cantidad, v.costo, NOW() - v.hace
FROM (VALUES
    ('GastroMind Demo - Sede Central', 'almacen.central@gastromind.demo', 'Avícola Santa Rosa',            'Pollo',       'AV-2610',   2,    10.000, 112.00, INTERVAL '2 days'),
    ('GastroMind Demo - Sede Central', 'almacen.central@gastromind.demo', 'Carnes del Valle',              'Lomo de res', 'CV-2510',   10,    5.000, 187.50, INTERVAL '3 days'),
    ('GastroMind Demo - Sede Central', 'almacen.central@gastromind.demo', 'Mercado Mayorista - Puesto 14', 'Tomate',      'MM-2410',   -1,    1.500,   6.45, INTERVAL '4 days'),
    ('GastroMind Demo - Sede Central', 'almacen.central@gastromind.demo', 'Mercado Mayorista - Puesto 14', 'Arroz',       'MM-2510-A', NULL, 20.000,  74.00, INTERVAL '3 days'),
    ('GastroMind Demo - Sede Norte',   'admin.norte@gastromind.demo',     'Pescados del Litoral',          'Pescado',     'PL-2710',   1,     2.500,  43.75, INTERVAL '1 day'),
    ('GastroMind Demo - Sede Norte',   'admin.norte@gastromind.demo',     'Frutas y Cítricos del Norte',   'Limón',       'FC-2610',   6,     5.000,  20.00, INTERVAL '2 days')
) AS v(restaurante, correo, proveedor, insumo, lote, vence_en_dias, cantidad, costo, hace)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN empleado e ON e.correo = v.correo
JOIN proveedor p ON p.restaurante_id = r.id AND p.nombre = v.proveedor
JOIN ingrediente i ON i.restaurante_id = r.id AND i.nombre = v.insumo
WHERE NOT EXISTS (SELECT 1 FROM registro_ingreso_proveedor x WHERE x.ingrediente_id = i.id AND x.lote = v.lote);

-- HU-09 a HU-13: pedidos. Mesa 1 de Central y mesa 2 de Norte, ya cerrados (sus platillos
-- servidos descuentan stock); mesa 3 de Central, en cocina (sirve para el KDS de la HU-10).
INSERT INTO pedido (mesa_id, empleado_id, estado, fecha_registro)
SELECT m.id, e.id, v.estado, NOW() - v.hace
FROM (VALUES
    ('GastroMind Demo - Sede Central', 1, 'mozo.central@gastromind.demo', 'CERRADO',        INTERVAL '1 day'),
    ('GastroMind Demo - Sede Central', 3, 'mozo.central@gastromind.demo', 'EN_PREPARACION', INTERVAL '15 minutes'),
    ('GastroMind Demo - Sede Norte',   2, 'mozo.norte@gastromind.demo',   'CERRADO',        INTERVAL '22 hours')
) AS v(restaurante, mesa, correo, estado, hace)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN mesa m ON m.restaurante_id = r.id AND m.numero = v.mesa
JOIN empleado e ON e.correo = v.correo
WHERE NOT EXISTS (SELECT 1 FROM pedido p WHERE p.mesa_id = m.id);

INSERT INTO pedido_detalle (pedido_id, producto_id, cantidad, estado)
SELECT p.id, pr.id, v.cantidad, v.estado
FROM (VALUES
    ('GastroMind Demo - Sede Central', 1, 'Lomo saltado',          2, 'SERVIDO'),
    ('GastroMind Demo - Sede Central', 1, 'Arroz con pollo',       1, 'SERVIDO'),
    ('GastroMind Demo - Sede Central', 1, 'Chicha morada (jarra)', 1, 'SERVIDO'),
    ('GastroMind Demo - Sede Central', 3, 'Lomo saltado',          1, 'EN_PREPARACION'),
    ('GastroMind Demo - Sede Central', 3, 'Arroz con pollo',       1, 'PENDIENTE'),
    ('GastroMind Demo - Sede Norte',   2, 'Ceviche de pescado',    2, 'SERVIDO'),
    ('GastroMind Demo - Sede Norte',   2, 'Limonada',              2, 'SERVIDO')
) AS v(restaurante, mesa, producto, cantidad, estado)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN mesa m ON m.restaurante_id = r.id AND m.numero = v.mesa
JOIN pedido p ON p.mesa_id = m.id
JOIN categoria c ON c.restaurante_id = r.id
JOIN producto pr ON pr.categoria_id = c.id AND pr.nombre = v.producto
WHERE NOT EXISTS (SELECT 1 FROM pedido_detalle d WHERE d.pedido_id = p.id AND d.producto_id = pr.id);

-- ============================================================
-- Seed (27/11), carta y personal: una carta completa (entradas, fondos, bebidas y postres),
-- más insumos, más personal por rol y más proveedores, para que la web, los reportes y la app
-- se vean como un restaurante real. Va ANTES de la historia de pedidos, que ya usa estos platillos.
-- Los datos de arriba no cambian (la demo de Spring sigue con pollo 12 kg y arroz 25 kg).
-- Se puede correr de nuevo: cada INSERT revisa que el dato no exista.
-- ============================================================

-- Insumos nuevos. "Lavavajilla" es de control LIBRE (dotación semanal, no va en recetas).
INSERT INTO ingrediente (restaurante_id, nombre, unidad_medida, stock_actual, stock_minimo, costo_unitario,
                         tipo_control, dotacion_cantidad, dotacion_periodo)
SELECT r.id, v.nombre, v.unidad, v.stock, v.minimo, v.costo, v.control, v.dotacion, v.periodo
FROM (VALUES
    (1,  'GastroMind Demo - Sede Central', 'Limón',            'kg',       6.000,  3.000,  4.20, 'RECETA', NULL::NUMERIC, NULL),
    (2,  'GastroMind Demo - Sede Central', 'Pescado',          'kg',       4.500,  3.000, 18.00, 'RECETA', NULL, NULL),
    (3,  'GastroMind Demo - Sede Central', 'Culantro',         'kg',       0.800,  0.300,  8.00, 'RECETA', NULL, NULL),
    (4,  'GastroMind Demo - Sede Central', 'Camote',           'kg',       8.000,  3.000,  2.50, 'RECETA', NULL, NULL),
    (5,  'GastroMind Demo - Sede Central', 'Choclo',           'unidades', 18.000, 10.000, 1.50, 'RECETA', NULL, NULL),
    (6,  'GastroMind Demo - Sede Central', 'Queso fresco',     'kg',       2.500,  1.000, 22.00, 'RECETA', NULL, NULL),
    (7,  'GastroMind Demo - Sede Central', 'Leche evaporada',  'l',        6.000,  2.000,  6.50, 'RECETA', NULL, NULL),
    (8,  'GastroMind Demo - Sede Central', 'Huevo',            'unidades', 45.000, 30.000, 0.50, 'RECETA', NULL, NULL),
    (9,  'GastroMind Demo - Sede Central', 'Fideos',           'kg',       7.000,  3.000,  5.50, 'RECETA', NULL, NULL),
    (10, 'GastroMind Demo - Sede Central', 'Espinaca',         'kg',       1.200,  1.000,  6.00, 'RECETA', NULL, NULL),
    (11, 'GastroMind Demo - Sede Central', 'Maíz morado',      'kg',       4.000,  2.000,  7.00, 'RECETA', NULL, NULL),
    (12, 'GastroMind Demo - Sede Central', 'Azúcar',           'kg',       9.000,  4.000,  4.00, 'RECETA', NULL, NULL),
    (13, 'GastroMind Demo - Sede Central', 'Canela',           'kg',       0.400,  0.200, 30.00, 'RECETA', NULL, NULL),
    (14, 'GastroMind Demo - Sede Central', 'Leche condensada', 'kg',       0.800,  1.000, 12.00, 'RECETA', NULL, NULL),
    (15, 'GastroMind Demo - Sede Central', 'Lavavajilla',      'l',        3.000,  2.000,  9.00, 'LIBRE',  2.000, 'SEMANAL'),
    (16, 'GastroMind Demo - Sede Norte',   'Tomate',           'kg',       5.000,  2.000,  4.50, 'RECETA', NULL, NULL),
    (17, 'GastroMind Demo - Sede Norte',   'Arroz',            'kg',      15.000,  5.000,  3.80, 'RECETA', NULL, NULL),
    (18, 'GastroMind Demo - Sede Norte',   'Aceite vegetal',   'l',        4.000,  2.000,  9.90, 'RECETA', NULL, NULL),
    (19, 'GastroMind Demo - Sede Norte',   'Yuca',             'kg',       6.000,  3.000,  2.80, 'RECETA', NULL, NULL)
) AS v(orden, restaurante, nombre, unidad, stock, minimo, costo, control, dotacion, periodo)
JOIN restaurante r ON r.nombre = v.restaurante
WHERE NOT EXISTS (SELECT 1 FROM ingrediente i WHERE i.restaurante_id = r.id AND i.nombre = v.nombre)
ORDER BY v.orden;

-- Categorías nuevas. "Postres" (de arriba) deja de estar vacía; el caso de HU-07 (borrar una
-- categoría vacía da 204) pasa a "Promociones".
INSERT INTO categoria (restaurante_id, nombre)
SELECT r.id, v.nombre
FROM (VALUES
    (1, 'GastroMind Demo - Sede Central', 'Entradas'),
    (2, 'GastroMind Demo - Sede Central', 'Promociones'),
    (3, 'GastroMind Demo - Sede Norte',   'Fondos')
) AS v(orden, restaurante, nombre)
JOIN restaurante r ON r.nombre = v.restaurante
WHERE NOT EXISTS (SELECT 1 FROM categoria c WHERE c.restaurante_id = r.id AND c.nombre = v.nombre)
ORDER BY v.orden;

-- Platillos nuevos. Las gaseosas y el agua se venden tal cual: no llevan receta.
INSERT INTO producto (categoria_id, nombre, precio, requiere_receta)
SELECT c.id, v.nombre, v.precio, v.receta
FROM (VALUES
    (1,  'GastroMind Demo - Sede Central', 'Entradas', 'Papa a la huancaína',         18.00, TRUE),
    (2,  'GastroMind Demo - Sede Central', 'Entradas', 'Causa limeña de pollo',       20.00, TRUE),
    (3,  'GastroMind Demo - Sede Central', 'Entradas', 'Ceviche clásico',             34.00, TRUE),
    (4,  'GastroMind Demo - Sede Central', 'Fondos',   'Tallarines verdes con pollo', 28.00, TRUE),
    (5,  'GastroMind Demo - Sede Central', 'Fondos',   'Pollo a la plancha',          24.00, TRUE),
    (6,  'GastroMind Demo - Sede Central', 'Fondos',   'Chaufa de pollo',             24.00, TRUE),
    (7,  'GastroMind Demo - Sede Central', 'Bebidas',  'Limonada (jarra)',            14.00, TRUE),
    (8,  'GastroMind Demo - Sede Central', 'Bebidas',  'Inca Kola 500 ml',             6.00, FALSE),
    (9,  'GastroMind Demo - Sede Central', 'Bebidas',  'Agua mineral',                 4.00, FALSE),
    (10, 'GastroMind Demo - Sede Central', 'Postres',  'Mazamorra morada',             9.00, TRUE),
    (11, 'GastroMind Demo - Sede Central', 'Postres',  'Arroz con leche',              9.00, TRUE),
    (12, 'GastroMind Demo - Sede Central', 'Postres',  'Suspiro limeño',              12.00, TRUE),
    (13, 'GastroMind Demo - Sede Norte',   'Entradas', 'Leche de tigre',              18.00, TRUE),
    (14, 'GastroMind Demo - Sede Norte',   'Fondos',   'Sudado de pescado',           32.00, TRUE),
    (15, 'GastroMind Demo - Sede Norte',   'Fondos',   'Chicharrón de pescado',       30.00, TRUE),
    (16, 'GastroMind Demo - Sede Norte',   'Bebidas',  'Chicha morada (jarra)',       12.00, FALSE)
) AS v(orden, restaurante, categoria, nombre, precio, receta)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN categoria c ON c.restaurante_id = r.id AND c.nombre = v.categoria
WHERE NOT EXISTS (SELECT 1 FROM producto p JOIN categoria x ON x.id = p.categoria_id
                  WHERE x.restaurante_id = r.id AND p.nombre = v.nombre)
ORDER BY v.orden;

-- Recetas de los platillos nuevos (cantidad por porción, en la unidad del insumo).
INSERT INTO receta_detalle (producto_id, ingrediente_id, cantidad_requerida)
SELECT p.id, i.id, v.cantidad
FROM (VALUES
    ('GastroMind Demo - Sede Central', 'Papa a la huancaína',         'Papa amarilla',    0.250),
    ('GastroMind Demo - Sede Central', 'Papa a la huancaína',         'Queso fresco',     0.060),
    ('GastroMind Demo - Sede Central', 'Papa a la huancaína',         'Leche evaporada',  0.050),
    ('GastroMind Demo - Sede Central', 'Papa a la huancaína',         'Ají amarillo',     0.020),
    ('GastroMind Demo - Sede Central', 'Papa a la huancaína',         'Huevo',            1.000),
    ('GastroMind Demo - Sede Central', 'Causa limeña de pollo',       'Papa amarilla',    0.200),
    ('GastroMind Demo - Sede Central', 'Causa limeña de pollo',       'Pollo',            0.080),
    ('GastroMind Demo - Sede Central', 'Causa limeña de pollo',       'Limón',            0.020),
    ('GastroMind Demo - Sede Central', 'Causa limeña de pollo',       'Ají amarillo',     0.015),
    ('GastroMind Demo - Sede Central', 'Causa limeña de pollo',       'Aceite vegetal',   0.010),
    ('GastroMind Demo - Sede Central', 'Ceviche clásico',             'Pescado',          0.220),
    ('GastroMind Demo - Sede Central', 'Ceviche clásico',             'Limón',            0.150),
    ('GastroMind Demo - Sede Central', 'Ceviche clásico',             'Cebolla roja',     0.080),
    ('GastroMind Demo - Sede Central', 'Ceviche clásico',             'Culantro',         0.005),
    ('GastroMind Demo - Sede Central', 'Ceviche clásico',             'Camote',           0.120),
    ('GastroMind Demo - Sede Central', 'Ceviche clásico',             'Choclo',           0.500),
    ('GastroMind Demo - Sede Central', 'Tallarines verdes con pollo', 'Fideos',           0.180),
    ('GastroMind Demo - Sede Central', 'Tallarines verdes con pollo', 'Espinaca',         0.080),
    ('GastroMind Demo - Sede Central', 'Tallarines verdes con pollo', 'Queso fresco',     0.040),
    ('GastroMind Demo - Sede Central', 'Tallarines verdes con pollo', 'Leche evaporada',  0.050),
    ('GastroMind Demo - Sede Central', 'Tallarines verdes con pollo', 'Pollo',            0.200),
    ('GastroMind Demo - Sede Central', 'Pollo a la plancha',          'Pollo',            0.250),
    ('GastroMind Demo - Sede Central', 'Pollo a la plancha',          'Papa amarilla',    0.200),
    ('GastroMind Demo - Sede Central', 'Pollo a la plancha',          'Tomate',           0.050),
    ('GastroMind Demo - Sede Central', 'Pollo a la plancha',          'Aceite vegetal',   0.020),
    ('GastroMind Demo - Sede Central', 'Chaufa de pollo',             'Arroz',            0.200),
    ('GastroMind Demo - Sede Central', 'Chaufa de pollo',             'Pollo',            0.150),
    ('GastroMind Demo - Sede Central', 'Chaufa de pollo',             'Huevo',            1.000),
    ('GastroMind Demo - Sede Central', 'Chaufa de pollo',             'Cebolla roja',     0.030),
    ('GastroMind Demo - Sede Central', 'Chaufa de pollo',             'Aceite vegetal',   0.020),
    ('GastroMind Demo - Sede Central', 'Limonada (jarra)',            'Limón',            0.200),
    ('GastroMind Demo - Sede Central', 'Limonada (jarra)',            'Azúcar',           0.100),
    ('GastroMind Demo - Sede Central', 'Mazamorra morada',            'Maíz morado',      0.080),
    ('GastroMind Demo - Sede Central', 'Mazamorra morada',            'Azúcar',           0.050),
    ('GastroMind Demo - Sede Central', 'Mazamorra morada',            'Canela',           0.002),
    ('GastroMind Demo - Sede Central', 'Arroz con leche',             'Arroz',            0.050),
    ('GastroMind Demo - Sede Central', 'Arroz con leche',             'Leche evaporada',  0.100),
    ('GastroMind Demo - Sede Central', 'Arroz con leche',             'Azúcar',           0.040),
    ('GastroMind Demo - Sede Central', 'Arroz con leche',             'Canela',           0.002),
    ('GastroMind Demo - Sede Central', 'Suspiro limeño',              'Leche condensada', 0.120),
    ('GastroMind Demo - Sede Central', 'Suspiro limeño',              'Leche evaporada',  0.080),
    ('GastroMind Demo - Sede Central', 'Suspiro limeño',              'Huevo',            2.000),
    ('GastroMind Demo - Sede Central', 'Suspiro limeño',              'Azúcar',           0.030),
    ('GastroMind Demo - Sede Norte',   'Leche de tigre',              'Pescado',          0.100),
    ('GastroMind Demo - Sede Norte',   'Leche de tigre',              'Limón',            0.100),
    ('GastroMind Demo - Sede Norte',   'Leche de tigre',              'Cebolla roja',     0.040),
    ('GastroMind Demo - Sede Norte',   'Leche de tigre',              'Ají limo',         0.005),
    ('GastroMind Demo - Sede Norte',   'Sudado de pescado',           'Pescado',          0.250),
    ('GastroMind Demo - Sede Norte',   'Sudado de pescado',           'Tomate',           0.100),
    ('GastroMind Demo - Sede Norte',   'Sudado de pescado',           'Cebolla roja',     0.080),
    ('GastroMind Demo - Sede Norte',   'Sudado de pescado',           'Ají limo',         0.005),
    ('GastroMind Demo - Sede Norte',   'Sudado de pescado',           'Arroz',            0.150),
    ('GastroMind Demo - Sede Norte',   'Chicharrón de pescado',       'Pescado',          0.220),
    ('GastroMind Demo - Sede Norte',   'Chicharrón de pescado',       'Aceite vegetal',   0.050),
    ('GastroMind Demo - Sede Norte',   'Chicharrón de pescado',       'Yuca',             0.200),
    ('GastroMind Demo - Sede Norte',   'Chicharrón de pescado',       'Limón',            0.030)
) AS v(restaurante, producto, insumo, cantidad)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN categoria c ON c.restaurante_id = r.id
JOIN producto p ON p.categoria_id = c.id AND p.nombre = v.producto
JOIN ingrediente i ON i.restaurante_id = r.id AND i.nombre = v.insumo
WHERE NOT EXISTS (SELECT 1 FROM receta_detalle d WHERE d.producto_id = p.id AND d.ingrediente_id = i.id);

-- Más personal: varios mozos y cocineros por sede, como en un turno real. Misma clave y PIN que arriba.
INSERT INTO empleado (restaurante_id, rol_id, nombre_completo, correo, password_hash, pin_acceso, estado, fecha_registro)
SELECT r.id, (SELECT id FROM rol WHERE nombre = v.rol), v.nombre, v.correo,
       '$2a$10$cahPqSeDX3.MH6ROtNPAc.rFurkPmsdPwS1wnxF94RZIrb/F5inba',
       '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', v.estado, NOW() - v.hace
FROM (VALUES
    (1,  'GastroMind Demo - Sede Central', 'MOZO',       'Lucía Ramos Flores',     'lucia.ramos@gastromind.demo',     'ACTIVO',   INTERVAL '70 days'),
    (2,  'GastroMind Demo - Sede Central', 'MOZO',       'Carlos Huamán Rojas',    'carlos.huaman@gastromind.demo',   'ACTIVO',   INTERVAL '64 days'),
    (3,  'GastroMind Demo - Sede Central', 'MOZO',       'Rosa Quispe Mamani',     'rosa.quispe@gastromind.demo',     'ACTIVO',   INTERVAL '40 days'),
    (4,  'GastroMind Demo - Sede Central', 'COCINERO',   'Jorge Mendoza Silva',    'jorge.mendoza@gastromind.demo',   'ACTIVO',   INTERVAL '75 days'),
    (5,  'GastroMind Demo - Sede Central', 'COCINERO',   'Ana Torres Castillo',    'ana.torres@gastromind.demo',      'ACTIVO',   INTERVAL '52 days'),
    (6,  'GastroMind Demo - Sede Central', 'ALMACENERO', 'Miguel Salazar Ríos',    'miguel.salazar@gastromind.demo',  'ACTIVO',   INTERVAL '60 days'),
    (7,  'GastroMind Demo - Sede Central', 'MOZO',       'Diana Chávez Paredes',   'diana.chavez@gastromind.demo',    'INACTIVO', INTERVAL '90 days'),
    (8,  'GastroMind Demo - Sede Norte',   'MOZO',       'Patricia Vega Luna',     'patricia.vega@gastromind.demo',   'ACTIVO',   INTERVAL '45 days'),
    (9,  'GastroMind Demo - Sede Norte',   'ALMACENERO', 'Luis Paredes Navarro',   'luis.paredes@gastromind.demo',    'ACTIVO',   INTERVAL '45 days'),
    (10, 'GastroMind Demo - Sede Norte',   'COCINERO',   'Sofía Herrera Campos',   'sofia.herrera@gastromind.demo',   'ACTIVO',   INTERVAL '30 days')
) AS v(orden, restaurante, rol, nombre, correo, estado, hace)
JOIN restaurante r ON r.nombre = v.restaurante
WHERE NOT EXISTS (SELECT 1 FROM empleado e WHERE e.correo = v.correo)
ORDER BY v.orden;

-- Proveedores nuevos y sus precios (datos inventados, dominio .demo).
INSERT INTO proveedor (restaurante_id, nombre, contacto)
SELECT r.id, v.nombre, v.contacto
FROM (VALUES
    (1, 'GastroMind Demo - Sede Central', 'Terminal Pesquero - Puesto 8', 'Sr. Chumpitaz · 944 210 330'),
    (2, 'GastroMind Demo - Sede Central', 'Lácteos La Campiña',           'pedidos@lacampina.demo'),
    (3, 'GastroMind Demo - Sede Central', 'Abarrotes Don Lucho',          'ventas@donlucho.demo · 01 555 0102'),
    (4, 'GastroMind Demo - Sede Norte',   'Mercado Modelo - Puesto 3',    'Sra. Pérez · 966 400 812')
) AS v(orden, restaurante, nombre, contacto)
JOIN restaurante r ON r.nombre = v.restaurante
WHERE NOT EXISTS (SELECT 1 FROM proveedor p WHERE p.restaurante_id = r.id AND p.nombre = v.nombre)
ORDER BY v.orden;

INSERT INTO proveedor_insumo (proveedor_id, ingrediente_id, precio_unitario, tiempo_entrega_dias, flete)
SELECT p.id, i.id, v.precio, v.dias, v.flete
FROM (VALUES
    ('GastroMind Demo - Sede Central', 'Terminal Pesquero - Puesto 8',  'Pescado',          17.80, 0, 0.00),
    ('GastroMind Demo - Sede Central', 'Mercado Mayorista - Puesto 14', 'Limón',             4.00, 1, 0.00),
    ('GastroMind Demo - Sede Central', 'Mercado Mayorista - Puesto 14', 'Camote',            2.40, 1, 0.00),
    ('GastroMind Demo - Sede Central', 'Mercado Mayorista - Puesto 14', 'Choclo',            1.40, 1, 0.00),
    ('GastroMind Demo - Sede Central', 'Mercado Mayorista - Puesto 14', 'Culantro',          7.50, 1, 0.00),
    ('GastroMind Demo - Sede Central', 'Mercado Mayorista - Puesto 14', 'Espinaca',          5.80, 1, 0.00),
    ('GastroMind Demo - Sede Central', 'Lácteos La Campiña',            'Queso fresco',     21.50, 2, 6.00),
    ('GastroMind Demo - Sede Central', 'Lácteos La Campiña',            'Leche evaporada',   6.30, 2, 6.00),
    ('GastroMind Demo - Sede Central', 'Lácteos La Campiña',            'Leche condensada', 11.80, 2, 6.00),
    ('GastroMind Demo - Sede Central', 'Abarrotes Don Lucho',           'Huevo',             0.48, 1, 0.00),
    ('GastroMind Demo - Sede Central', 'Abarrotes Don Lucho',           'Fideos',            5.30, 1, 0.00),
    ('GastroMind Demo - Sede Central', 'Abarrotes Don Lucho',           'Azúcar',            3.90, 1, 0.00),
    ('GastroMind Demo - Sede Central', 'Abarrotes Don Lucho',           'Maíz morado',       6.80, 1, 0.00),
    ('GastroMind Demo - Sede Central', 'Abarrotes Don Lucho',           'Canela',           29.00, 1, 0.00),
    ('GastroMind Demo - Sede Central', 'Abarrotes Don Lucho',           'Arroz',             3.85, 1, 0.00),
    ('GastroMind Demo - Sede Central', 'Abarrotes Don Lucho',           'Aceite vegetal',    9.60, 1, 0.00),
    ('GastroMind Demo - Sede Central', 'Abarrotes Don Lucho',           'Lavavajilla',       8.50, 1, 0.00),
    ('GastroMind Demo - Sede Norte',   'Mercado Modelo - Puesto 3',     'Tomate',            4.40, 1, 0.00),
    ('GastroMind Demo - Sede Norte',   'Mercado Modelo - Puesto 3',     'Yuca',              2.60, 1, 0.00),
    ('GastroMind Demo - Sede Norte',   'Mercado Modelo - Puesto 3',     'Arroz',             3.75, 1, 0.00),
    ('GastroMind Demo - Sede Norte',   'Mercado Modelo - Puesto 3',     'Aceite vegetal',    9.80, 1, 0.00),
    ('GastroMind Demo - Sede Norte',   'Mercado Modelo - Puesto 3',     'Cebolla roja',      3.10, 1, 0.00)
) AS v(restaurante, proveedor, insumo, precio, dias, flete)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN proveedor p ON p.restaurante_id = r.id AND p.nombre = v.proveedor
JOIN ingrediente i ON i.restaurante_id = r.id AND i.nombre = v.insumo
WHERE NOT EXISTS (SELECT 1 FROM proveedor_insumo x WHERE x.proveedor_id = p.id AND x.ingrediente_id = i.id);

-- Historia de 8 semanas (14/11, recorrido de la demo): pedidos ya cerrados de la Sede Central, de 1 a 56 días
-- atrás, para que el panel tenga periodo anterior, la sugerencia de compra (HU-21) tenga consumo que promediar y
-- el teórico contra real (HU-20) compare volúmenes reales. Son fijos (no aleatorios), así la demo sale igual
-- cada vez: 3 pedidos al día y uno más el viernes y el sábado, en las mesas 2, 4 a 8 (la 1 y la 3 son de arriba).
-- El kardex de abajo los convierte en CONSUMO como a cualquier platillo servido.
WITH central AS (
    -- Seed: los pedidos se reparten entre los mozos activos de la sede
    SELECT r.id AS restaurante_id,
           (SELECT array_agg(e.id ORDER BY e.id) FROM empleado e JOIN rol ro ON ro.id = e.rol_id
            WHERE e.restaurante_id = r.id AND ro.nombre = 'MOZO' AND e.estado = 'ACTIVO') AS mozos
    FROM restaurante r
    WHERE r.nombre = 'GastroMind Demo - Sede Central'
), turnos AS (
    SELECT d, t, (date_trunc('day', NOW()) - d * INTERVAL '1 day' + h * INTERVAL '1 hour') AS fecha
    FROM generate_series(1, 56) AS d
    CROSS JOIN (VALUES (1, 13), (2, 14), (3, 20), (4, 21)) AS turno(t, h)
    WHERE t < 4 OR EXTRACT(ISODOW FROM date_trunc('day', NOW()) - d * INTERVAL '1 day') IN (5, 6)
), nuevos AS (
    INSERT INTO pedido (mesa_id, empleado_id, estado, fecha_registro)
    SELECT m.id, c.mozos[1 + (tu.d + tu.t) % array_length(c.mozos, 1)], 'CERRADO', tu.fecha
    FROM turnos tu
    CROSS JOIN central c
    JOIN mesa m ON m.restaurante_id = c.restaurante_id
               AND m.numero = (ARRAY[2, 4, 5, 6, 7, 8])[1 + (tu.d + tu.t) % 6]
    WHERE NOT EXISTS (SELECT 1 FROM pedido p JOIN mesa x ON x.id = p.mesa_id
                      WHERE x.restaurante_id = c.restaurante_id AND p.fecha_registro < NOW() - INTERVAL '2 days')
    RETURNING id, fecha_registro
)
INSERT INTO pedido_detalle (pedido_id, producto_id, cantidad, estado)
SELECT n.id, pr.id, v.cantidad, 'SERVIDO'
FROM nuevos n
CROSS JOIN LATERAL (
    SELECT EXTRACT(DOY FROM n.fecha_registro)::INT + EXTRACT(HOUR FROM n.fecha_registro)::INT AS k
) s
CROSS JOIN LATERAL (VALUES
    ('Arroz con pollo',             1 + s.k % 2),
    ('Lomo saltado',                1 + (s.k / 2) % 2),
    ('Chicha morada (jarra)',       s.k % 3),
    -- Seed: el resto de la carta, en cantidades fijas que varían con el día y la hora
    ('Papa a la huancaína',         (s.k / 3) % 2),
    ('Causa limeña de pollo',       (s.k / 5) % 2),
    ('Ceviche clásico',             (s.k / 2 + 1) % 2),
    ('Tallarines verdes con pollo', (s.k / 7) % 2),
    ('Pollo a la plancha',          (s.k / 4) % 2),
    ('Chaufa de pollo',             (s.k / 6 + 1) % 2),
    ('Limonada (jarra)',            (s.k / 3 + 1) % 2),
    ('Inca Kola 500 ml',            s.k % 3 / 2 * 2),
    ('Agua mineral',                (s.k / 5 + 1) % 2),
    ('Mazamorra morada',            (s.k / 4 + 1) % 2),
    ('Arroz con leche',             (s.k / 9) % 2),
    ('Suspiro limeño',              (s.k / 8 + 1) % 2)
) AS v(producto, cantidad)
JOIN restaurante r ON r.nombre = 'GastroMind Demo - Sede Central'
JOIN categoria c ON c.restaurante_id = r.id
JOIN producto pr ON pr.categoria_id = c.id AND pr.nombre = v.producto
WHERE v.cantidad > 0;

-- HU-17: mermas con los motivos globales del script.
INSERT INTO registro_merma (empleado_id, ingrediente_id, cantidad, motivo_id, fecha_registro)
SELECT e.id, i.id, v.cantidad, mm.id, NOW() - v.hace
FROM (VALUES
    ('GastroMind Demo - Sede Central', 'almacen.central@gastromind.demo', 'Tomate',      0.500, 'VENCIDO',    INTERVAL '12 hours'),
    ('GastroMind Demo - Sede Central', 'cocina.central@gastromind.demo',  'Lomo de res', 0.300, 'MAL_MANEJO', INTERVAL '20 hours'),
    ('GastroMind Demo - Sede Norte',   'cocina.norte@gastromind.demo',    'Limón',       0.200, 'DERRAMADO',  INTERVAL '10 hours')
) AS v(restaurante, correo, insumo, cantidad, motivo, hace)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN empleado e ON e.correo = v.correo
JOIN ingrediente i ON i.restaurante_id = r.id AND i.nombre = v.insumo
JOIN motivo_merma mm ON mm.nombre = v.motivo AND mm.es_global
WHERE NOT EXISTS (SELECT 1 FROM registro_merma x WHERE x.ingrediente_id = i.id AND x.motivo_id = mm.id AND x.empleado_id = e.id);

-- ============================================================
-- Seed (27/11): historia de compras y mermas de 8 semanas y conteos físicos,
-- para que todos los reportes de los tres programas tengan datos reales sin cargar nada a mano:
--   * HU-14 / HU-15: el kardex muestra ingresos semanales, no solo un saldo inicial.
--   * HU-19: el % de merma por periodo, insumo y motivo compara semanas.
--   * HU-20 / HU-30: teórico contra real ya tiene un conteo físico (antes había que contarlo en el celular).
-- Las compras históricas no tienen vencimiento (ya se consumieron): así la alerta de vencimiento (HU-16)
-- sigue mostrando solo los lotes de arriba. El stock_actual no cambia: el kardex de abajo recalcula el
-- saldo inicial. Se puede correr de nuevo: cada INSERT revisa que el dato no exista.
-- ============================================================

-- HU-14: compras de las últimas 8 semanas en la Sede Central (una por semana y por insumo; el arroz cada 2).
INSERT INTO registro_ingreso_proveedor
    (empleado_id, proveedor_id, ingrediente_id, lote, fecha_vencimiento, cantidad_recibida, costo_total, fecha_registro)
SELECT e.id, p.id, i.id, 'H' || LPAD(s.semana::TEXT, 2, '0') || '-' || v.codigo, NULL,
       v.cantidad, ROUND(v.cantidad * v.precio, 2),
       date_trunc('day', NOW()) - make_interval(days => s.semana * 7 + v.dia) + TIME '08:30'
FROM (VALUES
    ('Avícola Santa Rosa',            'Pollo',         'AV', 14.000, 11.20, 0, 1),
    ('Mercado Mayorista - Puesto 14', 'Arroz',         'AR', 20.000,  3.70, 1, 2),
    ('Mercado Mayorista - Puesto 14', 'Tomate',        'TO',  3.000,  4.30, 1, 1),
    ('Carnes del Valle',              'Lomo de res',   'CV',  6.000, 37.50, 2, 1),
    ('Mercado Mayorista - Puesto 14', 'Papa amarilla', 'PA', 18.000,  2.60, 1, 1),
    ('Mercado Mayorista - Puesto 14', 'Cebolla roja',  'CE',  5.000,  3.00, 1, 1),
    ('Mercado Mayorista - Puesto 14', 'Ají amarillo',  'AJ',  1.000, 11.50, 3, 2)
) AS v(proveedor, insumo, codigo, cantidad, precio, dia, cada)
CROSS JOIN generate_series(1, 8) AS s(semana)
JOIN restaurante r ON r.nombre = 'GastroMind Demo - Sede Central'
JOIN empleado e ON e.correo = 'almacen.central@gastromind.demo'
JOIN proveedor p ON p.restaurante_id = r.id AND p.nombre = v.proveedor
JOIN ingrediente i ON i.restaurante_id = r.id AND i.nombre = v.insumo
WHERE s.semana % v.cada = 0
  AND NOT EXISTS (SELECT 1 FROM registro_ingreso_proveedor x
                  WHERE x.ingrediente_id = i.id AND x.lote = 'H' || LPAD(s.semana::TEXT, 2, '0') || '-' || v.codigo);

-- HU-17 / HU-19: mermas de las últimas 8 semanas en la Sede Central, con motivos variados.
INSERT INTO registro_merma (empleado_id, ingrediente_id, cantidad, motivo_id, fecha_registro)
SELECT e.id, i.id, v.cantidad, mm.id, date_trunc('day', NOW()) - make_interval(days => v.dias) + TIME '21:30'
FROM (VALUES
    ('almacen.central@gastromind.demo', 'Tomate',        0.400, 'VENCIDO',    52),
    ('cocina.central@gastromind.demo',  'Pollo',         0.250, 'QUEMADO',    47),
    ('cocina.central@gastromind.demo',  'Aceite vegetal',0.300, 'DERRAMADO',  41),
    ('almacen.central@gastromind.demo', 'Papa amarilla', 0.800, 'VENCIDO',    38),
    ('cocina.central@gastromind.demo',  'Lomo de res',   0.200, 'MAL_MANEJO', 33),
    ('cocina.central@gastromind.demo',  'Arroz',         0.500, 'QUEMADO',    27),
    ('almacen.central@gastromind.demo', 'Cebolla roja',  0.600, 'VENCIDO',    24),
    ('cocina.central@gastromind.demo',  'Pollo',         0.250, 'QUEMADO',    19),
    ('almacen.central@gastromind.demo', 'Tomate',        0.500, 'VENCIDO',    15),
    ('cocina.central@gastromind.demo',  'Aceite vegetal',0.200, 'DERRAMADO',  11),
    ('cocina.central@gastromind.demo',  'Lomo de res',   0.250, 'QUEMADO',     6),
    ('almacen.central@gastromind.demo', 'Papa amarilla', 0.600, 'VENCIDO',     3)
) AS v(correo, insumo, cantidad, motivo, dias)
JOIN restaurante r ON r.nombre = 'GastroMind Demo - Sede Central'
JOIN empleado e ON e.correo = v.correo
JOIN ingrediente i ON i.restaurante_id = r.id AND i.nombre = v.insumo
JOIN motivo_merma mm ON mm.nombre = v.motivo AND mm.es_global
WHERE NOT EXISTS (SELECT 1 FROM registro_merma x
                  WHERE x.ingrediente_id = i.id AND x.motivo_id = mm.id
                    AND x.fecha_registro::date = (date_trunc('day', NOW()) - make_interval(days => v.dias))::date);

-- HU-30: conteo físico de hoy en la Sede Central. El stock del sistema es el actual (el conteo no
-- mueve el stock); lo que falta se suma al consumo real en teórico contra real (HU-20).
INSERT INTO conteo_ciclico (empleado_id, ingrediente_id, cantidad_fisica_contada, stock_sistema, fecha_registro)
SELECT e.id, i.id, i.stock_actual - v.faltante, i.stock_actual, NOW() - INTERVAL '10 minutes'
FROM (VALUES
    ('Arroz',       1.000),   -- faltó 1 kg: se resalta en teórico contra real
    ('Tomate',      0.300),   -- faltaron 300 g
    ('Pollo',       0.000),   -- cuadra
    ('Lomo de res', 0.000)    -- cuadra
) AS v(insumo, faltante)
JOIN restaurante r ON r.nombre = 'GastroMind Demo - Sede Central'
JOIN empleado e ON e.correo = 'almacen.central@gastromind.demo'
JOIN ingrediente i ON i.restaurante_id = r.id AND i.nombre = v.insumo
WHERE NOT EXISTS (SELECT 1 FROM conteo_ciclico x WHERE x.ingrediente_id = i.id);

-- ============================================================
-- Seed (27/11), operación del día: pedidos abiertos en varias mesas para la app
-- (mozo y cocina), historia de la Sede Norte, compras con lote, mermas y conteos de los
-- insumos nuevos. Se puede correr de nuevo: cada INSERT revisa que el dato no exista.
-- ============================================================

-- Historia de la Sede Norte: 4 semanas, 2 pedidos al día, en las mesas 1, 3, 4 y 5.
WITH norte AS (
    SELECT r.id AS restaurante_id,
           (SELECT array_agg(e.id ORDER BY e.id) FROM empleado e JOIN rol ro ON ro.id = e.rol_id
            WHERE e.restaurante_id = r.id AND ro.nombre = 'MOZO' AND e.estado = 'ACTIVO') AS mozos
    FROM restaurante r WHERE r.nombre = 'GastroMind Demo - Sede Norte'
), turnos AS (
    SELECT d, t, (date_trunc('day', NOW()) - d * INTERVAL '1 day' + h * INTERVAL '1 hour') AS fecha
    FROM generate_series(2, 29) AS d
    CROSS JOIN (VALUES (1, 13), (2, 20)) AS turno(t, h)
), nuevos AS (
    INSERT INTO pedido (mesa_id, empleado_id, estado, fecha_registro)
    SELECT m.id, n.mozos[1 + (tu.d + tu.t) % array_length(n.mozos, 1)], 'CERRADO', tu.fecha
    FROM turnos tu
    CROSS JOIN norte n
    JOIN mesa m ON m.restaurante_id = n.restaurante_id AND m.numero = (ARRAY[1, 3, 4, 5])[1 + (tu.d + tu.t) % 4]
    WHERE NOT EXISTS (SELECT 1 FROM pedido p JOIN mesa x ON x.id = p.mesa_id
                      WHERE x.restaurante_id = n.restaurante_id AND p.fecha_registro < NOW() - INTERVAL '2 days')
    RETURNING id, fecha_registro
)
INSERT INTO pedido_detalle (pedido_id, producto_id, cantidad, estado)
SELECT n.id, pr.id, v.cantidad, 'SERVIDO'
FROM nuevos n
CROSS JOIN LATERAL (
    SELECT EXTRACT(DOY FROM n.fecha_registro)::INT + EXTRACT(HOUR FROM n.fecha_registro)::INT AS k
) s
CROSS JOIN LATERAL (VALUES
    ('Ceviche de pescado',    1 + s.k % 2),
    ('Leche de tigre',        (s.k / 2) % 2),
    ('Sudado de pescado',     (s.k / 3) % 2),
    ('Chicharrón de pescado', (s.k + 1) % 2),
    ('Limonada',              1 + (s.k / 2) % 2),
    ('Chicha morada (jarra)', s.k % 3 / 2)
) AS v(producto, cantidad)
JOIN restaurante r ON r.nombre = 'GastroMind Demo - Sede Norte'
JOIN categoria c ON c.restaurante_id = r.id
JOIN producto pr ON pr.categoria_id = c.id AND pr.nombre = v.producto
WHERE v.cantidad > 0;

-- Pedidos abiertos de hoy, para que la app tenga movimiento: en el salón del mozo, en "En cocina" y en
-- la cocina (nueva, normal y demorada). La mesa 3 de Central ya tiene el suyo (arriba). Quedan libres
-- las mesas 1, 4 y 8 de Central (la demo de Spring toma la primera libre) y 2, 3 y 5 de Norte.
INSERT INTO pedido (mesa_id, empleado_id, estado, fecha_registro)
SELECT m.id, e.id, v.estado, NOW() - v.hace
FROM (VALUES
    ('GastroMind Demo - Sede Central', 2, 'lucia.ramos@gastromind.demo',   'EN_PREPARACION', INTERVAL '34 minutes'),
    ('GastroMind Demo - Sede Central', 5, 'carlos.huaman@gastromind.demo', 'ABIERTO',        INTERVAL '4 minutes'),
    ('GastroMind Demo - Sede Central', 6, 'mozo.central@gastromind.demo',  'EN_PREPARACION', INTERVAL '26 minutes'),
    ('GastroMind Demo - Sede Central', 7, 'rosa.quispe@gastromind.demo',   'SERVIDO',        INTERVAL '55 minutes'),
    ('GastroMind Demo - Sede Norte',   1, 'mozo.norte@gastromind.demo',    'EN_PREPARACION', INTERVAL '12 minutes'),
    ('GastroMind Demo - Sede Norte',   4, 'patricia.vega@gastromind.demo', 'ABIERTO',        INTERVAL '3 minutes')
) AS v(restaurante, mesa, correo, estado, hace)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN mesa m ON m.restaurante_id = r.id AND m.numero = v.mesa
JOIN empleado e ON e.correo = v.correo
WHERE NOT EXISTS (SELECT 1 FROM pedido p WHERE p.mesa_id = m.id AND p.estado <> 'CERRADO');

INSERT INTO pedido_detalle (pedido_id, producto_id, cantidad, estado)
SELECT p.id, pr.id, v.cantidad, v.estado
FROM (VALUES
    ('GastroMind Demo - Sede Central', 2, 'Ceviche clásico',             2, 'LISTO'),
    ('GastroMind Demo - Sede Central', 2, 'Chaufa de pollo',             1, 'EN_PREPARACION'),
    ('GastroMind Demo - Sede Central', 2, 'Limonada (jarra)',            1, 'SERVIDO'),
    ('GastroMind Demo - Sede Central', 5, 'Pollo a la plancha',          1, 'PENDIENTE'),
    ('GastroMind Demo - Sede Central', 5, 'Causa limeña de pollo',       2, 'PENDIENTE'),
    ('GastroMind Demo - Sede Central', 5, 'Agua mineral',                2, 'PENDIENTE'),
    ('GastroMind Demo - Sede Central', 6, 'Tallarines verdes con pollo', 2, 'EN_PREPARACION'),
    ('GastroMind Demo - Sede Central', 6, 'Papa a la huancaína',         2, 'LISTO'),
    ('GastroMind Demo - Sede Central', 6, 'Mazamorra morada',            2, 'PENDIENTE'),
    ('GastroMind Demo - Sede Central', 6, 'Inca Kola 500 ml',            2, 'SERVIDO'),
    ('GastroMind Demo - Sede Central', 7, 'Lomo saltado',                2, 'SERVIDO'),
    ('GastroMind Demo - Sede Central', 7, 'Arroz con leche',             2, 'SERVIDO'),
    ('GastroMind Demo - Sede Central', 7, 'Chicha morada (jarra)',       1, 'SERVIDO'),
    ('GastroMind Demo - Sede Norte',   1, 'Ceviche de pescado',          1, 'EN_PREPARACION'),
    ('GastroMind Demo - Sede Norte',   1, 'Leche de tigre',              1, 'LISTO'),
    ('GastroMind Demo - Sede Norte',   1, 'Limonada',                    2, 'SERVIDO'),
    ('GastroMind Demo - Sede Norte',   4, 'Sudado de pescado',           2, 'PENDIENTE'),
    ('GastroMind Demo - Sede Norte',   4, 'Chicha morada (jarra)',       1, 'PENDIENTE')
) AS v(restaurante, mesa, producto, cantidad, estado)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN mesa m ON m.restaurante_id = r.id AND m.numero = v.mesa
JOIN pedido p ON p.mesa_id = m.id AND p.estado <> 'CERRADO'
JOIN categoria c ON c.restaurante_id = r.id
JOIN producto pr ON pr.categoria_id = c.id AND pr.nombre = v.producto
WHERE NOT EXISTS (SELECT 1 FROM pedido_detalle d WHERE d.pedido_id = p.id AND d.producto_id = pr.id);

-- Las mesas con un pedido abierto quedan OCUPADAS (como las deja PedidoService).
UPDATE mesa m SET estado = 'OCUPADA'
WHERE m.estado = 'LIBRE'
  AND EXISTS (SELECT 1 FROM pedido p WHERE p.mesa_id = m.id AND p.estado <> 'CERRADO');

-- HU-14 / HU-16: compras semanales de los insumos nuevos (8 semanas) y lotes vigentes con vencimiento:
-- el queso fresco vence en 3 días (alerta) y la leche evaporada en 40 (no alerta).
INSERT INTO registro_ingreso_proveedor
    (empleado_id, proveedor_id, ingrediente_id, lote, fecha_vencimiento, cantidad_recibida, costo_total, fecha_registro)
SELECT e.id, p.id, i.id, 'H' || LPAD(s.semana::TEXT, 2, '0') || '-' || v.codigo, NULL,
       v.cantidad, ROUND(v.cantidad * v.precio, 2),
       date_trunc('day', NOW()) - make_interval(days => s.semana * 7 + v.dia) + TIME '09:00'
FROM (VALUES
    ('Terminal Pesquero - Puesto 8',  'Pescado',         'PE',  3.000, 17.80, 0, 'almacen.central@gastromind.demo'),
    ('Mercado Mayorista - Puesto 14', 'Limón',           'LI',  4.000,  4.00, 1, 'miguel.salazar@gastromind.demo'),
    ('Lácteos La Campiña',            'Queso fresco',    'QF',  1.000, 21.50, 2, 'almacen.central@gastromind.demo'),
    ('Lácteos La Campiña',            'Leche evaporada', 'LE',  2.000,  6.30, 2, 'miguel.salazar@gastromind.demo'),
    ('Abarrotes Don Lucho',           'Huevo',           'HU', 50.000,  0.48, 3, 'almacen.central@gastromind.demo'),
    ('Mercado Mayorista - Puesto 14', 'Choclo',          'CH',  7.000,  1.40, 1, 'miguel.salazar@gastromind.demo'),
    ('Abarrotes Don Lucho',           'Azúcar',          'AZ',  3.000,  3.90, 3, 'almacen.central@gastromind.demo'),
    ('Abarrotes Don Lucho',           'Aceite vegetal',  'AC',  2.500,  9.60, 3, 'almacen.central@gastromind.demo'),
    ('Mercado Mayorista - Puesto 14', 'Camote',          'CA',  2.000,  2.40, 1, 'miguel.salazar@gastromind.demo'),
    ('Abarrotes Don Lucho',           'Fideos',          'FI',  2.000,  5.30, 3, 'miguel.salazar@gastromind.demo')
) AS v(proveedor, insumo, codigo, cantidad, precio, dia, correo)
CROSS JOIN generate_series(1, 8) AS s(semana)
JOIN restaurante r ON r.nombre = 'GastroMind Demo - Sede Central'
JOIN empleado e ON e.correo = v.correo
JOIN proveedor p ON p.restaurante_id = r.id AND p.nombre = v.proveedor
JOIN ingrediente i ON i.restaurante_id = r.id AND i.nombre = v.insumo
WHERE NOT EXISTS (SELECT 1 FROM registro_ingreso_proveedor x
                  WHERE x.ingrediente_id = i.id AND x.lote = 'H' || LPAD(s.semana::TEXT, 2, '0') || '-' || v.codigo);

-- Compras semanales de la Sede Norte (4 semanas, las mismas de su historia de pedidos).
INSERT INTO registro_ingreso_proveedor
    (empleado_id, proveedor_id, ingrediente_id, lote, fecha_vencimiento, cantidad_recibida, costo_total, fecha_registro)
SELECT e.id, p.id, i.id, 'N' || LPAD(s.semana::TEXT, 2, '0') || '-' || v.codigo, NULL,
       v.cantidad, ROUND(v.cantidad * v.precio, 2),
       date_trunc('day', NOW()) - make_interval(days => s.semana * 7 + v.dia) + TIME '08:00'
FROM (VALUES
    ('Pescados del Litoral',        'Pescado', 'PE', 4.000, 17.50, 0),
    ('Frutas y Cítricos del Norte', 'Limón',   'LI', 4.000,  4.00, 1),
    ('Frutas y Cítricos del Norte', 'Camote',  'CA', 4.000,  2.40, 1),
    ('Mercado Modelo - Puesto 3',   'Arroz',   'AR', 4.000,  3.75, 2),
    ('Mercado Modelo - Puesto 3',   'Yuca',    'YU', 2.000,  2.60, 2)
) AS v(proveedor, insumo, codigo, cantidad, precio, dia)
CROSS JOIN generate_series(1, 4) AS s(semana)
JOIN restaurante r ON r.nombre = 'GastroMind Demo - Sede Norte'
JOIN empleado e ON e.correo = 'luis.paredes@gastromind.demo'
JOIN proveedor p ON p.restaurante_id = r.id AND p.nombre = v.proveedor
JOIN ingrediente i ON i.restaurante_id = r.id AND i.nombre = v.insumo
WHERE NOT EXISTS (SELECT 1 FROM registro_ingreso_proveedor x
                  WHERE x.ingrediente_id = i.id AND x.lote = 'N' || LPAD(s.semana::TEXT, 2, '0') || '-' || v.codigo);

INSERT INTO registro_ingreso_proveedor
    (empleado_id, proveedor_id, ingrediente_id, lote, fecha_vencimiento, cantidad_recibida, costo_total, fecha_registro)
SELECT e.id, p.id, i.id, v.lote, CURRENT_DATE + v.vence_en_dias, v.cantidad, v.costo, NOW() - v.hace
FROM (VALUES
    ('GastroMind Demo - Sede Central', 'miguel.salazar@gastromind.demo', 'Lácteos La Campiña',        'Queso fresco',    'LC-2711', 3,  1.500, 32.25, INTERVAL '1 day'),
    ('GastroMind Demo - Sede Central', 'miguel.salazar@gastromind.demo', 'Lácteos La Campiña',        'Leche evaporada', 'LC-2711-L', 40, 4.000, 25.20, INTERVAL '1 day'),
    ('GastroMind Demo - Sede Norte',   'luis.paredes@gastromind.demo',   'Mercado Modelo - Puesto 3', 'Tomate',          'MO-2611', 5,  3.000, 13.20, INTERVAL '2 days')
) AS v(restaurante, correo, proveedor, insumo, lote, vence_en_dias, cantidad, costo, hace)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN empleado e ON e.correo = v.correo
JOIN proveedor p ON p.restaurante_id = r.id AND p.nombre = v.proveedor
JOIN ingrediente i ON i.restaurante_id = r.id AND i.nombre = v.insumo
WHERE NOT EXISTS (SELECT 1 FROM registro_ingreso_proveedor x WHERE x.ingrediente_id = i.id AND x.lote = v.lote);

-- HU-17 / HU-19: mermas de los insumos nuevos y de la Sede Norte.
INSERT INTO registro_merma (empleado_id, ingrediente_id, cantidad, motivo_id, fecha_registro)
SELECT e.id, i.id, v.cantidad, mm.id, date_trunc('day', NOW()) - make_interval(days => v.dias) + TIME '22:00'
FROM (VALUES
    ('GastroMind Demo - Sede Central', 'jorge.mendoza@gastromind.demo',  'Pescado',         0.300, 'MAL_MANEJO', 44),
    ('GastroMind Demo - Sede Central', 'miguel.salazar@gastromind.demo', 'Queso fresco',    0.200, 'VENCIDO',    36),
    ('GastroMind Demo - Sede Central', 'ana.torres@gastromind.demo',     'Huevo',           4.000, 'DERRAMADO',  29),
    ('GastroMind Demo - Sede Central', 'miguel.salazar@gastromind.demo', 'Espinaca',        0.300, 'VENCIDO',    22),
    ('GastroMind Demo - Sede Central', 'jorge.mendoza@gastromind.demo',  'Leche evaporada', 0.400, 'DERRAMADO',  13),
    ('GastroMind Demo - Sede Central', 'ana.torres@gastromind.demo',     'Pescado',         0.250, 'QUEMADO',     8),
    ('GastroMind Demo - Sede Central', 'miguel.salazar@gastromind.demo', 'Limón',           0.500, 'VENCIDO',     2),
    ('GastroMind Demo - Sede Norte',   'sofia.herrera@gastromind.demo',  'Pescado',         0.300, 'MAL_MANEJO', 18),
    ('GastroMind Demo - Sede Norte',   'luis.paredes@gastromind.demo',   'Camote',          0.500, 'VENCIDO',     9),
    ('GastroMind Demo - Sede Norte',   'sofia.herrera@gastromind.demo',  'Aceite vegetal',  0.150, 'DERRAMADO',   4)
) AS v(restaurante, correo, insumo, cantidad, motivo, dias)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN empleado e ON e.correo = v.correo
JOIN ingrediente i ON i.restaurante_id = r.id AND i.nombre = v.insumo
JOIN motivo_merma mm ON mm.nombre = v.motivo AND mm.es_global
WHERE NOT EXISTS (SELECT 1 FROM registro_merma x
                  WHERE x.ingrediente_id = i.id AND x.motivo_id = mm.id
                    AND x.fecha_registro::date = (date_trunc('day', NOW()) - make_interval(days => v.dias))::date);

-- HU-30: más conteos físicos de hoy (el pescado y el queso cuadran; al limón le falta medio kilo).
INSERT INTO conteo_ciclico (empleado_id, ingrediente_id, cantidad_fisica_contada, stock_sistema, fecha_registro)
SELECT e.id, i.id, i.stock_actual - v.faltante, i.stock_actual, NOW() - INTERVAL '25 minutes'
FROM (VALUES
    ('Pescado',      0.000),
    ('Queso fresco', 0.000),
    ('Limón',        0.500)
) AS v(insumo, faltante)
JOIN restaurante r ON r.nombre = 'GastroMind Demo - Sede Central'
JOIN empleado e ON e.correo = 'miguel.salazar@gastromind.demo'
JOIN ingrediente i ON i.restaurante_id = r.id AND i.nombre = v.insumo
WHERE NOT EXISTS (SELECT 1 FROM conteo_ciclico x WHERE x.ingrediente_id = i.id);

-- ============================================================
-- Seed (28/11): tres restaurantes más, cada uno de un tipo, para mostrar GastroMind como sistema
-- multi-restaurante y para la prueba de carga por restaurantes: Pollería La Brasa, Chifa Dragón Dorado y
-- Parrillas El Carbón (Central es criollo y Norte, cevichería). Cada uno con 15 personas (1 admin,
-- 8 mozos, 4 cocineros, 2 almaceneros; misma clave y PIN de demo), 10 mesas, insumos, proveedores, carta
-- con recetas, 4 semanas de pedidos, compras y mermas, pedidos abiertos de hoy y un conteo físico.
-- Las compras semanales cubren ~80 % del consumo de las recetas: el kardex de abajo arma el saldo inicial.
-- Se puede correr de nuevo: cada INSERT revisa que el dato no exista.
-- ============================================================

INSERT INTO restaurante (nombre)
SELECT v.nombre FROM (VALUES
    (1, 'GastroMind Demo - Pollería La Brasa'),
    (2, 'GastroMind Demo - Chifa Dragón Dorado'),
    (3, 'GastroMind Demo - Parrillas El Carbón')
) AS v(orden, nombre)
WHERE NOT EXISTS (SELECT 1 FROM restaurante x WHERE x.nombre = v.nombre)
ORDER BY v.orden;

-- Personal: admin.<cod>, mozo1..8.<cod>, cocina1..4.<cod> y almacen1..2.<cod> @gastromind.demo
-- (<cod> = brasa, chifa o parrilla). Clave y PIN de la app: los mismos de demo de la cabecera.
INSERT INTO empleado (restaurante_id, rol_id, nombre_completo, correo, password_hash, pin_acceso, estado, fecha_registro)
SELECT r.id, (SELECT id FROM rol WHERE nombre = v.rol), v.nombre, v.correo, '$2a$10$cahPqSeDX3.MH6ROtNPAc.rFurkPmsdPwS1wnxF94RZIrb/F5inba', v.pin, 'ACTIVO', NOW() - v.hace
FROM (VALUES
    ('GastroMind Demo - Pollería La Brasa', 'ADMINISTRADOR', 'Gabriela Soto Meza', 'admin.brasa@gastromind.demo', NULL, INTERVAL '20 days'),
    ('GastroMind Demo - Pollería La Brasa', 'MOZO', 'Kevin Ramos Ccama', 'mozo1.brasa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '21 days'),
    ('GastroMind Demo - Pollería La Brasa', 'MOZO', 'Milagros Poma Quispe', 'mozo2.brasa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '22 days'),
    ('GastroMind Demo - Pollería La Brasa', 'MOZO', 'Renzo Alvarado Díaz', 'mozo3.brasa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '23 days'),
    ('GastroMind Demo - Pollería La Brasa', 'MOZO', 'Fiorella Cárdenas Ruiz', 'mozo4.brasa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '24 days'),
    ('GastroMind Demo - Pollería La Brasa', 'MOZO', 'Jhon Vílchez Torres', 'mozo5.brasa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '25 days'),
    ('GastroMind Demo - Pollería La Brasa', 'MOZO', 'Karina Espinoza Lazo', 'mozo6.brasa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '26 days'),
    ('GastroMind Demo - Pollería La Brasa', 'MOZO', 'Bruno Gamarra Ponce', 'mozo7.brasa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '27 days'),
    ('GastroMind Demo - Pollería La Brasa', 'MOZO', 'Yesenia Llanos Cruz', 'mozo8.brasa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '28 days'),
    ('GastroMind Demo - Pollería La Brasa', 'COCINERO', 'Hugo Benites Salas', 'cocina1.brasa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '29 days'),
    ('GastroMind Demo - Pollería La Brasa', 'COCINERO', 'Rocío Palomino Vera', 'cocina2.brasa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '30 days'),
    ('GastroMind Demo - Pollería La Brasa', 'COCINERO', 'Elmer Ccori Huanca', 'cocina3.brasa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '31 days'),
    ('GastroMind Demo - Pollería La Brasa', 'COCINERO', 'Daniela Ríos Ugarte', 'cocina4.brasa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '32 days'),
    ('GastroMind Demo - Pollería La Brasa', 'ALMACENERO', 'Raúl Chávez Tello', 'almacen1.brasa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '33 days'),
    ('GastroMind Demo - Pollería La Brasa', 'ALMACENERO', 'Nadia Ore Pinto', 'almacen2.brasa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '34 days'),
    ('GastroMind Demo - Chifa Dragón Dorado', 'ADMINISTRADOR', 'Wilmer Chang Loo', 'admin.chifa@gastromind.demo', NULL, INTERVAL '35 days'),
    ('GastroMind Demo - Chifa Dragón Dorado', 'MOZO', 'Lizbeth Wong Ruiz', 'mozo1.chifa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '36 days'),
    ('GastroMind Demo - Chifa Dragón Dorado', 'MOZO', 'Marco Tang Salazar', 'mozo2.chifa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '37 days'),
    ('GastroMind Demo - Chifa Dragón Dorado', 'MOZO', 'Carla Chumpitaz Lee', 'mozo3.chifa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '38 days'),
    ('GastroMind Demo - Chifa Dragón Dorado', 'MOZO', 'Diego Fung Ríos', 'mozo4.chifa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '39 days'),
    ('GastroMind Demo - Chifa Dragón Dorado', 'MOZO', 'Sheyla Ayala Chu', 'mozo5.chifa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '40 days'),
    ('GastroMind Demo - Chifa Dragón Dorado', 'MOZO', 'Iván Rojas Kong', 'mozo6.chifa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '41 days'),
    ('GastroMind Demo - Chifa Dragón Dorado', 'MOZO', 'Pamela Li Quispe', 'mozo7.chifa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '42 days'),
    ('GastroMind Demo - Chifa Dragón Dorado', 'MOZO', 'Óscar León Huamán', 'mozo8.chifa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '43 days'),
    ('GastroMind Demo - Chifa Dragón Dorado', 'COCINERO', 'Alberto Chong Paz', 'cocina1.chifa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '44 days'),
    ('GastroMind Demo - Chifa Dragón Dorado', 'COCINERO', 'Mei Ling Torres', 'cocina2.chifa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '45 days'),
    ('GastroMind Demo - Chifa Dragón Dorado', 'COCINERO', 'Javier Wu Castro', 'cocina3.chifa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '46 days'),
    ('GastroMind Demo - Chifa Dragón Dorado', 'COCINERO', 'Susana Lau Vargas', 'cocina4.chifa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '47 days'),
    ('GastroMind Demo - Chifa Dragón Dorado', 'ALMACENERO', 'Pedro Sam Arce', 'almacen1.chifa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '48 days'),
    ('GastroMind Demo - Chifa Dragón Dorado', 'ALMACENERO', 'Julia Kuong Ramos', 'almacen2.chifa@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '49 days'),
    ('GastroMind Demo - Parrillas El Carbón', 'ADMINISTRADOR', 'Ernesto Valdivia Prado', 'admin.parrilla@gastromind.demo', NULL, INTERVAL '50 days'),
    ('GastroMind Demo - Parrillas El Carbón', 'MOZO', 'Sandra Huertas Gil', 'mozo1.parrilla@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '51 days'),
    ('GastroMind Demo - Parrillas El Carbón', 'MOZO', 'Martín Aguirre Lino', 'mozo2.parrilla@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '52 days'),
    ('GastroMind Demo - Parrillas El Carbón', 'MOZO', 'Paola Zevallos Ñique', 'mozo3.parrilla@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '53 days'),
    ('GastroMind Demo - Parrillas El Carbón', 'MOZO', 'César Montoya Sáenz', 'mozo4.parrilla@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '54 days'),
    ('GastroMind Demo - Parrillas El Carbón', 'MOZO', 'Angie Cabrera Olivos', 'mozo5.parrilla@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '55 days'),
    ('GastroMind Demo - Parrillas El Carbón', 'MOZO', 'Luis Ángel Pari', 'mozo6.parrilla@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '56 days'),
    ('GastroMind Demo - Parrillas El Carbón', 'MOZO', 'Rosa Elena Tapia', 'mozo7.parrilla@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '57 days'),
    ('GastroMind Demo - Parrillas El Carbón', 'MOZO', 'Franco Ibáñez Mori', 'mozo8.parrilla@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '58 days'),
    ('GastroMind Demo - Parrillas El Carbón', 'COCINERO', 'Teodoro Quispe Arana', 'cocina1.parrilla@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '59 days'),
    ('GastroMind Demo - Parrillas El Carbón', 'COCINERO', 'Gladys Ninapaytán Rojas', 'cocina2.parrilla@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '20 days'),
    ('GastroMind Demo - Parrillas El Carbón', 'COCINERO', 'Víctor Saldaña Cruz', 'cocina3.parrilla@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '21 days'),
    ('GastroMind Demo - Parrillas El Carbón', 'COCINERO', 'Lourdes Ancco Mena', 'cocina4.parrilla@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '22 days'),
    ('GastroMind Demo - Parrillas El Carbón', 'ALMACENERO', 'Felipe Reátegui Paz', 'almacen1.parrilla@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '23 days'),
    ('GastroMind Demo - Parrillas El Carbón', 'ALMACENERO', 'Inés Cornejo Lara', 'almacen2.parrilla@gastromind.demo', '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', INTERVAL '24 days')
) AS v(restaurante, rol, nombre, correo, pin, hace)
JOIN restaurante r ON r.nombre = v.restaurante
WHERE NOT EXISTS (SELECT 1 FROM empleado e WHERE e.correo = v.correo);

INSERT INTO mesa (restaurante_id, numero, estado, capacidad, zona)
SELECT r.id, v.numero, 'LIBRE', v.capacidad, v.zona
FROM (VALUES
    ('GastroMind Demo - Pollería La Brasa', 1, 2, 'Salón'),
    ('GastroMind Demo - Pollería La Brasa', 2, 4, 'Salón'),
    ('GastroMind Demo - Pollería La Brasa', 3, 4, 'Salón'),
    ('GastroMind Demo - Pollería La Brasa', 4, 4, 'Salón'),
    ('GastroMind Demo - Pollería La Brasa', 5, 6, 'Salón'),
    ('GastroMind Demo - Pollería La Brasa', 6, 6, 'Salón'),
    ('GastroMind Demo - Pollería La Brasa', 7, 4, 'Terraza'),
    ('GastroMind Demo - Pollería La Brasa', 8, 4, 'Terraza'),
    ('GastroMind Demo - Pollería La Brasa', 9, 8, 'Terraza'),
    ('GastroMind Demo - Pollería La Brasa', 10, 2, 'Barra'),
    ('GastroMind Demo - Chifa Dragón Dorado', 1, 4, 'Salón'),
    ('GastroMind Demo - Chifa Dragón Dorado', 2, 4, 'Salón'),
    ('GastroMind Demo - Chifa Dragón Dorado', 3, 6, 'Salón'),
    ('GastroMind Demo - Chifa Dragón Dorado', 4, 6, 'Salón'),
    ('GastroMind Demo - Chifa Dragón Dorado', 5, 8, 'Salón'),
    ('GastroMind Demo - Chifa Dragón Dorado', 6, 10, 'Salón privado'),
    ('GastroMind Demo - Chifa Dragón Dorado', 7, 4, 'Salón'),
    ('GastroMind Demo - Chifa Dragón Dorado', 8, 2, 'Salón'),
    ('GastroMind Demo - Chifa Dragón Dorado', 9, 4, 'Segundo piso'),
    ('GastroMind Demo - Chifa Dragón Dorado', 10, 6, 'Segundo piso'),
    ('GastroMind Demo - Parrillas El Carbón', 1, 4, 'Salón'),
    ('GastroMind Demo - Parrillas El Carbón', 2, 4, 'Salón'),
    ('GastroMind Demo - Parrillas El Carbón', 3, 6, 'Salón'),
    ('GastroMind Demo - Parrillas El Carbón', 4, 6, 'Salón'),
    ('GastroMind Demo - Parrillas El Carbón', 5, 8, 'Salón'),
    ('GastroMind Demo - Parrillas El Carbón', 6, 4, 'Terraza'),
    ('GastroMind Demo - Parrillas El Carbón', 7, 4, 'Terraza'),
    ('GastroMind Demo - Parrillas El Carbón', 8, 6, 'Terraza'),
    ('GastroMind Demo - Parrillas El Carbón', 9, 10, 'Terraza'),
    ('GastroMind Demo - Parrillas El Carbón', 10, 2, 'Barra')
) AS v(restaurante, numero, capacidad, zona)
JOIN restaurante r ON r.nombre = v.restaurante
WHERE NOT EXISTS (SELECT 1 FROM mesa m WHERE m.restaurante_id = r.id AND m.numero = v.numero)
ORDER BY r.id, v.numero;

INSERT INTO ingrediente (restaurante_id, nombre, unidad_medida, stock_actual, stock_minimo, costo_unitario, tipo_control)
SELECT r.id, v.nombre, v.unidad, v.stock, v.minimo, v.costo, 'RECETA'
FROM (VALUES
    ('GastroMind Demo - Pollería La Brasa', 'Pollo', 'kg', 45.000, 20.000, 9.80),
    ('GastroMind Demo - Pollería La Brasa', 'Papa blanca', 'kg', 60.000, 25.000, 1.90),
    ('GastroMind Demo - Pollería La Brasa', 'Aceite vegetal', 'l', 18.000, 8.000, 9.90),
    ('GastroMind Demo - Pollería La Brasa', 'Lechuga', 'kg', 6.000, 3.000, 4.50),
    ('GastroMind Demo - Pollería La Brasa', 'Tomate', 'kg', 6.000, 3.000, 4.50),
    ('GastroMind Demo - Pollería La Brasa', 'Pepino', 'kg', 5.000, 2.000, 3.20),
    ('GastroMind Demo - Pollería La Brasa', 'Mollejas', 'kg', 6.000, 3.000, 12.00),
    ('GastroMind Demo - Pollería La Brasa', 'Carbón', 'kg', 80.000, 30.000, 2.20),
    ('GastroMind Demo - Pollería La Brasa', 'Ají amarillo', 'kg', 2.000, 1.000, 12.00),
    ('GastroMind Demo - Pollería La Brasa', 'Limón', 'kg', 6.000, 3.000, 4.20),
    ('GastroMind Demo - Pollería La Brasa', 'Maíz morado', 'kg', 5.000, 2.000, 7.00),
    ('GastroMind Demo - Pollería La Brasa', 'Azúcar', 'kg', 10.000, 4.000, 4.00),
    ('GastroMind Demo - Pollería La Brasa', 'Arroz', 'kg', 8.000, 3.000, 3.80),
    ('GastroMind Demo - Pollería La Brasa', 'Leche evaporada', 'l', 6.000, 2.000, 6.50),
    ('GastroMind Demo - Pollería La Brasa', 'Canela', 'kg', 0.400, 0.200, 30.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Arroz', 'kg', 40.000, 15.000, 3.80),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Pollo', 'kg', 25.000, 10.000, 11.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Cerdo', 'kg', 12.000, 5.000, 16.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Huevo', 'unidades', 120.000, 60.000, 0.50),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Cebolla china', 'kg', 4.000, 2.000, 6.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Sillao', 'l', 6.000, 2.000, 8.50),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Kion', 'kg', 2.000, 1.000, 9.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Fideos chinos', 'kg', 15.000, 6.000, 6.50),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Masa wantán', 'kg', 6.000, 3.000, 10.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Pimiento', 'kg', 4.000, 2.000, 6.50),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Aceite vegetal', 'l', 20.000, 8.000, 9.90),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Salsa de ostión', 'l', 3.000, 1.000, 22.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Piña', 'kg', 6.000, 3.000, 4.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Limón', 'kg', 5.000, 2.000, 4.20),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Azúcar', 'kg', 8.000, 3.000, 4.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Corazón de res', 'kg', 15.000, 6.000, 14.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Carne de res', 'kg', 20.000, 8.000, 32.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Chorizo parrillero', 'kg', 8.000, 3.000, 18.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Pollo', 'kg', 15.000, 6.000, 11.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Mondongo', 'kg', 8.000, 3.000, 9.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Papa amarilla', 'kg', 40.000, 15.000, 2.80),
    ('GastroMind Demo - Parrillas El Carbón', 'Choclo', 'unidades', 60.000, 25.000, 1.50),
    ('GastroMind Demo - Parrillas El Carbón', 'Ají panca', 'kg', 3.000, 1.000, 14.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Vinagre', 'l', 4.000, 2.000, 5.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Carbón', 'kg', 100.000, 40.000, 2.20),
    ('GastroMind Demo - Parrillas El Carbón', 'Queso fresco', 'kg', 5.000, 2.000, 22.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Lechuga', 'kg', 4.000, 2.000, 4.50),
    ('GastroMind Demo - Parrillas El Carbón', 'Camote', 'kg', 10.000, 4.000, 2.50),
    ('GastroMind Demo - Parrillas El Carbón', 'Harina', 'kg', 10.000, 4.000, 3.20),
    ('GastroMind Demo - Parrillas El Carbón', 'Chancaca', 'kg', 6.000, 2.000, 6.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Aceite vegetal', 'l', 15.000, 6.000, 9.90),
    ('GastroMind Demo - Parrillas El Carbón', 'Maíz morado', 'kg', 5.000, 2.000, 7.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Azúcar', 'kg', 8.000, 3.000, 4.00)
) AS v(restaurante, nombre, unidad, stock, minimo, costo)
JOIN restaurante r ON r.nombre = v.restaurante
WHERE NOT EXISTS (SELECT 1 FROM ingrediente i WHERE i.restaurante_id = r.id AND i.nombre = v.nombre);

INSERT INTO proveedor (restaurante_id, nombre, contacto)
SELECT r.id, v.nombre, v.contacto
FROM (VALUES
    ('GastroMind Demo - Pollería La Brasa', 'Avícola San Fernando - Distribuidor', 'ventas@avicola-sf.demo · 945 300 120'),
    ('GastroMind Demo - Pollería La Brasa', 'Mercado Mayorista - Puesto 22', 'Sr. Mamani · 931 555 019'),
    ('GastroMind Demo - Pollería La Brasa', 'Abarrotes y Carbón Don Pepe', 'pedidos@donpepe.demo'),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Importadora Oriental Lima', 'ventas@orientallima.demo · 01 555 0188'),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Avícola Santa Rosa - Sucursal Centro', 'ventas@avicolasantarosa.demo'),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Mercado Central - Puesto 40', 'Sra. Lau · 977 222 140'),
    ('GastroMind Demo - Parrillas El Carbón', 'Frigorífico Los Andes', 'pedidos@frigolosandes.demo · 01 555 0230'),
    ('GastroMind Demo - Parrillas El Carbón', 'Mercado Mayorista - Puesto 31', 'Sr. Condori · 958 120 774'),
    ('GastroMind Demo - Parrillas El Carbón', 'Carbones y Abarrotes El Fogón', 'ventas@elfogon.demo')
) AS v(restaurante, nombre, contacto)
JOIN restaurante r ON r.nombre = v.restaurante
WHERE NOT EXISTS (SELECT 1 FROM proveedor p WHERE p.restaurante_id = r.id AND p.nombre = v.nombre);

INSERT INTO proveedor_insumo (proveedor_id, ingrediente_id, precio_unitario, tiempo_entrega_dias, flete)
SELECT p.id, i.id, v.precio, v.dias, v.flete
FROM (VALUES
    ('GastroMind Demo - Pollería La Brasa', 'Avícola San Fernando - Distribuidor', 'Pollo', 9.51, 0, 5.00),
    ('GastroMind Demo - Pollería La Brasa', 'Avícola San Fernando - Distribuidor', 'Mollejas', 11.64, 0, 5.00),
    ('GastroMind Demo - Pollería La Brasa', 'Mercado Mayorista - Puesto 22', 'Papa blanca', 1.84, 1, 0.00),
    ('GastroMind Demo - Pollería La Brasa', 'Mercado Mayorista - Puesto 22', 'Lechuga', 4.37, 1, 0.00),
    ('GastroMind Demo - Pollería La Brasa', 'Mercado Mayorista - Puesto 22', 'Tomate', 4.37, 1, 0.00),
    ('GastroMind Demo - Pollería La Brasa', 'Mercado Mayorista - Puesto 22', 'Pepino', 3.10, 1, 0.00),
    ('GastroMind Demo - Pollería La Brasa', 'Mercado Mayorista - Puesto 22', 'Ají amarillo', 11.64, 1, 0.00),
    ('GastroMind Demo - Pollería La Brasa', 'Mercado Mayorista - Puesto 22', 'Limón', 4.07, 1, 0.00),
    ('GastroMind Demo - Pollería La Brasa', 'Mercado Mayorista - Puesto 22', 'Maíz morado', 6.79, 1, 0.00),
    ('GastroMind Demo - Pollería La Brasa', 'Abarrotes y Carbón Don Pepe', 'Aceite vegetal', 9.60, 2, 5.00),
    ('GastroMind Demo - Pollería La Brasa', 'Abarrotes y Carbón Don Pepe', 'Carbón', 2.13, 2, 5.00),
    ('GastroMind Demo - Pollería La Brasa', 'Abarrotes y Carbón Don Pepe', 'Azúcar', 3.88, 2, 5.00),
    ('GastroMind Demo - Pollería La Brasa', 'Abarrotes y Carbón Don Pepe', 'Arroz', 3.69, 2, 5.00),
    ('GastroMind Demo - Pollería La Brasa', 'Abarrotes y Carbón Don Pepe', 'Leche evaporada', 6.30, 2, 5.00),
    ('GastroMind Demo - Pollería La Brasa', 'Abarrotes y Carbón Don Pepe', 'Canela', 29.10, 2, 5.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Importadora Oriental Lima', 'Sillao', 8.24, 0, 5.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Importadora Oriental Lima', 'Salsa de ostión', 21.34, 0, 5.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Importadora Oriental Lima', 'Fideos chinos', 6.30, 0, 5.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Importadora Oriental Lima', 'Masa wantán', 9.70, 0, 5.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Importadora Oriental Lima', 'Kion', 8.73, 0, 5.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Avícola Santa Rosa - Sucursal Centro', 'Pollo', 10.67, 1, 0.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Avícola Santa Rosa - Sucursal Centro', 'Huevo', 0.48, 1, 0.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Mercado Central - Puesto 40', 'Arroz', 3.69, 2, 5.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Mercado Central - Puesto 40', 'Cerdo', 15.52, 2, 5.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Mercado Central - Puesto 40', 'Cebolla china', 5.82, 2, 5.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Mercado Central - Puesto 40', 'Pimiento', 6.30, 2, 5.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Mercado Central - Puesto 40', 'Aceite vegetal', 9.60, 2, 5.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Mercado Central - Puesto 40', 'Piña', 3.88, 2, 5.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Mercado Central - Puesto 40', 'Limón', 4.07, 2, 5.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Mercado Central - Puesto 40', 'Azúcar', 3.88, 2, 5.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Frigorífico Los Andes', 'Corazón de res', 13.58, 0, 5.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Frigorífico Los Andes', 'Carne de res', 31.04, 0, 5.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Frigorífico Los Andes', 'Chorizo parrillero', 17.46, 0, 5.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Frigorífico Los Andes', 'Mondongo', 8.73, 0, 5.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Frigorífico Los Andes', 'Pollo', 10.67, 0, 5.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Mercado Mayorista - Puesto 31', 'Papa amarilla', 2.72, 1, 0.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Mercado Mayorista - Puesto 31', 'Choclo', 1.46, 1, 0.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Mercado Mayorista - Puesto 31', 'Ají panca', 13.58, 1, 0.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Mercado Mayorista - Puesto 31', 'Lechuga', 4.37, 1, 0.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Mercado Mayorista - Puesto 31', 'Camote', 2.42, 1, 0.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Mercado Mayorista - Puesto 31', 'Queso fresco', 21.34, 1, 0.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Mercado Mayorista - Puesto 31', 'Maíz morado', 6.79, 1, 0.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Carbones y Abarrotes El Fogón', 'Carbón', 2.13, 2, 5.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Carbones y Abarrotes El Fogón', 'Vinagre', 4.85, 2, 5.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Carbones y Abarrotes El Fogón', 'Harina', 3.10, 2, 5.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Carbones y Abarrotes El Fogón', 'Chancaca', 5.82, 2, 5.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Carbones y Abarrotes El Fogón', 'Aceite vegetal', 9.60, 2, 5.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Carbones y Abarrotes El Fogón', 'Azúcar', 3.88, 2, 5.00)
) AS v(restaurante, proveedor, insumo, precio, dias, flete)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN proveedor p ON p.restaurante_id = r.id AND p.nombre = v.proveedor
JOIN ingrediente i ON i.restaurante_id = r.id AND i.nombre = v.insumo
WHERE NOT EXISTS (SELECT 1 FROM proveedor_insumo x WHERE x.proveedor_id = p.id AND x.ingrediente_id = i.id);

INSERT INTO categoria (restaurante_id, nombre)
SELECT r.id, v.nombre
FROM (VALUES
    ('GastroMind Demo - Pollería La Brasa', 'A la brasa'),
    ('GastroMind Demo - Pollería La Brasa', 'Piqueos'),
    ('GastroMind Demo - Pollería La Brasa', 'Bebidas'),
    ('GastroMind Demo - Pollería La Brasa', 'Postres'),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Sopas'),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Entradas'),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Arroces y tallarines'),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Platos de la casa'),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Bebidas'),
    ('GastroMind Demo - Parrillas El Carbón', 'Anticuchería'),
    ('GastroMind Demo - Parrillas El Carbón', 'Parrillas'),
    ('GastroMind Demo - Parrillas El Carbón', 'Acompañamientos'),
    ('GastroMind Demo - Parrillas El Carbón', 'Postres'),
    ('GastroMind Demo - Parrillas El Carbón', 'Bebidas')
) AS v(restaurante, nombre)
JOIN restaurante r ON r.nombre = v.restaurante
WHERE NOT EXISTS (SELECT 1 FROM categoria c WHERE c.restaurante_id = r.id AND c.nombre = v.nombre);

INSERT INTO producto (categoria_id, nombre, precio, requiere_receta)
SELECT c.id, v.nombre, v.precio, v.receta
FROM (VALUES
    ('GastroMind Demo - Pollería La Brasa', 'A la brasa', 'Pollo a la brasa (1/4)', 22.00, TRUE),
    ('GastroMind Demo - Pollería La Brasa', 'A la brasa', 'Pollo a la brasa (1/2)', 38.00, TRUE),
    ('GastroMind Demo - Pollería La Brasa', 'A la brasa', 'Pollo a la brasa entero', 68.00, TRUE),
    ('GastroMind Demo - Pollería La Brasa', 'Piqueos', 'Mollejitas a la parrilla', 18.00, TRUE),
    ('GastroMind Demo - Pollería La Brasa', 'Piqueos', 'Papas fritas', 10.00, TRUE),
    ('GastroMind Demo - Pollería La Brasa', 'Piqueos', 'Ensalada fresca', 9.00, TRUE),
    ('GastroMind Demo - Pollería La Brasa', 'Bebidas', 'Chicha morada (jarra)', 12.00, TRUE),
    ('GastroMind Demo - Pollería La Brasa', 'Bebidas', 'Inca Kola 1 L', 9.00, FALSE),
    ('GastroMind Demo - Pollería La Brasa', 'Postres', 'Arroz con leche', 9.00, TRUE),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Sopas', 'Sopa wantán', 16.00, TRUE),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Entradas', 'Wantán frito', 14.00, TRUE),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Arroces y tallarines', 'Arroz chaufa de pollo', 22.00, TRUE),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Arroces y tallarines', 'Tallarín saltado', 24.00, TRUE),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Arroces y tallarines', 'Aeropuerto', 26.00, TRUE),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Platos de la casa', 'Pollo chi jau kay', 28.00, TRUE),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Platos de la casa', 'Kam lu wantán', 30.00, TRUE),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Bebidas', 'Inca Kola 1 L', 9.00, FALSE),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Bebidas', 'Limonada (jarra)', 14.00, TRUE),
    ('GastroMind Demo - Parrillas El Carbón', 'Anticuchería', 'Anticuchos de corazón', 22.00, TRUE),
    ('GastroMind Demo - Parrillas El Carbón', 'Anticuchería', 'Rachi', 18.00, TRUE),
    ('GastroMind Demo - Parrillas El Carbón', 'Parrillas', 'Parrilla mixta', 58.00, TRUE),
    ('GastroMind Demo - Parrillas El Carbón', 'Parrillas', 'Bife a la parrilla', 45.00, TRUE),
    ('GastroMind Demo - Parrillas El Carbón', 'Acompañamientos', 'Choclo con queso', 12.00, TRUE),
    ('GastroMind Demo - Parrillas El Carbón', 'Postres', 'Picarones', 12.00, TRUE),
    ('GastroMind Demo - Parrillas El Carbón', 'Bebidas', 'Chicha morada (jarra)', 12.00, TRUE),
    ('GastroMind Demo - Parrillas El Carbón', 'Bebidas', 'Cerveza 620 ml', 12.00, FALSE)
) AS v(restaurante, categoria, nombre, precio, receta)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN categoria c ON c.restaurante_id = r.id AND c.nombre = v.categoria
WHERE NOT EXISTS (SELECT 1 FROM producto p JOIN categoria x ON x.id = p.categoria_id WHERE x.restaurante_id = r.id AND p.nombre = v.nombre);

INSERT INTO receta_detalle (producto_id, ingrediente_id, cantidad_requerida)
SELECT p.id, i.id, v.cantidad
FROM (VALUES
    ('GastroMind Demo - Pollería La Brasa', 'Pollo a la brasa (1/4)', 'Pollo', 0.450),
    ('GastroMind Demo - Pollería La Brasa', 'Pollo a la brasa (1/4)', 'Papa blanca', 0.300),
    ('GastroMind Demo - Pollería La Brasa', 'Pollo a la brasa (1/4)', 'Aceite vegetal', 0.050),
    ('GastroMind Demo - Pollería La Brasa', 'Pollo a la brasa (1/4)', 'Lechuga', 0.050),
    ('GastroMind Demo - Pollería La Brasa', 'Pollo a la brasa (1/4)', 'Carbón', 0.200),
    ('GastroMind Demo - Pollería La Brasa', 'Pollo a la brasa (1/2)', 'Pollo', 0.900),
    ('GastroMind Demo - Pollería La Brasa', 'Pollo a la brasa (1/2)', 'Papa blanca', 0.500),
    ('GastroMind Demo - Pollería La Brasa', 'Pollo a la brasa (1/2)', 'Aceite vegetal', 0.080),
    ('GastroMind Demo - Pollería La Brasa', 'Pollo a la brasa (1/2)', 'Lechuga', 0.080),
    ('GastroMind Demo - Pollería La Brasa', 'Pollo a la brasa (1/2)', 'Carbón', 0.400),
    ('GastroMind Demo - Pollería La Brasa', 'Pollo a la brasa entero', 'Pollo', 1.800),
    ('GastroMind Demo - Pollería La Brasa', 'Pollo a la brasa entero', 'Papa blanca', 1.000),
    ('GastroMind Demo - Pollería La Brasa', 'Pollo a la brasa entero', 'Aceite vegetal', 0.150),
    ('GastroMind Demo - Pollería La Brasa', 'Pollo a la brasa entero', 'Lechuga', 0.150),
    ('GastroMind Demo - Pollería La Brasa', 'Pollo a la brasa entero', 'Carbón', 0.800),
    ('GastroMind Demo - Pollería La Brasa', 'Mollejitas a la parrilla', 'Mollejas', 0.250),
    ('GastroMind Demo - Pollería La Brasa', 'Mollejitas a la parrilla', 'Papa blanca', 0.200),
    ('GastroMind Demo - Pollería La Brasa', 'Mollejitas a la parrilla', 'Ají amarillo', 0.020),
    ('GastroMind Demo - Pollería La Brasa', 'Papas fritas', 'Papa blanca', 0.350),
    ('GastroMind Demo - Pollería La Brasa', 'Papas fritas', 'Aceite vegetal', 0.060),
    ('GastroMind Demo - Pollería La Brasa', 'Ensalada fresca', 'Lechuga', 0.120),
    ('GastroMind Demo - Pollería La Brasa', 'Ensalada fresca', 'Tomate', 0.080),
    ('GastroMind Demo - Pollería La Brasa', 'Ensalada fresca', 'Pepino', 0.080),
    ('GastroMind Demo - Pollería La Brasa', 'Ensalada fresca', 'Limón', 0.020),
    ('GastroMind Demo - Pollería La Brasa', 'Chicha morada (jarra)', 'Maíz morado', 0.150),
    ('GastroMind Demo - Pollería La Brasa', 'Chicha morada (jarra)', 'Azúcar', 0.100),
    ('GastroMind Demo - Pollería La Brasa', 'Chicha morada (jarra)', 'Limón', 0.020),
    ('GastroMind Demo - Pollería La Brasa', 'Arroz con leche', 'Arroz', 0.050),
    ('GastroMind Demo - Pollería La Brasa', 'Arroz con leche', 'Leche evaporada', 0.100),
    ('GastroMind Demo - Pollería La Brasa', 'Arroz con leche', 'Azúcar', 0.040),
    ('GastroMind Demo - Pollería La Brasa', 'Arroz con leche', 'Canela', 0.002),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Sopa wantán', 'Masa wantán', 0.060),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Sopa wantán', 'Cerdo', 0.060),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Sopa wantán', 'Pollo', 0.060),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Sopa wantán', 'Cebolla china', 0.020),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Sopa wantán', 'Kion', 0.005),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Wantán frito', 'Masa wantán', 0.080),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Wantán frito', 'Cerdo', 0.060),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Wantán frito', 'Aceite vegetal', 0.080),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Arroz chaufa de pollo', 'Arroz', 0.250),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Arroz chaufa de pollo', 'Pollo', 0.150),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Arroz chaufa de pollo', 'Huevo', 1.000),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Arroz chaufa de pollo', 'Cebolla china', 0.030),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Arroz chaufa de pollo', 'Sillao', 0.020),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Arroz chaufa de pollo', 'Aceite vegetal', 0.030),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Tallarín saltado', 'Fideos chinos', 0.200),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Tallarín saltado', 'Pollo', 0.120),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Tallarín saltado', 'Cerdo', 0.060),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Tallarín saltado', 'Pimiento', 0.050),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Tallarín saltado', 'Cebolla china', 0.030),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Tallarín saltado', 'Sillao', 0.030),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Tallarín saltado', 'Aceite vegetal', 0.030),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Aeropuerto', 'Arroz', 0.200),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Aeropuerto', 'Fideos chinos', 0.100),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Aeropuerto', 'Pollo', 0.100),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Aeropuerto', 'Huevo', 1.000),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Aeropuerto', 'Sillao', 0.030),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Aeropuerto', 'Aceite vegetal', 0.030),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Pollo chi jau kay', 'Pollo', 0.300),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Pollo chi jau kay', 'Kion', 0.010),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Pollo chi jau kay', 'Salsa de ostión', 0.040),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Pollo chi jau kay', 'Aceite vegetal', 0.060),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Pollo chi jau kay', 'Arroz', 0.150),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Kam lu wantán', 'Masa wantán', 0.080),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Kam lu wantán', 'Cerdo', 0.120),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Kam lu wantán', 'Pollo', 0.080),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Kam lu wantán', 'Pimiento', 0.050),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Kam lu wantán', 'Piña', 0.080),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Kam lu wantán', 'Aceite vegetal', 0.060),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Limonada (jarra)', 'Limón', 0.200),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Limonada (jarra)', 'Azúcar', 0.100),
    ('GastroMind Demo - Parrillas El Carbón', 'Anticuchos de corazón', 'Corazón de res', 0.250),
    ('GastroMind Demo - Parrillas El Carbón', 'Anticuchos de corazón', 'Ají panca', 0.020),
    ('GastroMind Demo - Parrillas El Carbón', 'Anticuchos de corazón', 'Vinagre', 0.020),
    ('GastroMind Demo - Parrillas El Carbón', 'Anticuchos de corazón', 'Papa amarilla', 0.150),
    ('GastroMind Demo - Parrillas El Carbón', 'Anticuchos de corazón', 'Choclo', 0.500),
    ('GastroMind Demo - Parrillas El Carbón', 'Anticuchos de corazón', 'Carbón', 0.150),
    ('GastroMind Demo - Parrillas El Carbón', 'Rachi', 'Mondongo', 0.250),
    ('GastroMind Demo - Parrillas El Carbón', 'Rachi', 'Ají panca', 0.020),
    ('GastroMind Demo - Parrillas El Carbón', 'Rachi', 'Vinagre', 0.020),
    ('GastroMind Demo - Parrillas El Carbón', 'Rachi', 'Papa amarilla', 0.150),
    ('GastroMind Demo - Parrillas El Carbón', 'Rachi', 'Carbón', 0.120),
    ('GastroMind Demo - Parrillas El Carbón', 'Parrilla mixta', 'Carne de res', 0.300),
    ('GastroMind Demo - Parrillas El Carbón', 'Parrilla mixta', 'Chorizo parrillero', 0.150),
    ('GastroMind Demo - Parrillas El Carbón', 'Parrilla mixta', 'Pollo', 0.250),
    ('GastroMind Demo - Parrillas El Carbón', 'Parrilla mixta', 'Corazón de res', 0.100),
    ('GastroMind Demo - Parrillas El Carbón', 'Parrilla mixta', 'Papa amarilla', 0.300),
    ('GastroMind Demo - Parrillas El Carbón', 'Parrilla mixta', 'Carbón', 0.400),
    ('GastroMind Demo - Parrillas El Carbón', 'Bife a la parrilla', 'Carne de res', 0.350),
    ('GastroMind Demo - Parrillas El Carbón', 'Bife a la parrilla', 'Papa amarilla', 0.250),
    ('GastroMind Demo - Parrillas El Carbón', 'Bife a la parrilla', 'Lechuga', 0.050),
    ('GastroMind Demo - Parrillas El Carbón', 'Bife a la parrilla', 'Carbón', 0.200),
    ('GastroMind Demo - Parrillas El Carbón', 'Choclo con queso', 'Choclo', 1.000),
    ('GastroMind Demo - Parrillas El Carbón', 'Choclo con queso', 'Queso fresco', 0.080),
    ('GastroMind Demo - Parrillas El Carbón', 'Picarones', 'Camote', 0.120),
    ('GastroMind Demo - Parrillas El Carbón', 'Picarones', 'Harina', 0.100),
    ('GastroMind Demo - Parrillas El Carbón', 'Picarones', 'Chancaca', 0.080),
    ('GastroMind Demo - Parrillas El Carbón', 'Picarones', 'Aceite vegetal', 0.080),
    ('GastroMind Demo - Parrillas El Carbón', 'Chicha morada (jarra)', 'Maíz morado', 0.150),
    ('GastroMind Demo - Parrillas El Carbón', 'Chicha morada (jarra)', 'Azúcar', 0.100)
) AS v(restaurante, producto, insumo, cantidad)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN categoria c ON c.restaurante_id = r.id
JOIN producto p ON p.categoria_id = c.id AND p.nombre = v.producto
JOIN ingrediente i ON i.restaurante_id = r.id AND i.nombre = v.insumo
WHERE NOT EXISTS (SELECT 1 FROM receta_detalle d WHERE d.producto_id = p.id AND d.ingrediente_id = i.id);

-- Historia de pollería: 4 semanas, 3 pedidos al día y uno más viernes y sábado, en las 10 mesas.
WITH rest AS (
    SELECT r.id AS restaurante_id,
           (SELECT array_agg(e.id ORDER BY e.id) FROM empleado e JOIN rol ro ON ro.id = e.rol_id
            WHERE e.restaurante_id = r.id AND ro.nombre = 'MOZO' AND e.estado = 'ACTIVO') AS mozos
    FROM restaurante r WHERE r.nombre = 'GastroMind Demo - Pollería La Brasa'
), turnos AS (
    SELECT d, t, (date_trunc('day', NOW()) - d * INTERVAL '1 day' + h * INTERVAL '1 hour') AS fecha
    FROM generate_series(1, 28) AS d
    CROSS JOIN (VALUES (1, 13), (2, 19), (3, 20), (4, 21)) AS turno(t, h)
    WHERE t < 4 OR EXTRACT(ISODOW FROM date_trunc('day', NOW()) - d * INTERVAL '1 day') IN (5, 6)
), nuevos AS (
    INSERT INTO pedido (mesa_id, empleado_id, estado, fecha_registro)
    SELECT m.id, x.mozos[1 + (tu.d + tu.t) % array_length(x.mozos, 1)], 'CERRADO', tu.fecha
    FROM turnos tu
    CROSS JOIN rest x
    JOIN mesa m ON m.restaurante_id = x.restaurante_id AND m.numero = 1 + (tu.d * 3 + tu.t) % 10
    WHERE NOT EXISTS (SELECT 1 FROM pedido p JOIN mesa y ON y.id = p.mesa_id
                      WHERE y.restaurante_id = x.restaurante_id AND p.fecha_registro < NOW() - INTERVAL '2 days')
    RETURNING id, fecha_registro
)
INSERT INTO pedido_detalle (pedido_id, producto_id, cantidad, estado)
SELECT n.id, pr.id, v.cantidad, 'SERVIDO'
FROM nuevos n
CROSS JOIN LATERAL (
    SELECT EXTRACT(DOY FROM n.fecha_registro)::INT + EXTRACT(HOUR FROM n.fecha_registro)::INT AS k
) s
CROSS JOIN LATERAL (VALUES
    ('Pollo a la brasa (1/4)', 1 + s.k % 2),
    ('Pollo a la brasa (1/2)', (s.k / 2) % 2 + s.k % 3 / 2),
    ('Pollo a la brasa entero', (s.k / 3) % 2),
    ('Mollejitas a la parrilla', (s.k / 4) % 2),
    ('Papas fritas', (s.k / 2 + 1) % 2),
    ('Ensalada fresca', (s.k / 5) % 2),
    ('Chicha morada (jarra)', 1 + (s.k / 3) % 2),
    ('Inca Kola 1 L', (s.k + 1) % 2),
    ('Arroz con leche', (s.k / 6) % 2)
) AS v(producto, cantidad)
JOIN restaurante r ON r.nombre = 'GastroMind Demo - Pollería La Brasa'
JOIN categoria c ON c.restaurante_id = r.id
JOIN producto pr ON pr.categoria_id = c.id AND pr.nombre = v.producto
WHERE v.cantidad > 0;

-- Historia de chifa: 4 semanas, 3 pedidos al día y uno más viernes y sábado, en las 10 mesas.
WITH rest AS (
    SELECT r.id AS restaurante_id,
           (SELECT array_agg(e.id ORDER BY e.id) FROM empleado e JOIN rol ro ON ro.id = e.rol_id
            WHERE e.restaurante_id = r.id AND ro.nombre = 'MOZO' AND e.estado = 'ACTIVO') AS mozos
    FROM restaurante r WHERE r.nombre = 'GastroMind Demo - Chifa Dragón Dorado'
), turnos AS (
    SELECT d, t, (date_trunc('day', NOW()) - d * INTERVAL '1 day' + h * INTERVAL '1 hour') AS fecha
    FROM generate_series(1, 28) AS d
    CROSS JOIN (VALUES (1, 13), (2, 19), (3, 20), (4, 21)) AS turno(t, h)
    WHERE t < 4 OR EXTRACT(ISODOW FROM date_trunc('day', NOW()) - d * INTERVAL '1 day') IN (5, 6)
), nuevos AS (
    INSERT INTO pedido (mesa_id, empleado_id, estado, fecha_registro)
    SELECT m.id, x.mozos[1 + (tu.d + tu.t) % array_length(x.mozos, 1)], 'CERRADO', tu.fecha
    FROM turnos tu
    CROSS JOIN rest x
    JOIN mesa m ON m.restaurante_id = x.restaurante_id AND m.numero = 1 + (tu.d * 3 + tu.t) % 10
    WHERE NOT EXISTS (SELECT 1 FROM pedido p JOIN mesa y ON y.id = p.mesa_id
                      WHERE y.restaurante_id = x.restaurante_id AND p.fecha_registro < NOW() - INTERVAL '2 days')
    RETURNING id, fecha_registro
)
INSERT INTO pedido_detalle (pedido_id, producto_id, cantidad, estado)
SELECT n.id, pr.id, v.cantidad, 'SERVIDO'
FROM nuevos n
CROSS JOIN LATERAL (
    SELECT EXTRACT(DOY FROM n.fecha_registro)::INT + EXTRACT(HOUR FROM n.fecha_registro)::INT AS k
) s
CROSS JOIN LATERAL (VALUES
    ('Sopa wantán', (s.k / 3) % 2),
    ('Wantán frito', (s.k + 1) % 2),
    ('Arroz chaufa de pollo', 1 + s.k % 2),
    ('Tallarín saltado', (s.k / 2) % 2),
    ('Aeropuerto', (s.k / 4 + 1) % 2),
    ('Pollo chi jau kay', (s.k / 3 + 1) % 2),
    ('Kam lu wantán', (s.k / 5) % 2),
    ('Inca Kola 1 L', 1 + (s.k / 2) % 2),
    ('Limonada (jarra)', (s.k / 6) % 2)
) AS v(producto, cantidad)
JOIN restaurante r ON r.nombre = 'GastroMind Demo - Chifa Dragón Dorado'
JOIN categoria c ON c.restaurante_id = r.id
JOIN producto pr ON pr.categoria_id = c.id AND pr.nombre = v.producto
WHERE v.cantidad > 0;

-- Historia de parrilla: 4 semanas, 3 pedidos al día y uno más viernes y sábado, en las 10 mesas.
WITH rest AS (
    SELECT r.id AS restaurante_id,
           (SELECT array_agg(e.id ORDER BY e.id) FROM empleado e JOIN rol ro ON ro.id = e.rol_id
            WHERE e.restaurante_id = r.id AND ro.nombre = 'MOZO' AND e.estado = 'ACTIVO') AS mozos
    FROM restaurante r WHERE r.nombre = 'GastroMind Demo - Parrillas El Carbón'
), turnos AS (
    SELECT d, t, (date_trunc('day', NOW()) - d * INTERVAL '1 day' + h * INTERVAL '1 hour') AS fecha
    FROM generate_series(1, 28) AS d
    CROSS JOIN (VALUES (1, 13), (2, 19), (3, 20), (4, 21)) AS turno(t, h)
    WHERE t < 4 OR EXTRACT(ISODOW FROM date_trunc('day', NOW()) - d * INTERVAL '1 day') IN (5, 6)
), nuevos AS (
    INSERT INTO pedido (mesa_id, empleado_id, estado, fecha_registro)
    SELECT m.id, x.mozos[1 + (tu.d + tu.t) % array_length(x.mozos, 1)], 'CERRADO', tu.fecha
    FROM turnos tu
    CROSS JOIN rest x
    JOIN mesa m ON m.restaurante_id = x.restaurante_id AND m.numero = 1 + (tu.d * 3 + tu.t) % 10
    WHERE NOT EXISTS (SELECT 1 FROM pedido p JOIN mesa y ON y.id = p.mesa_id
                      WHERE y.restaurante_id = x.restaurante_id AND p.fecha_registro < NOW() - INTERVAL '2 days')
    RETURNING id, fecha_registro
)
INSERT INTO pedido_detalle (pedido_id, producto_id, cantidad, estado)
SELECT n.id, pr.id, v.cantidad, 'SERVIDO'
FROM nuevos n
CROSS JOIN LATERAL (
    SELECT EXTRACT(DOY FROM n.fecha_registro)::INT + EXTRACT(HOUR FROM n.fecha_registro)::INT AS k
) s
CROSS JOIN LATERAL (VALUES
    ('Anticuchos de corazón', 1 + s.k % 2),
    ('Rachi', (s.k / 3) % 2),
    ('Parrilla mixta', (s.k / 2) % 2),
    ('Bife a la parrilla', (s.k / 4 + 1) % 2),
    ('Choclo con queso', (s.k + 1) % 2),
    ('Picarones', (s.k / 2 + 1) % 2),
    ('Chicha morada (jarra)', 1 + (s.k / 3) % 2),
    ('Cerveza 620 ml', (s.k / 5) % 2 * 2)
) AS v(producto, cantidad)
JOIN restaurante r ON r.nombre = 'GastroMind Demo - Parrillas El Carbón'
JOIN categoria c ON c.restaurante_id = r.id
JOIN producto pr ON pr.categoria_id = c.id AND pr.nombre = v.producto
WHERE v.cantidad > 0;

INSERT INTO pedido (mesa_id, empleado_id, estado, fecha_registro)
SELECT m.id, e.id, v.estado, NOW() - v.hace
FROM (VALUES
    ('GastroMind Demo - Pollería La Brasa', 2, 'mozo1.brasa@gastromind.demo', 'EN_PREPARACION', INTERVAL '22 minutes'),
    ('GastroMind Demo - Pollería La Brasa', 5, 'mozo2.brasa@gastromind.demo', 'ABIERTO', INTERVAL '5 minutes'),
    ('GastroMind Demo - Pollería La Brasa', 7, 'mozo3.brasa@gastromind.demo', 'SERVIDO', INTERVAL '48 minutes'),
    ('GastroMind Demo - Chifa Dragón Dorado', 3, 'mozo1.chifa@gastromind.demo', 'EN_PREPARACION', INTERVAL '18 minutes'),
    ('GastroMind Demo - Chifa Dragón Dorado', 5, 'mozo2.chifa@gastromind.demo', 'EN_PREPARACION', INTERVAL '31 minutes'),
    ('GastroMind Demo - Chifa Dragón Dorado', 8, 'mozo3.chifa@gastromind.demo', 'ABIERTO', INTERVAL '3 minutes'),
    ('GastroMind Demo - Parrillas El Carbón', 1, 'mozo1.parrilla@gastromind.demo', 'EN_PREPARACION', INTERVAL '27 minutes'),
    ('GastroMind Demo - Parrillas El Carbón', 6, 'mozo2.parrilla@gastromind.demo', 'ABIERTO', INTERVAL '6 minutes'),
    ('GastroMind Demo - Parrillas El Carbón', 9, 'mozo3.parrilla@gastromind.demo', 'EN_PREPARACION', INTERVAL '14 minutes')
) AS v(restaurante, mesa, correo, estado, hace)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN mesa m ON m.restaurante_id = r.id AND m.numero = v.mesa
JOIN empleado e ON e.correo = v.correo
WHERE NOT EXISTS (SELECT 1 FROM pedido p WHERE p.mesa_id = m.id AND p.estado <> 'CERRADO');

INSERT INTO pedido_detalle (pedido_id, producto_id, cantidad, estado)
SELECT p.id, pr.id, v.cantidad, v.estado
FROM (VALUES
    ('GastroMind Demo - Pollería La Brasa', 2, 'Pollo a la brasa (1/2)', 1, 'EN_PREPARACION'),
    ('GastroMind Demo - Pollería La Brasa', 2, 'Papas fritas', 1, 'LISTO'),
    ('GastroMind Demo - Pollería La Brasa', 2, 'Inca Kola 1 L', 1, 'SERVIDO'),
    ('GastroMind Demo - Pollería La Brasa', 5, 'Pollo a la brasa entero', 1, 'PENDIENTE'),
    ('GastroMind Demo - Pollería La Brasa', 5, 'Ensalada fresca', 2, 'PENDIENTE'),
    ('GastroMind Demo - Pollería La Brasa', 5, 'Chicha morada (jarra)', 1, 'PENDIENTE'),
    ('GastroMind Demo - Pollería La Brasa', 7, 'Pollo a la brasa (1/4)', 2, 'SERVIDO'),
    ('GastroMind Demo - Pollería La Brasa', 7, 'Mollejitas a la parrilla', 1, 'SERVIDO'),
    ('GastroMind Demo - Chifa Dragón Dorado', 3, 'Arroz chaufa de pollo', 2, 'EN_PREPARACION'),
    ('GastroMind Demo - Chifa Dragón Dorado', 3, 'Wantán frito', 1, 'LISTO'),
    ('GastroMind Demo - Chifa Dragón Dorado', 3, 'Inca Kola 1 L', 1, 'SERVIDO'),
    ('GastroMind Demo - Chifa Dragón Dorado', 5, 'Kam lu wantán', 1, 'EN_PREPARACION'),
    ('GastroMind Demo - Chifa Dragón Dorado', 5, 'Aeropuerto', 2, 'PENDIENTE'),
    ('GastroMind Demo - Chifa Dragón Dorado', 5, 'Sopa wantán', 3, 'LISTO'),
    ('GastroMind Demo - Chifa Dragón Dorado', 8, 'Tallarín saltado', 1, 'PENDIENTE'),
    ('GastroMind Demo - Chifa Dragón Dorado', 8, 'Limonada (jarra)', 1, 'PENDIENTE'),
    ('GastroMind Demo - Parrillas El Carbón', 1, 'Anticuchos de corazón', 2, 'LISTO'),
    ('GastroMind Demo - Parrillas El Carbón', 1, 'Parrilla mixta', 1, 'EN_PREPARACION'),
    ('GastroMind Demo - Parrillas El Carbón', 1, 'Cerveza 620 ml', 2, 'SERVIDO'),
    ('GastroMind Demo - Parrillas El Carbón', 6, 'Bife a la parrilla', 2, 'PENDIENTE'),
    ('GastroMind Demo - Parrillas El Carbón', 6, 'Choclo con queso', 1, 'PENDIENTE'),
    ('GastroMind Demo - Parrillas El Carbón', 9, 'Rachi', 2, 'EN_PREPARACION'),
    ('GastroMind Demo - Parrillas El Carbón', 9, 'Picarones', 2, 'PENDIENTE'),
    ('GastroMind Demo - Parrillas El Carbón', 9, 'Chicha morada (jarra)', 1, 'SERVIDO')
) AS v(restaurante, mesa, producto, cantidad, estado)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN mesa m ON m.restaurante_id = r.id AND m.numero = v.mesa
JOIN pedido p ON p.mesa_id = m.id AND p.estado <> 'CERRADO'
JOIN categoria c ON c.restaurante_id = r.id
JOIN producto pr ON pr.categoria_id = c.id AND pr.nombre = v.producto
WHERE NOT EXISTS (SELECT 1 FROM pedido_detalle d WHERE d.pedido_id = p.id AND d.producto_id = pr.id);

UPDATE mesa m SET estado = 'OCUPADA'
WHERE m.estado = 'LIBRE'
  AND EXISTS (SELECT 1 FROM pedido p WHERE p.mesa_id = m.id AND p.estado <> 'CERRADO');

-- Compras semanales de las últimas 4 semanas (lote <código>-<semana>; ya consumidas, sin vencimiento).
INSERT INTO registro_ingreso_proveedor
    (empleado_id, proveedor_id, ingrediente_id, lote, fecha_vencimiento, cantidad_recibida, costo_total, fecha_registro)
SELECT e.id, p.id, i.id, v.codigo || '-' || LPAD(s.semana::TEXT, 2, '0'), NULL,
       v.cantidad, ROUND(v.cantidad * v.precio, 2),
       date_trunc('day', NOW()) - make_interval(days => s.semana * 7 + v.dia) + TIME '08:30'
FROM (VALUES
    ('GastroMind Demo - Pollería La Brasa', 'almacen1.brasa@gastromind.demo', 'Avícola San Fernando - Distribuidor', 'Pollo', 'PB01', 42.700, 9.51, 0),
    ('GastroMind Demo - Pollería La Brasa', 'almacen2.brasa@gastromind.demo', 'Mercado Mayorista - Puesto 22', 'Papa blanca', 'PB02', 30.200, 1.84, 1),
    ('GastroMind Demo - Pollería La Brasa', 'almacen1.brasa@gastromind.demo', 'Abarrotes y Carbón Don Pepe', 'Aceite vegetal', 'PB03', 4.500, 9.60, 2),
    ('GastroMind Demo - Pollería La Brasa', 'almacen2.brasa@gastromind.demo', 'Mercado Mayorista - Puesto 22', 'Lechuga', 'PB04', 5.100, 4.37, 0),
    ('GastroMind Demo - Pollería La Brasa', 'almacen1.brasa@gastromind.demo', 'Mercado Mayorista - Puesto 22', 'Tomate', 'PB05', 0.700, 4.37, 1),
    ('GastroMind Demo - Pollería La Brasa', 'almacen2.brasa@gastromind.demo', 'Mercado Mayorista - Puesto 22', 'Pepino', 'PB06', 0.700, 3.10, 2),
    ('GastroMind Demo - Pollería La Brasa', 'almacen1.brasa@gastromind.demo', 'Avícola San Fernando - Distribuidor', 'Mollejas', 'PB07', 2.300, 11.64, 0),
    ('GastroMind Demo - Pollería La Brasa', 'almacen2.brasa@gastromind.demo', 'Abarrotes y Carbón Don Pepe', 'Carbón', 'PB08', 19.000, 2.13, 1),
    ('GastroMind Demo - Pollería La Brasa', 'almacen1.brasa@gastromind.demo', 'Mercado Mayorista - Puesto 22', 'Ají amarillo', 'PB09', 0.200, 11.64, 2),
    ('GastroMind Demo - Pollería La Brasa', 'almacen2.brasa@gastromind.demo', 'Mercado Mayorista - Puesto 22', 'Limón', 'PB10', 0.700, 4.07, 0),
    ('GastroMind Demo - Pollería La Brasa', 'almacen1.brasa@gastromind.demo', 'Mercado Mayorista - Puesto 22', 'Maíz morado', 'PB11', 4.100, 6.79, 1),
    ('GastroMind Demo - Pollería La Brasa', 'almacen2.brasa@gastromind.demo', 'Abarrotes y Carbón Don Pepe', 'Azúcar', 'PB12', 3.100, 3.88, 2),
    ('GastroMind Demo - Pollería La Brasa', 'almacen1.brasa@gastromind.demo', 'Abarrotes y Carbón Don Pepe', 'Arroz', 'PB13', 0.500, 3.69, 0),
    ('GastroMind Demo - Pollería La Brasa', 'almacen2.brasa@gastromind.demo', 'Abarrotes y Carbón Don Pepe', 'Leche evaporada', 'PB14', 0.900, 6.30, 1),
    ('GastroMind Demo - Chifa Dragón Dorado', 'almacen1.chifa@gastromind.demo', 'Mercado Central - Puesto 40', 'Arroz', 'CD01', 10.100, 3.69, 0),
    ('GastroMind Demo - Chifa Dragón Dorado', 'almacen2.chifa@gastromind.demo', 'Avícola Santa Rosa - Sucursal Centro', 'Pollo', 'CD02', 10.200, 10.67, 1),
    ('GastroMind Demo - Chifa Dragón Dorado', 'almacen1.chifa@gastromind.demo', 'Mercado Central - Puesto 40', 'Cerdo', 'CD03', 2.800, 15.52, 2),
    ('GastroMind Demo - Chifa Dragón Dorado', 'almacen2.chifa@gastromind.demo', 'Avícola Santa Rosa - Sucursal Centro', 'Huevo', 'CD04', 36.800, 0.48, 0),
    ('GastroMind Demo - Chifa Dragón Dorado', 'almacen1.chifa@gastromind.demo', 'Mercado Central - Puesto 40', 'Cebolla china', 'CD05', 1.300, 5.82, 1),
    ('GastroMind Demo - Chifa Dragón Dorado', 'almacen2.chifa@gastromind.demo', 'Importadora Oriental Lima', 'Sillao', 'CD06', 1.100, 8.24, 2),
    ('GastroMind Demo - Chifa Dragón Dorado', 'almacen1.chifa@gastromind.demo', 'Importadora Oriental Lima', 'Kion', 'CD07', 0.100, 8.73, 0),
    ('GastroMind Demo - Chifa Dragón Dorado', 'almacen2.chifa@gastromind.demo', 'Importadora Oriental Lima', 'Fideos chinos', 'CD08', 2.800, 6.30, 1),
    ('GastroMind Demo - Chifa Dragón Dorado', 'almacen1.chifa@gastromind.demo', 'Importadora Oriental Lima', 'Masa wantán', 'CD09', 2.000, 9.70, 2),
    ('GastroMind Demo - Chifa Dragón Dorado', 'almacen2.chifa@gastromind.demo', 'Mercado Central - Puesto 40', 'Pimiento', 'CD10', 0.900, 6.30, 0),
    ('GastroMind Demo - Chifa Dragón Dorado', 'almacen1.chifa@gastromind.demo', 'Mercado Central - Puesto 40', 'Aceite vegetal', 'CD11', 3.200, 9.60, 1),
    ('GastroMind Demo - Chifa Dragón Dorado', 'almacen2.chifa@gastromind.demo', 'Importadora Oriental Lima', 'Salsa de ostión', 'CD12', 0.400, 21.34, 2),
    ('GastroMind Demo - Chifa Dragón Dorado', 'almacen1.chifa@gastromind.demo', 'Mercado Central - Puesto 40', 'Piña', 'CD13', 0.700, 3.88, 0),
    ('GastroMind Demo - Chifa Dragón Dorado', 'almacen2.chifa@gastromind.demo', 'Mercado Central - Puesto 40', 'Limón', 'CD14', 1.800, 4.07, 1),
    ('GastroMind Demo - Chifa Dragón Dorado', 'almacen1.chifa@gastromind.demo', 'Mercado Central - Puesto 40', 'Azúcar', 'CD15', 0.900, 3.88, 2),
    ('GastroMind Demo - Parrillas El Carbón', 'almacen1.parrilla@gastromind.demo', 'Frigorífico Los Andes', 'Corazón de res', 'PC01', 7.800, 13.58, 0),
    ('GastroMind Demo - Parrillas El Carbón', 'almacen2.parrilla@gastromind.demo', 'Frigorífico Los Andes', 'Carne de res', 'PC02', 6.000, 31.04, 1),
    ('GastroMind Demo - Parrillas El Carbón', 'almacen1.parrilla@gastromind.demo', 'Frigorífico Los Andes', 'Chorizo parrillero', 'PC03', 1.400, 17.46, 2),
    ('GastroMind Demo - Parrillas El Carbón', 'almacen2.parrilla@gastromind.demo', 'Frigorífico Los Andes', 'Pollo', 'PC04', 2.300, 10.67, 0),
    ('GastroMind Demo - Parrillas El Carbón', 'almacen1.parrilla@gastromind.demo', 'Frigorífico Los Andes', 'Mondongo', 'PC05', 2.300, 8.73, 1),
    ('GastroMind Demo - Parrillas El Carbón', 'almacen2.parrilla@gastromind.demo', 'Mercado Mayorista - Puesto 31', 'Papa amarilla', 'PC06', 10.600, 2.72, 2),
    ('GastroMind Demo - Parrillas El Carbón', 'almacen1.parrilla@gastromind.demo', 'Mercado Mayorista - Puesto 31', 'Choclo', 'PC07', 23.000, 1.46, 0),
    ('GastroMind Demo - Parrillas El Carbón', 'almacen2.parrilla@gastromind.demo', 'Mercado Mayorista - Puesto 31', 'Ají panca', 'PC08', 0.700, 13.58, 1),
    ('GastroMind Demo - Parrillas El Carbón', 'almacen1.parrilla@gastromind.demo', 'Carbones y Abarrotes El Fogón', 'Vinagre', 'PC09', 0.700, 4.85, 2),
    ('GastroMind Demo - Parrillas El Carbón', 'almacen2.parrilla@gastromind.demo', 'Carbones y Abarrotes El Fogón', 'Carbón', 'PC10', 10.800, 2.13, 0),
    ('GastroMind Demo - Parrillas El Carbón', 'almacen1.parrilla@gastromind.demo', 'Mercado Mayorista - Puesto 31', 'Queso fresco', 'PC11', 0.700, 21.34, 1),
    ('GastroMind Demo - Parrillas El Carbón', 'almacen2.parrilla@gastromind.demo', 'Mercado Mayorista - Puesto 31', 'Lechuga', 'PC12', 0.500, 4.37, 2),
    ('GastroMind Demo - Parrillas El Carbón', 'almacen1.parrilla@gastromind.demo', 'Mercado Mayorista - Puesto 31', 'Camote', 'PC13', 1.100, 2.42, 0),
    ('GastroMind Demo - Parrillas El Carbón', 'almacen2.parrilla@gastromind.demo', 'Carbones y Abarrotes El Fogón', 'Harina', 'PC14', 0.900, 3.10, 1),
    ('GastroMind Demo - Parrillas El Carbón', 'almacen1.parrilla@gastromind.demo', 'Carbones y Abarrotes El Fogón', 'Chancaca', 'PC15', 0.700, 5.82, 2),
    ('GastroMind Demo - Parrillas El Carbón', 'almacen2.parrilla@gastromind.demo', 'Carbones y Abarrotes El Fogón', 'Aceite vegetal', 'PC16', 0.700, 9.60, 0),
    ('GastroMind Demo - Parrillas El Carbón', 'almacen1.parrilla@gastromind.demo', 'Mercado Mayorista - Puesto 31', 'Maíz morado', 'PC17', 4.100, 6.79, 1),
    ('GastroMind Demo - Parrillas El Carbón', 'almacen2.parrilla@gastromind.demo', 'Carbones y Abarrotes El Fogón', 'Azúcar', 'PC18', 2.800, 3.88, 2)
) AS v(restaurante, correo, proveedor, insumo, codigo, cantidad, precio, dia)
CROSS JOIN generate_series(1, 4) AS s(semana)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN empleado e ON e.correo = v.correo
JOIN proveedor p ON p.restaurante_id = r.id AND p.nombre = v.proveedor
JOIN ingrediente i ON i.restaurante_id = r.id AND i.nombre = v.insumo
WHERE NOT EXISTS (SELECT 1 FROM registro_ingreso_proveedor x
                  WHERE x.ingrediente_id = i.id AND x.lote = v.codigo || '-' || LPAD(s.semana::TEXT, 2, '0'));

INSERT INTO registro_merma (empleado_id, ingrediente_id, cantidad, motivo_id, fecha_registro)
SELECT e.id, i.id, v.cantidad, mm.id, date_trunc('day', NOW()) - make_interval(days => v.dias) + TIME '22:00'
FROM (VALUES
    ('GastroMind Demo - Pollería La Brasa', 'cocina1.brasa@gastromind.demo', 'Pollo', 0.400, 'QUEMADO', 23),
    ('GastroMind Demo - Pollería La Brasa', 'cocina2.brasa@gastromind.demo', 'Lechuga', 0.500, 'VENCIDO', 16),
    ('GastroMind Demo - Pollería La Brasa', 'cocina3.brasa@gastromind.demo', 'Aceite vegetal', 0.300, 'DERRAMADO', 9),
    ('GastroMind Demo - Pollería La Brasa', 'cocina4.brasa@gastromind.demo', 'Papa blanca', 1.200, 'VENCIDO', 3),
    ('GastroMind Demo - Chifa Dragón Dorado', 'cocina1.chifa@gastromind.demo', 'Masa wantán', 0.300, 'VENCIDO', 25),
    ('GastroMind Demo - Chifa Dragón Dorado', 'cocina2.chifa@gastromind.demo', 'Pollo', 0.350, 'QUEMADO', 17),
    ('GastroMind Demo - Chifa Dragón Dorado', 'cocina3.chifa@gastromind.demo', 'Sillao', 0.200, 'DERRAMADO', 10),
    ('GastroMind Demo - Chifa Dragón Dorado', 'cocina4.chifa@gastromind.demo', 'Cebolla china', 0.400, 'VENCIDO', 4),
    ('GastroMind Demo - Parrillas El Carbón', 'cocina1.parrilla@gastromind.demo', 'Carne de res', 0.300, 'MAL_MANEJO', 24),
    ('GastroMind Demo - Parrillas El Carbón', 'cocina2.parrilla@gastromind.demo', 'Lechuga', 0.400, 'VENCIDO', 15),
    ('GastroMind Demo - Parrillas El Carbón', 'cocina3.parrilla@gastromind.demo', 'Corazón de res', 0.250, 'QUEMADO', 8),
    ('GastroMind Demo - Parrillas El Carbón', 'cocina4.parrilla@gastromind.demo', 'Aceite vegetal', 0.400, 'DERRAMADO', 2)
) AS v(restaurante, correo, insumo, cantidad, motivo, dias)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN empleado e ON e.correo = v.correo
JOIN ingrediente i ON i.restaurante_id = r.id AND i.nombre = v.insumo
JOIN motivo_merma mm ON mm.nombre = v.motivo AND mm.es_global
WHERE NOT EXISTS (SELECT 1 FROM registro_merma x WHERE x.ingrediente_id = i.id AND x.motivo_id = mm.id
                    AND x.fecha_registro::date = (date_trunc('day', NOW()) - make_interval(days => v.dias))::date);

INSERT INTO conteo_ciclico (empleado_id, ingrediente_id, cantidad_fisica_contada, stock_sistema, fecha_registro)
SELECT e.id, i.id, i.stock_actual - v.faltante, i.stock_actual, NOW() - INTERVAL '30 minutes'
FROM (VALUES
    ('GastroMind Demo - Pollería La Brasa', 'almacen1.brasa@gastromind.demo', 'Pollo', 0.000),
    ('GastroMind Demo - Pollería La Brasa', 'almacen1.brasa@gastromind.demo', 'Carbón', 2.000),
    ('GastroMind Demo - Chifa Dragón Dorado', 'almacen1.chifa@gastromind.demo', 'Arroz', 1.500),
    ('GastroMind Demo - Chifa Dragón Dorado', 'almacen1.chifa@gastromind.demo', 'Pollo', 0.000),
    ('GastroMind Demo - Parrillas El Carbón', 'almacen1.parrilla@gastromind.demo', 'Carne de res', 0.250),
    ('GastroMind Demo - Parrillas El Carbón', 'almacen1.parrilla@gastromind.demo', 'Carbón', 0.000)
) AS v(restaurante, correo, insumo, faltante)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN empleado e ON e.correo = v.correo
JOIN ingrediente i ON i.restaurante_id = r.id AND i.nombre = v.insumo
WHERE NOT EXISTS (SELECT 1 FROM conteo_ciclico x WHERE x.ingrediente_id = i.id);


-- ============================================================
-- Seed (02/12): más datos en los 5 restaurantes, para que cada empleado vea movimiento real.
--   * Carta más grande en Norte, Pollería, Chifa y Parrilla (solo platillos con foto en la web y en la app).
--   * Norte: más personal (3 mozos y 1 cocinero) y 3 mesas en la terraza.
--   * Ventas de un restaurante real: ~10 a 20 pedidos al día (más el viernes y el sábado), en almuerzo
--     y cena, durante las últimas 12 semanas, más algunos pedidos cerrados de hoy.
--   * El mismo tramo del año pasado (HU-21): las semanas de diciembre vendieron ~30 % más que las de
--     noviembre, así la sugerencia de compra muestra un factor de temporada distinto de 1.
--   * Compras semanales que reponen ~95 % de lo que consumen esos pedidos y mermas semanales.
-- Son fijos (no aleatorios): la demo sale igual cada vez. El stock_actual no cambia: el kardex de abajo
-- recalcula el saldo inicial. Se puede correr de nuevo: cada INSERT revisa que el dato no exista.
-- ============================================================

-- Insumos nuevos de las cartas ampliadas.
INSERT INTO ingrediente (restaurante_id, nombre, unidad_medida, stock_actual, stock_minimo, costo_unitario, tipo_control)
SELECT r.id, v.nombre, v.unidad, v.stock, v.minimo, v.costo, 'RECETA'
FROM (VALUES
    (1,  'GastroMind Demo - Sede Norte',          'Papa amarilla',    'kg',       12.000,  5.000,  2.80),
    (2,  'GastroMind Demo - Sede Norte',          'Ají amarillo',     'kg',        1.500,  0.500, 12.00),
    (3,  'GastroMind Demo - Sede Norte',          'Mariscos',         'kg',        6.000,  3.000, 24.00),
    (4,  'GastroMind Demo - Sede Norte',          'Huevo',            'unidades', 60.000, 30.000,  0.50),
    (5,  'GastroMind Demo - Sede Norte',          'Sillao',           'l',         2.000,  1.000,  8.50),
    (6,  'GastroMind Demo - Sede Norte',          'Leche evaporada',  'l',         5.000,  2.000,  6.50),
    (7,  'GastroMind Demo - Sede Norte',          'Azúcar',           'kg',        6.000,  2.000,  4.00),
    (8,  'GastroMind Demo - Sede Norte',          'Maíz morado',      'kg',        3.000,  1.000,  7.00),
    (9,  'GastroMind Demo - Pollería La Brasa',   'Corazón de res',   'kg',        8.000,  3.000, 14.00),
    (10, 'GastroMind Demo - Pollería La Brasa',   'Ají panca',        'kg',        1.500,  0.500, 14.00),
    (11, 'GastroMind Demo - Pollería La Brasa',   'Vinagre',          'l',         2.000,  1.000,  5.00),
    (12, 'GastroMind Demo - Pollería La Brasa',   'Huevo',            'unidades', 60.000, 30.000,  0.50),
    (13, 'GastroMind Demo - Chifa Dragón Dorado', 'Carne de res',     'kg',       10.000,  4.000, 32.00),
    (14, 'GastroMind Demo - Chifa Dragón Dorado', 'Maíz morado',      'kg',        3.000,  1.000,  7.00),
    (15, 'GastroMind Demo - Parrillas El Carbón', 'Tomate',           'kg',        4.000,  2.000,  4.50),
    (16, 'GastroMind Demo - Parrillas El Carbón', 'Limón',            'kg',        5.000,  2.000,  4.20)
) AS v(orden, restaurante, nombre, unidad, stock, minimo, costo)
JOIN restaurante r ON r.nombre = v.restaurante
WHERE NOT EXISTS (SELECT 1 FROM ingrediente i WHERE i.restaurante_id = r.id AND i.nombre = v.nombre)
ORDER BY v.orden;

-- Proveedores nuevos (datos inventados, dominio .demo) y sus precios.
INSERT INTO proveedor (restaurante_id, nombre, contacto)
SELECT r.id, v.nombre, v.contacto
FROM (VALUES
    (1, 'GastroMind Demo - Sede Norte',        'Distribuidora La Norteña', 'ventas@lanortena.demo · 01 555 0230'),
    (2, 'GastroMind Demo - Pollería La Brasa', 'Frigorífico Santa Lucía',  'Sr. Ccahuana · 955 318 604')
) AS v(orden, restaurante, nombre, contacto)
JOIN restaurante r ON r.nombre = v.restaurante
WHERE NOT EXISTS (SELECT 1 FROM proveedor p WHERE p.restaurante_id = r.id AND p.nombre = v.nombre)
ORDER BY v.orden;

INSERT INTO proveedor_insumo (proveedor_id, ingrediente_id, precio_unitario, tiempo_entrega_dias, flete)
SELECT p.id, i.id, v.precio, v.dias, v.flete
FROM (VALUES
    ('GastroMind Demo - Sede Norte',          'Pescados del Litoral',                'Mariscos',        23.50, 0, 0.00),
    ('GastroMind Demo - Sede Norte',          'Mercado Modelo - Puesto 3',           'Papa amarilla',    2.70, 1, 0.00),
    ('GastroMind Demo - Sede Norte',          'Mercado Modelo - Puesto 3',           'Ají amarillo',    11.60, 1, 0.00),
    ('GastroMind Demo - Sede Norte',          'Distribuidora La Norteña',            'Huevo',            0.47, 2, 5.00),
    ('GastroMind Demo - Sede Norte',          'Distribuidora La Norteña',            'Sillao',           8.20, 2, 5.00),
    ('GastroMind Demo - Sede Norte',          'Distribuidora La Norteña',            'Leche evaporada',  6.20, 2, 5.00),
    ('GastroMind Demo - Sede Norte',          'Distribuidora La Norteña',            'Azúcar',           3.85, 2, 5.00),
    ('GastroMind Demo - Sede Norte',          'Distribuidora La Norteña',            'Maíz morado',      6.70, 2, 5.00),
    ('GastroMind Demo - Sede Norte',          'Distribuidora La Norteña',            'Arroz',            3.70, 2, 5.00),
    ('GastroMind Demo - Pollería La Brasa',   'Frigorífico Santa Lucía',             'Corazón de res',  13.60, 1, 4.00),
    ('GastroMind Demo - Pollería La Brasa',   'Frigorífico Santa Lucía',             'Pollo',            9.60, 1, 4.00),
    ('GastroMind Demo - Pollería La Brasa',   'Mercado Mayorista - Puesto 22',       'Ají panca',       13.50, 1, 0.00),
    ('GastroMind Demo - Pollería La Brasa',   'Abarrotes y Carbón Don Pepe',         'Vinagre',          4.80, 1, 0.00),
    ('GastroMind Demo - Pollería La Brasa',   'Avícola San Fernando - Distribuidor', 'Huevo',            0.46, 1, 0.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Mercado Central - Puesto 40',         'Carne de res',    31.00, 1, 0.00),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Mercado Central - Puesto 40',         'Maíz morado',      6.80, 1, 0.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Mercado Mayorista - Puesto 31',       'Tomate',           4.40, 1, 0.00),
    ('GastroMind Demo - Parrillas El Carbón', 'Mercado Mayorista - Puesto 31',       'Limón',            4.05, 1, 0.00)
) AS v(restaurante, proveedor, insumo, precio, dias, flete)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN proveedor p ON p.restaurante_id = r.id AND p.nombre = v.proveedor
JOIN ingrediente i ON i.restaurante_id = r.id AND i.nombre = v.insumo
WHERE NOT EXISTS (SELECT 1 FROM proveedor_insumo x WHERE x.proveedor_id = p.id AND x.ingrediente_id = i.id);

-- Categorías nuevas.
INSERT INTO categoria (restaurante_id, nombre)
SELECT r.id, v.nombre
FROM (VALUES
    (1, 'GastroMind Demo - Sede Norte',        'Postres'),
    (2, 'GastroMind Demo - Pollería La Brasa', 'Platos de fondo')
) AS v(orden, restaurante, nombre)
JOIN restaurante r ON r.nombre = v.restaurante
WHERE NOT EXISTS (SELECT 1 FROM categoria c WHERE c.restaurante_id = r.id AND c.nombre = v.nombre)
ORDER BY v.orden;

-- Platillos nuevos. Todos tienen foto en la web y en la app (se asocia por el inicio del nombre).
INSERT INTO producto (categoria_id, nombre, precio, requiere_receta)
SELECT c.id, v.nombre, v.precio, v.receta
FROM (VALUES
    (1,  'GastroMind Demo - Sede Norte',          'Entradas',             'Causa limeña de pescado',  22.00, TRUE),
    (2,  'GastroMind Demo - Sede Norte',          'Entradas',             'Ceviche mixto',            42.00, TRUE),
    (3,  'GastroMind Demo - Sede Norte',          'Fondos',               'Arroz chaufa de mariscos', 34.00, TRUE),
    (4,  'GastroMind Demo - Sede Norte',          'Postres',              'Suspiro limeño',           10.00, TRUE),
    (5,  'GastroMind Demo - Sede Norte',          'Postres',              'Mazamorra morada',          8.00, TRUE),
    (6,  'GastroMind Demo - Sede Norte',          'Postres',              'Arroz con leche',           8.00, TRUE),
    (7,  'GastroMind Demo - Sede Norte',          'Bebidas',              'Inca Kola 1 L',             9.00, FALSE),
    (8,  'GastroMind Demo - Sede Norte',          'Bebidas',              'Agua mineral',              4.00, FALSE),
    (9,  'GastroMind Demo - Sede Norte',          'Bebidas',              'Cerveza 620 ml',           12.00, FALSE),
    (10, 'GastroMind Demo - Pollería La Brasa',   'A la brasa',           'Pollo a la brasa (1/8)',   14.00, TRUE),
    (11, 'GastroMind Demo - Pollería La Brasa',   'Piqueos',              'Anticuchos de corazón',    20.00, TRUE),
    (12, 'GastroMind Demo - Pollería La Brasa',   'Platos de fondo',      'Chaufa de pollo',          18.00, TRUE),
    (13, 'GastroMind Demo - Pollería La Brasa',   'Bebidas',              'Limonada (jarra)',         14.00, TRUE),
    (14, 'GastroMind Demo - Pollería La Brasa',   'Bebidas',              'Agua mineral',              4.00, FALSE),
    (15, 'GastroMind Demo - Pollería La Brasa',   'Bebidas',              'Cerveza 620 ml',           12.00, FALSE),
    (16, 'GastroMind Demo - Pollería La Brasa',   'Postres',              'Mazamorra morada',          8.00, TRUE),
    (17, 'GastroMind Demo - Chifa Dragón Dorado', 'Arroces y tallarines', 'Arroz chaufa especial',    26.00, TRUE),
    (18, 'GastroMind Demo - Chifa Dragón Dorado', 'Arroces y tallarines', 'Tallarín saltado de carne', 28.00, TRUE),
    (19, 'GastroMind Demo - Chifa Dragón Dorado', 'Arroces y tallarines', 'Chaufa de cerdo',          22.00, TRUE),
    (20, 'GastroMind Demo - Chifa Dragón Dorado', 'Bebidas',              'Chicha morada (jarra)',    12.00, TRUE),
    (21, 'GastroMind Demo - Chifa Dragón Dorado', 'Bebidas',              'Agua mineral',              4.00, FALSE),
    (22, 'GastroMind Demo - Chifa Dragón Dorado', 'Bebidas',              'Cerveza 620 ml',           12.00, FALSE),
    (23, 'GastroMind Demo - Parrillas El Carbón', 'Anticuchería',         'Anticuchos de pollo',      18.00, TRUE),
    (24, 'GastroMind Demo - Parrillas El Carbón', 'Parrillas',            'Bife ancho',               52.00, TRUE),
    (25, 'GastroMind Demo - Parrillas El Carbón', 'Acompañamientos',      'Ensalada fresca',          10.00, TRUE),
    (26, 'GastroMind Demo - Parrillas El Carbón', 'Acompañamientos',      'Papas fritas',             10.00, TRUE),
    (27, 'GastroMind Demo - Parrillas El Carbón', 'Bebidas',              'Limonada (jarra)',         14.00, TRUE),
    (28, 'GastroMind Demo - Parrillas El Carbón', 'Bebidas',              'Inca Kola 1 L',             9.00, FALSE),
    (29, 'GastroMind Demo - Parrillas El Carbón', 'Bebidas',              'Agua mineral',              4.00, FALSE)
) AS v(orden, restaurante, categoria, nombre, precio, receta)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN categoria c ON c.restaurante_id = r.id AND c.nombre = v.categoria
WHERE NOT EXISTS (SELECT 1 FROM producto p JOIN categoria x ON x.id = p.categoria_id
                  WHERE x.restaurante_id = r.id AND p.nombre = v.nombre)
ORDER BY v.orden;

-- Recetas de los platillos nuevos (cantidad por porción, en la unidad del insumo).
INSERT INTO receta_detalle (producto_id, ingrediente_id, cantidad_requerida)
SELECT p.id, i.id, v.cantidad
FROM (VALUES
    ('GastroMind Demo - Sede Norte',          'Causa limeña de pescado',   'Papa amarilla',      0.200),
    ('GastroMind Demo - Sede Norte',          'Causa limeña de pescado',   'Pescado',            0.080),
    ('GastroMind Demo - Sede Norte',          'Causa limeña de pescado',   'Limón',              0.020),
    ('GastroMind Demo - Sede Norte',          'Causa limeña de pescado',   'Ají amarillo',       0.015),
    ('GastroMind Demo - Sede Norte',          'Causa limeña de pescado',   'Aceite vegetal',     0.020),
    ('GastroMind Demo - Sede Norte',          'Ceviche mixto',             'Pescado',            0.150),
    ('GastroMind Demo - Sede Norte',          'Ceviche mixto',             'Mariscos',           0.120),
    ('GastroMind Demo - Sede Norte',          'Ceviche mixto',             'Limón',              0.150),
    ('GastroMind Demo - Sede Norte',          'Ceviche mixto',             'Cebolla roja',       0.080),
    ('GastroMind Demo - Sede Norte',          'Ceviche mixto',             'Ají limo',           0.010),
    ('GastroMind Demo - Sede Norte',          'Ceviche mixto',             'Camote',             0.150),
    ('GastroMind Demo - Sede Norte',          'Arroz chaufa de mariscos',  'Arroz',              0.250),
    ('GastroMind Demo - Sede Norte',          'Arroz chaufa de mariscos',  'Mariscos',           0.150),
    ('GastroMind Demo - Sede Norte',          'Arroz chaufa de mariscos',  'Huevo',              1.000),
    ('GastroMind Demo - Sede Norte',          'Arroz chaufa de mariscos',  'Sillao',             0.020),
    ('GastroMind Demo - Sede Norte',          'Arroz chaufa de mariscos',  'Aceite vegetal',     0.030),
    ('GastroMind Demo - Sede Norte',          'Suspiro limeño',            'Leche evaporada',    0.120),
    ('GastroMind Demo - Sede Norte',          'Suspiro limeño',            'Azúcar',             0.060),
    ('GastroMind Demo - Sede Norte',          'Suspiro limeño',            'Huevo',              1.000),
    ('GastroMind Demo - Sede Norte',          'Mazamorra morada',          'Maíz morado',        0.060),
    ('GastroMind Demo - Sede Norte',          'Mazamorra morada',          'Azúcar',             0.040),
    ('GastroMind Demo - Sede Norte',          'Arroz con leche',           'Arroz',              0.050),
    ('GastroMind Demo - Sede Norte',          'Arroz con leche',           'Leche evaporada',    0.100),
    ('GastroMind Demo - Sede Norte',          'Arroz con leche',           'Azúcar',             0.040),
    ('GastroMind Demo - Pollería La Brasa',   'Pollo a la brasa (1/8)',    'Pollo',              0.225),
    ('GastroMind Demo - Pollería La Brasa',   'Pollo a la brasa (1/8)',    'Papa blanca',        0.200),
    ('GastroMind Demo - Pollería La Brasa',   'Pollo a la brasa (1/8)',    'Carbón',             0.100),
    ('GastroMind Demo - Pollería La Brasa',   'Pollo a la brasa (1/8)',    'Aceite vegetal',     0.030),
    ('GastroMind Demo - Pollería La Brasa',   'Pollo a la brasa (1/8)',    'Lechuga',            0.030),
    ('GastroMind Demo - Pollería La Brasa',   'Anticuchos de corazón',     'Corazón de res',     0.200),
    ('GastroMind Demo - Pollería La Brasa',   'Anticuchos de corazón',     'Ají panca',          0.020),
    ('GastroMind Demo - Pollería La Brasa',   'Anticuchos de corazón',     'Vinagre',            0.020),
    ('GastroMind Demo - Pollería La Brasa',   'Anticuchos de corazón',     'Papa blanca',        0.150),
    ('GastroMind Demo - Pollería La Brasa',   'Anticuchos de corazón',     'Carbón',             0.100),
    ('GastroMind Demo - Pollería La Brasa',   'Chaufa de pollo',           'Arroz',              0.250),
    ('GastroMind Demo - Pollería La Brasa',   'Chaufa de pollo',           'Pollo',              0.100),
    ('GastroMind Demo - Pollería La Brasa',   'Chaufa de pollo',           'Huevo',              1.000),
    ('GastroMind Demo - Pollería La Brasa',   'Chaufa de pollo',           'Aceite vegetal',     0.030),
    ('GastroMind Demo - Pollería La Brasa',   'Limonada (jarra)',          'Limón',              0.200),
    ('GastroMind Demo - Pollería La Brasa',   'Limonada (jarra)',          'Azúcar',             0.100),
    ('GastroMind Demo - Pollería La Brasa',   'Mazamorra morada',          'Maíz morado',        0.060),
    ('GastroMind Demo - Pollería La Brasa',   'Mazamorra morada',          'Azúcar',             0.040),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Arroz chaufa especial',     'Arroz',              0.250),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Arroz chaufa especial',     'Pollo',              0.080),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Arroz chaufa especial',     'Cerdo',              0.060),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Arroz chaufa especial',     'Huevo',              1.000),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Arroz chaufa especial',     'Sillao',             0.020),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Arroz chaufa especial',     'Aceite vegetal',     0.030),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Arroz chaufa especial',     'Cebolla china',      0.030),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Tallarín saltado de carne', 'Carne de res',       0.150),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Tallarín saltado de carne', 'Fideos chinos',      0.200),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Tallarín saltado de carne', 'Sillao',             0.030),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Tallarín saltado de carne', 'Aceite vegetal',     0.030),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Tallarín saltado de carne', 'Pimiento',           0.050),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Tallarín saltado de carne', 'Cebolla china',      0.030),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Chaufa de cerdo',           'Arroz',              0.250),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Chaufa de cerdo',           'Cerdo',              0.120),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Chaufa de cerdo',           'Huevo',              1.000),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Chaufa de cerdo',           'Sillao',             0.020),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Chaufa de cerdo',           'Aceite vegetal',     0.030),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Chicha morada (jarra)',     'Maíz morado',        0.150),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Chicha morada (jarra)',     'Azúcar',             0.100),
    ('GastroMind Demo - Chifa Dragón Dorado', 'Chicha morada (jarra)',     'Limón',              0.020),
    ('GastroMind Demo - Parrillas El Carbón', 'Anticuchos de pollo',       'Pollo',              0.200),
    ('GastroMind Demo - Parrillas El Carbón', 'Anticuchos de pollo',       'Ají panca',          0.020),
    ('GastroMind Demo - Parrillas El Carbón', 'Anticuchos de pollo',       'Vinagre',            0.020),
    ('GastroMind Demo - Parrillas El Carbón', 'Anticuchos de pollo',       'Papa amarilla',      0.150),
    ('GastroMind Demo - Parrillas El Carbón', 'Anticuchos de pollo',       'Carbón',             0.120),
    ('GastroMind Demo - Parrillas El Carbón', 'Bife ancho',                'Carne de res',       0.400),
    ('GastroMind Demo - Parrillas El Carbón', 'Bife ancho',                'Carbón',             0.200),
    ('GastroMind Demo - Parrillas El Carbón', 'Bife ancho',                'Papa amarilla',      0.250),
    ('GastroMind Demo - Parrillas El Carbón', 'Bife ancho',                'Lechuga',            0.050),
    ('GastroMind Demo - Parrillas El Carbón', 'Ensalada fresca',           'Lechuga',            0.120),
    ('GastroMind Demo - Parrillas El Carbón', 'Ensalada fresca',           'Tomate',             0.080),
    ('GastroMind Demo - Parrillas El Carbón', 'Ensalada fresca',           'Limón',              0.020),
    ('GastroMind Demo - Parrillas El Carbón', 'Papas fritas',              'Papa amarilla',      0.350),
    ('GastroMind Demo - Parrillas El Carbón', 'Papas fritas',              'Aceite vegetal',     0.060),
    ('GastroMind Demo - Parrillas El Carbón', 'Limonada (jarra)',          'Limón',              0.200),
    ('GastroMind Demo - Parrillas El Carbón', 'Limonada (jarra)',          'Azúcar',             0.100)
) AS v(restaurante, producto, insumo, cantidad)
JOIN restaurante r ON r.nombre = v.restaurante
JOIN categoria c ON c.restaurante_id = r.id
JOIN producto p ON p.categoria_id = c.id AND p.nombre = v.producto
JOIN ingrediente i ON i.restaurante_id = r.id AND i.nombre = v.insumo
WHERE NOT EXISTS (SELECT 1 FROM receta_detalle d WHERE d.producto_id = p.id AND d.ingrediente_id = i.id);

-- Norte: más personal (misma clave y PIN de demo) y la terraza.
INSERT INTO empleado (restaurante_id, rol_id, nombre_completo, correo, password_hash, pin_acceso, estado, fecha_registro)
SELECT r.id, (SELECT id FROM rol WHERE nombre = v.rol), v.nombre, v.correo,
       '$2a$10$cahPqSeDX3.MH6ROtNPAc.rFurkPmsdPwS1wnxF94RZIrb/F5inba',
       '$2a$10$JDTxOinYerLvb2WZoyCG.Orj0XS6DCd4/xYwUoih993A8xQpnSR46', 'ACTIVO', NOW() - v.hace
FROM (VALUES
    (1, 'MOZO',     'Andrea Flores Ruiz',     'andrea.flores@gastromind.demo',   INTERVAL '84 days'),
    (2, 'MOZO',     'Renzo Gutiérrez Soto',   'renzo.gutierrez@gastromind.demo', INTERVAL '80 days'),
    (3, 'MOZO',     'Milagros Ccori Huamán',  'milagros.ccori@gastromind.demo',  INTERVAL '60 days'),
    (4, 'COCINERO', 'Julio Navarro Peña',     'julio.navarro@gastromind.demo',   INTERVAL '84 days')
) AS v(orden, rol, nombre, correo, hace)
JOIN restaurante r ON r.nombre = 'GastroMind Demo - Sede Norte'
WHERE NOT EXISTS (SELECT 1 FROM empleado e WHERE e.correo = v.correo)
ORDER BY v.orden;

INSERT INTO mesa (restaurante_id, numero, estado, capacidad, zona)
SELECT r.id, v.numero, 'LIBRE', v.capacidad, 'Terraza'
FROM (VALUES (6, 4), (7, 4), (8, 6)) AS v(numero, capacidad)
JOIN restaurante r ON r.nombre = 'GastroMind Demo - Sede Norte'
WHERE NOT EXISTS (SELECT 1 FROM mesa m WHERE m.restaurante_id = r.id AND m.numero = v.numero)
ORDER BY v.numero;

-- Ventas: pedidos cerrados de las últimas 12 semanas, de hoy y del mismo tramo del año pasado, en las
-- 5 sedes. Cada día tiene una cantidad fija según el día de la semana (más el viernes y el sábado) y el
-- tamaño de la sede; el primer platillo de cada pedido es un plato con receta y los demás, cualquier
-- platillo activo de la carta (los primeros de la carta salen más). Solo se cargan una vez por sede:
-- si la sede ya tiene pedidos de hace más de 300 días, este bloque no la toca.
DO $$
DECLARE
    s RECORD;
BEGIN
    CREATE TEMP TABLE seed_pedido_0212 (id BIGINT PRIMARY KEY, restaurante_id BIGINT, orden INT) ON COMMIT DROP;
    FOR s IN
        SELECT r.id AS restaurante_id, v.orden, v.factor,
               (SELECT array_agg(e.id ORDER BY e.id) FROM empleado e JOIN rol ro ON ro.id = e.rol_id
                WHERE e.restaurante_id = r.id AND ro.nombre = 'MOZO' AND e.estado = 'ACTIVO') AS mozos,
               (SELECT array_agg(m.id ORDER BY m.numero) FROM mesa m WHERE m.restaurante_id = r.id) AS mesas
        FROM (VALUES
            (1, 'GastroMind Demo - Sede Central',        1.0),
            (2, 'GastroMind Demo - Sede Norte',          0.7),
            (3, 'GastroMind Demo - Pollería La Brasa',   1.1),
            (4, 'GastroMind Demo - Chifa Dragón Dorado', 1.0),
            (5, 'GastroMind Demo - Parrillas El Carbón', 0.9)
        ) AS v(orden, nombre, factor)
        JOIN restaurante r ON r.nombre = v.nombre
        WHERE NOT EXISTS (SELECT 1 FROM pedido p JOIN mesa m ON m.id = p.mesa_id
                          WHERE m.restaurante_id = r.id AND p.fecha_registro < NOW() - INTERVAL '300 days')
        ORDER BY v.orden
    LOOP
        WITH dias AS (
            -- 1 a 84: últimas 12 semanas. 352 a 365: diciembre del año pasado (~30 % más). 366 a 428: antes.
            SELECT d, date_trunc('day', NOW()) - d * INTERVAL '1 day' AS dia,
                   CASE WHEN d <= 365 THEN 1.0 ELSE 0.75 END AS periodo
            FROM generate_series(1, 428) AS d
            WHERE d <= 84 OR d >= 352
        ), turnos AS (
            SELECT d, i,
                   di.dia + make_interval(mins => CASE WHEN i % 5 < 3 THEN 720 + (i * 37 + d * 11) % 210
                                                       ELSE 1140 + (i * 41 + d * 7) % 210 END) AS fecha
            FROM dias di
            CROSS JOIN LATERAL generate_series(1, GREATEST(0, ROUND(
                (ARRAY[8, 8, 9, 10, 15, 17, 12])[EXTRACT(ISODOW FROM di.dia)::INT] * s.factor * di.periodo
            )::INT + (d * 7 + s.orden) % 3 - 1)) AS i
            UNION ALL
            -- Hoy: algunos pedidos ya cerrados desde las 11:30 (si la base se crea antes, no hay ninguno).
            SELECT 0, i, NOW() - make_interval(mins => 20 + i * 45)
            FROM generate_series(1, ROUND(5 * s.factor)::INT) AS i
            WHERE NOW() - make_interval(mins => 20 + i * 45) >= date_trunc('day', NOW()) + INTERVAL '11 hours 30 minutes'
        ), nuevos AS (
            INSERT INTO pedido (mesa_id, empleado_id, estado, fecha_registro)
            SELECT s.mesas[1 + (t.d * 7 + t.i * 3) % array_length(s.mesas, 1)],
                   s.mozos[1 + (t.d + t.i) % array_length(s.mozos, 1)], 'CERRADO', t.fecha
            FROM turnos t
            ORDER BY t.fecha
            RETURNING id
        )
        INSERT INTO seed_pedido_0212 (id, restaurante_id, orden)
        SELECT id, s.restaurante_id, s.orden FROM nuevos;
    END LOOP;

    -- Platillos de cada pedido (servidos): de 1 a 4 líneas.
    INSERT INTO pedido_detalle (pedido_id, producto_id, cantidad, estado)
    SELECT x.pedido_id, x.producto_id, SUM(x.cantidad), 'SERVIDO'
    FROM (
        SELECT n.id AS pedido_id,
               CASE WHEN j = 1 THEN c.platos[1 + FLOOR(array_length(c.platos, 1) * POWER(h.u, 1.3))::INT]
                    ELSE c.todos[1 + FLOOR(array_length(c.todos, 1) * POWER(h.u, 1.4))::INT] END AS producto_id,
               CASE WHEN j = 1 THEN 1 + (n.id % 3 = 0)::INT ELSE 1 + ((n.id + j * 3) % 7 = 0)::INT END AS cantidad
        FROM seed_pedido_0212 n
        JOIN LATERAL (
            SELECT array_agg(p.id ORDER BY p.id) FILTER (WHERE p.requiere_receta) AS platos,
                   array_agg(p.id ORDER BY p.id) AS todos
            FROM producto p JOIN categoria cc ON cc.id = p.categoria_id
            WHERE cc.restaurante_id = n.restaurante_id AND p.estado = 'ACTIVO'
        ) c ON TRUE
        CROSS JOIN LATERAL generate_series(1, 1 + (n.id % 3)::INT + (n.id % 5 = 0)::INT) AS j
        CROSS JOIN LATERAL (SELECT ((n.id * 7919 + j * 104729 + n.orden * 31) % 1000) / 1000.0 AS u) h
    ) x
    GROUP BY x.pedido_id, x.producto_id;

    -- Consumo de esos pedidos por insumo y semana: base de las compras y mermas de abajo.
    CREATE TEMP TABLE seed_consumo_0212 ON COMMIT DROP AS
    SELECT n.restaurante_id, n.orden, rd.ingrediente_id, date_trunc('week', p.fecha_registro) AS semana,
           SUM(pd.cantidad * rd.cantidad_requerida) AS consumo, MIN(p.fecha_registro) AS primera_venta
    FROM seed_pedido_0212 n
    JOIN pedido p ON p.id = n.id
    JOIN pedido_detalle pd ON pd.pedido_id = p.id
    JOIN producto pr ON pr.id = pd.producto_id AND pr.requiere_receta
    JOIN receta_detalle rd ON rd.producto_id = pd.producto_id
    GROUP BY n.restaurante_id, n.orden, rd.ingrediente_id, date_trunc('week', p.fecha_registro);

    -- HU-14: una compra por insumo y semana (~95 % del consumo), del proveedor más barato, recibida por
    -- un almacenero de la sede antes de la primera venta de la semana. Ya consumidas: sin vencimiento.
    INSERT INTO registro_ingreso_proveedor
        (empleado_id, proveedor_id, ingrediente_id, lote, fecha_vencimiento, cantidad_recibida, costo_total, fecha_registro)
    SELECT a.almaceneros[1 + EXTRACT(WEEK FROM c.semana)::INT % array_length(a.almaceneros, 1)],
           COALESCE(pv.proveedor_id, (SELECT MIN(id) FROM proveedor WHERE restaurante_id = c.restaurante_id)),
           c.ingrediente_id, 'S' || to_char(c.semana, 'IYYY-IW'), NULL, q.cantidad,
           ROUND(q.cantidad * COALESCE(pv.precio_unitario, i.costo_unitario), 2),
           c.primera_venta - INTERVAL '2 hours'
    FROM seed_consumo_0212 c
    JOIN ingrediente i ON i.id = c.ingrediente_id
    CROSS JOIN LATERAL (SELECT CASE WHEN i.unidad_medida = 'unidades' THEN ROUND(c.consumo * 0.95)
                                    ELSE ROUND(c.consumo * 0.95, 3) END AS cantidad) q
    JOIN LATERAL (
        SELECT array_agg(e.id ORDER BY e.id) AS almaceneros
        FROM empleado e JOIN rol ro ON ro.id = e.rol_id
        WHERE e.restaurante_id = c.restaurante_id AND ro.nombre = 'ALMACENERO' AND e.estado = 'ACTIVO'
    ) a ON TRUE
    LEFT JOIN LATERAL (
        SELECT pi.proveedor_id, pi.precio_unitario FROM proveedor_insumo pi
        WHERE pi.ingrediente_id = c.ingrediente_id ORDER BY pi.precio_unitario, pi.proveedor_id LIMIT 1
    ) pv ON TRUE
    WHERE q.cantidad > 0;

    -- HU-17 / HU-19: dos mermas por semana en cada sede (últimas 12 semanas), sobre insumos que se usaron
    -- esa semana, con motivos que van rotando, registradas por un cocinero de la sede.
    INSERT INTO registro_merma (empleado_id, ingrediente_id, cantidad, motivo_id, fecha_registro)
    SELECT k.cocineros[1 + (x.rk + x.nsem) % array_length(k.cocineros, 1)], x.ingrediente_id,
           CASE WHEN i.unidad_medida = 'unidades' THEN GREATEST(ROUND(x.consumo * 0.04), 1)
                ELSE GREATEST(ROUND(x.consumo * 0.04, 3), 0.050) END,
           mm.id, LEAST(x.semana + INTERVAL '3 days 22 hours', NOW() - INTERVAL '1 hour')
    FROM (
        SELECT c.*, EXTRACT(WEEK FROM c.semana)::INT AS nsem,
               ROW_NUMBER() OVER (PARTITION BY c.restaurante_id, c.semana ORDER BY c.consumo DESC, c.ingrediente_id) AS rk
        FROM seed_consumo_0212 c
        WHERE c.semana >= date_trunc('week', NOW()) - INTERVAL '12 weeks'
    ) x
    JOIN ingrediente i ON i.id = x.ingrediente_id
    JOIN LATERAL (
        SELECT array_agg(e.id ORDER BY e.id) AS cocineros
        FROM empleado e JOIN rol ro ON ro.id = e.rol_id
        WHERE e.restaurante_id = x.restaurante_id AND ro.nombre = 'COCINERO' AND e.estado = 'ACTIVO'
    ) k ON TRUE
    JOIN motivo_merma mm ON mm.es_global AND mm.nombre =
         (ARRAY['VENCIDO', 'QUEMADO', 'DERRAMADO', 'MAL_MANEJO', 'SOBRANTE', 'PLATO_ANULADO'])[1 + (x.nsem + x.rk + x.orden) % 6]
    WHERE x.rk IN (1 + x.nsem % 3, 4 + x.nsem % 4);
END $$;

-- HU-15: kardex de la demo. Movimientos de cada compra, de cada platillo servido (receta x cantidad,
-- lo registra el cocinero de la sede) y de cada merma, más un saldo inicial (AJUSTE) que hace que la
-- suma dé el stock_actual. El saldo de cada fila es la suma acumulada, en orden de fecha.
-- Si la migración 005 ya puso un saldo inicial automático en un insumo que ahora tiene historia,
-- se reemplaza por el kardex completo. Un insumo con movimientos reales no se toca.
WITH demo AS (
    SELECT i.id AS ingrediente_id, i.stock_actual
    FROM ingrediente i
    JOIN restaurante r ON r.id = i.restaurante_id
    WHERE r.nombre LIKE 'GastroMind Demo - %'   -- las 5 sedes de la demo
), operaciones AS (
    SELECT x.ingrediente_id, 'INGRESO' AS tipo, x.cantidad_recibida AS cantidad, x.empleado_id,
           NULL::BIGINT AS pedido_detalle_id, x.id AS registro_ingreso_id, NULL::BIGINT AS registro_merma_id,
           x.fecha_registro AS fecha
    FROM registro_ingreso_proveedor x JOIN demo d ON d.ingrediente_id = x.ingrediente_id
    UNION ALL
    SELECT rd.ingrediente_id, 'CONSUMO', -(pd.cantidad * rd.cantidad_requerida),
           (SELECT MIN(e.id) FROM empleado e JOIN rol ro ON ro.id = e.rol_id
            WHERE e.restaurante_id = m.restaurante_id AND ro.nombre = 'COCINERO' AND e.estado = 'ACTIVO'),
           pd.id, NULL, NULL, p.fecha_registro + INTERVAL '40 minutes'
    FROM pedido_detalle pd
    JOIN pedido p ON p.id = pd.pedido_id
    JOIN mesa m ON m.id = p.mesa_id
    JOIN producto pr ON pr.id = pd.producto_id AND pr.requiere_receta
    JOIN receta_detalle rd ON rd.producto_id = pd.producto_id
    JOIN demo d ON d.ingrediente_id = rd.ingrediente_id
    WHERE pd.estado = 'SERVIDO'
    UNION ALL
    SELECT x.ingrediente_id, 'MERMA', -x.cantidad, x.empleado_id, NULL, NULL, x.id, x.fecha_registro
    FROM registro_merma x JOIN demo d ON d.ingrediente_id = x.ingrediente_id
), borrado AS (
    DELETE FROM movimiento_inventario mi
    WHERE mi.tipo = 'AJUSTE' AND mi.empleado_id IS NULL
      AND mi.ingrediente_id IN (SELECT ingrediente_id FROM operaciones)
      AND (SELECT COUNT(*) FROM movimiento_inventario y WHERE y.ingrediente_id = mi.ingrediente_id) = 1
    RETURNING mi.ingrediente_id
), pendientes AS (
    -- Insumos de la demo sin movimientos (o cuyo único movimiento era el saldo automático que se acaba de borrar)
    SELECT d.ingrediente_id, d.stock_actual
    FROM demo d
    WHERE d.ingrediente_id IN (SELECT ingrediente_id FROM borrado)
       OR NOT EXISTS (SELECT 1 FROM movimiento_inventario y WHERE y.ingrediente_id = d.ingrediente_id)
), inicial AS (
    SELECT pe.ingrediente_id, 'AJUSTE' AS tipo,
           pe.stock_actual - COALESCE(SUM(o.cantidad), 0) AS cantidad,
           NULL::BIGINT AS empleado_id, NULL::BIGINT AS pedido_detalle_id,
           NULL::BIGINT AS registro_ingreso_id, NULL::BIGINT AS registro_merma_id,
           COALESCE(MIN(o.fecha), NOW()) - INTERVAL '1 day' AS fecha
    FROM pendientes pe
    LEFT JOIN operaciones o ON o.ingrediente_id = pe.ingrediente_id
    GROUP BY pe.ingrediente_id, pe.stock_actual
), todo AS (
    SELECT i.*, 0 AS orden FROM inicial i WHERE i.cantidad <> 0
    UNION ALL
    SELECT o.*, 1 FROM operaciones o WHERE o.ingrediente_id IN (SELECT ingrediente_id FROM pendientes)
)
INSERT INTO movimiento_inventario
    (ingrediente_id, tipo, cantidad, saldo, empleado_id, pedido_detalle_id, registro_ingreso_id, registro_merma_id, fecha)
SELECT t.ingrediente_id, t.tipo, t.cantidad,
       SUM(t.cantidad) OVER (PARTITION BY t.ingrediente_id ORDER BY t.fecha, t.orden
                             ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW),
       t.empleado_id, t.pedido_detalle_id, t.registro_ingreso_id, t.registro_merma_id, t.fecha
FROM todo t
ORDER BY t.ingrediente_id, t.fecha, t.orden;

COMMIT;
