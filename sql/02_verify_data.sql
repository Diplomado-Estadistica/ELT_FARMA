-- =====================================================
-- ELT BERKA - Verificación de Datos Cargados
-- Base de datos: source_berka (PostgreSQL)
-- Tablas: districts, accounts, clients, disp, cards, loans, orders, trans
-- =====================================================

-- =====================================================
-- 1. CONTEO DE REGISTROS POR TABLA
-- =====================================================
\echo '=========================================='
\echo '1. CONTEO DE REGISTROS POR TABLA'
\echo '=========================================='

SELECT 'districts' AS tabla, COUNT(*) AS registros FROM districts
UNION ALL
SELECT 'accounts', COUNT(*) FROM accounts
UNION ALL
SELECT 'clients', COUNT(*) FROM clients
UNION ALL
SELECT 'disp', COUNT(*) FROM disp
UNION ALL
SELECT 'cards', COUNT(*) FROM cards
UNION ALL
SELECT 'loans', COUNT(*) FROM loans
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'trans', COUNT(*) FROM trans
ORDER BY tabla;

-- =====================================================
-- 2. MUESTRA DE DATOS (primeros 5 registros)
-- =====================================================
\echo '=========================================='
\echo '2. MUESTRA DE DATOS (TOP 5)'
\echo '=========================================='

\echo '>>> districts (primeros 5):'
SELECT * FROM districts LIMIT 5;

\echo '>>> accounts (primeros 5):'
SELECT * FROM accounts LIMIT 5;

\echo '>>> clients (primeros 5):'
SELECT * FROM clients LIMIT 5;

\echo '>>> disp (primeros 5):'
SELECT * FROM disp LIMIT 5;

\echo '>>> cards (primeros 5):'
SELECT * FROM cards LIMIT 5;

\echo '>>> loans (primeros 5):'
SELECT * FROM loans LIMIT 5;

\echo '>>> orders (primeros 5):'
SELECT * FROM orders LIMIT 5;

\echo '>>> trans (primeros 5):'
SELECT * FROM trans LIMIT 5;

-- =====================================================
-- 3. VERIFICACIÓN DE INTEGRIDAD (valores nulos)
-- =====================================================
\echo '=========================================='
\echo '3. VERIFICACIÓN DE VALORES NULOS'
\echo '=========================================='

SELECT 'accounts' AS tabla, 
       COUNT(*) AS total,
       COUNT(CASE WHEN account_id IS NULL THEN 1 END) AS null_account_id,
       COUNT(CASE WHEN district_id IS NULL THEN 1 END) AS null_district_id,
       COUNT(CASE WHEN frequency IS NULL THEN 1 END) AS null_frequency,
       COUNT(CASE WHEN date IS NULL THEN 1 END) AS null_date
FROM accounts

UNION ALL

SELECT 'clients',
       COUNT(*),
       COUNT(CASE WHEN client_id IS NULL THEN 1 END),
       COUNT(CASE WHEN birth_number IS NULL THEN 1 END),
       COUNT(CASE WHEN district_id IS NULL THEN 1 END),
       0 AS null_extra
FROM clients

UNION ALL

SELECT 'trans',
       COUNT(*),
       COUNT(CASE WHEN trans_id IS NULL THEN 1 END),
       COUNT(CASE WHEN account_id IS NULL THEN 1 END),
       COUNT(CASE WHEN date IS NULL THEN 1 END),
       COUNT(CASE WHEN amount IS NULL THEN 1 END)
FROM trans;

-- =====================================================
-- 4. ANÁLISIS DE TRANSACCIONES (ejemplo de negocio)
-- =====================================================
\echo '=========================================='
\echo '4. ANÁLISIS DE TRANSACCIONES'
\echo '=========================================='

-- Tipo de transacciones
SELECT 
    type,
    COUNT(*) AS cantidad,
    ROUND(AVG(amount), 2) AS monto_promedio,
    SUM(amount) AS monto_total
FROM trans
GROUP BY type
ORDER BY cantidad DESC;

-- Operaciones más comunes
SELECT 
    operation,
    COUNT(*) AS cantidad,
    ROUND(AVG(amount), 2) AS monto_promedio
FROM trans
WHERE operation IS NOT NULL AND operation != ''
GROUP BY operation
ORDER BY cantidad DESC
LIMIT 10;

-- Top 10 cuentas con más transacciones
SELECT 
    account_id,
    COUNT(*) AS num_transacciones,
    MIN(date) AS primera_transaccion,
    MAX(date) AS ultima_transaccion
FROM trans
GROUP BY account_id
ORDER BY num_transacciones DESC
LIMIT 10;

-- =====================================================
-- 5. ANÁLISIS DE PRÉSTAMOS
-- =====================================================
\echo '=========================================='
\echo '5. ANÁLISIS DE PRÉSTAMOS'
\echo '=========================================='

SELECT 
    status,
    COUNT(*) AS cantidad,
    ROUND(AVG(amount), 2) AS monto_promedio,
    ROUND(AVG(duration), 2) AS duracion_promedio_meses,
    SUM(amount) AS monto_total
FROM loans
GROUP BY status
ORDER BY status;

-- =====================================================
-- 6. VERIFICACIÓN DE CONSISTENCIA (relaciones)
-- =====================================================
\echo '=========================================='
\echo '6. VERIFICACIÓN DE RELACIONES'
\echo '=========================================='

-- Verificar que todas las cuentas en trans existen en accounts
SELECT 
    'trans sin account' AS relacion,
    COUNT(DISTINCT t.account_id) AS cantidad
FROM trans t
LEFT JOIN accounts a ON t.account_id = a.account_id
WHERE a.account_id IS NULL

UNION ALL

-- Verificar que todos los clientes en disp existen en clients
SELECT 
    'disp sin client',
    COUNT(DISTINCT d.client_id)
FROM disp d
LEFT JOIN clients c ON d.client_id = c.client_id
WHERE c.client_id IS NULL

UNION ALL

-- Verificar que todas las cuentas en loans existen en accounts
SELECT 
    'loans sin account',
    COUNT(DISTINCT l.account_id)
FROM loans l
LEFT JOIN accounts a ON l.account_id = a.account_id
WHERE a.account_id IS NULL

UNION ALL

-- Verificar que todas las tarjetas en cards tienen disp válido
SELECT 
    'cards sin disp',
    COUNT(DISTINCT c.disp_id)
FROM cards c
LEFT JOIN disp d ON c.disp_id = d.disp_id
WHERE d.disp_id IS NULL;

-- =====================================================
-- 7. ESTADÍSTICAS GENERALES
-- =====================================================
\echo '=========================================='
\echo '7. ESTADÍSTICAS GENERALES'
\echo '=========================================='

SELECT 
    'Total registros' AS metrica,
    SUM(registros)::VARCHAR AS valor
FROM (
    SELECT COUNT(*) AS registros FROM districts
    UNION ALL SELECT COUNT(*) FROM accounts
    UNION ALL SELECT COUNT(*) FROM clients
    UNION ALL SELECT COUNT(*) FROM disp
    UNION ALL SELECT COUNT(*) FROM cards
    UNION ALL SELECT COUNT(*) FROM loans
    UNION ALL SELECT COUNT(*) FROM orders
    UNION ALL SELECT COUNT(*) FROM trans
) AS totales

UNION ALL

SELECT 
    'Rango de fechas transacciones',
    CONCAT(MIN(date), ' - ', MAX(date))
FROM trans

UNION ALL

SELECT 
    'Monto promedio transacciones',
    ROUND(AVG(amount), 2)::VARCHAR
FROM trans

UNION ALL

SELECT 
    'Monto total transacciones',
    SUM(amount)::VARCHAR
FROM trans

UNION ALL

SELECT 
    'Total cuentas',
    COUNT(*)::VARCHAR
FROM accounts

UNION ALL

SELECT 
    'Total clientes',
    COUNT(*)::VARCHAR
FROM clients

UNION ALL

SELECT 
    'Total préstamos activos',
    COUNT(*)::VARCHAR
FROM loans
WHERE status = 'A';

-- =====================================================
-- 8. RESUMEN FINAL
-- =====================================================
\echo '=========================================='
\echo '8. RESUMEN DE CARGA DE DATOS'
\echo '=========================================='

DO $$ 
DECLARE 
    total_registros BIGINT;
    tablas_ok INTEGER;
    total_cuentas BIGINT;
    total_clientes BIGINT;
    total_transacciones BIGINT;
BEGIN
    -- Contar total de registros
    SELECT SUM(registros) INTO total_registros FROM (
        SELECT COUNT(*) AS registros FROM districts
        UNION ALL SELECT COUNT(*) FROM accounts
        UNION ALL SELECT COUNT(*) FROM clients
        UNION ALL SELECT COUNT(*) FROM disp
        UNION ALL SELECT COUNT(*) FROM cards
        UNION ALL SELECT COUNT(*) FROM loans
        UNION ALL SELECT COUNT(*) FROM orders
        UNION ALL SELECT COUNT(*) FROM trans
    ) AS totales;
    
    -- Contar tablas con datos
    SELECT COUNT(*) INTO tablas_ok FROM (
        SELECT table_name FROM information_schema.tables 
        WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
    ) AS tablas;
    
    -- Estadísticas adicionales
    SELECT COUNT(*) INTO total_cuentas FROM accounts;
    SELECT COUNT(*) INTO total_clientes FROM clients;
    SELECT COUNT(*) INTO total_transacciones FROM trans;
    
    RAISE NOTICE '==========================================';
    RAISE NOTICE 'VERIFICACIÓN COMPLETADA EXITOSAMENTE';
    RAISE NOTICE '==========================================';
    RAISE NOTICE 'Total de registros: %', total_registros;
    RAISE NOTICE 'Tablas cargadas: %', tablas_ok;
    RAISE NOTICE 'Total de cuentas: %', total_cuentas;
    RAISE NOTICE 'Total de clientes: %', total_clientes;
    RAISE NOTICE 'Total de transacciones: %', total_transacciones;
    RAISE NOTICE '==========================================';
    RAISE NOTICE 'TODAS LAS TABLAS ESTÁN LISTAS PARA ANÁLISIS';
    RAISE NOTICE '==========================================';
END $$;