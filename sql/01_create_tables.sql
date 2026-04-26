-- =====================================================
-- ELT BERKA - Creación de Tablas
-- Base de datos: source_berka (PostgreSQL)
-- NOTA: Usando los nombres de tablas existentes
-- =====================================================

-- Eliminar tablas si existen
DROP TABLE IF EXISTS trans CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS loans CASCADE;
DROP TABLE IF EXISTS cards CASCADE;
DROP TABLE IF EXISTS disp CASCADE;
DROP TABLE IF EXISTS clients CASCADE;
DROP TABLE IF EXISTS accounts CASCADE;
DROP TABLE IF EXISTS districts CASCADE;

-- =====================================================
-- 1. TABLA: districts (distritos)
-- =====================================================
CREATE TABLE districts (
    a1 BIGINT,              -- district_id
    a2 VARCHAR(19),         -- district_name
    a3 VARCHAR(15),         -- region
    a4 BIGINT,              -- no_inhabitants
    a5 BIGINT,              -- no_municipalities
    a6 BIGINT,              -- no_cities
    a7 BIGINT,              -- no_urban_inhabitants
    a8 BIGINT,              -- no_rural_inhabitants
    a9 BIGINT,              -- average_salary
    a10 NUMERIC,            -- unemployment_95
    a11 BIGINT,             -- unemployment_96
    a12 VARCHAR(4),         -- no_enterpreneurs
    a13 NUMERIC,            -- committed_crimes_95
    a14 BIGINT,             -- committed_crimes_96
    a15 VARCHAR(5),        
    a16 BIGINT              
);

-- =====================================================
-- 2. TABLA: accounts (cuentas bancarias)
-- =====================================================
CREATE TABLE accounts (
    account_id BIGINT,
    district_id BIGINT,
    frequency VARCHAR(18),
    date VARCHAR(15)        -- Formato YYMMDD como texto
);

-- =====================================================
-- 3. TABLA: clients (clientes)
-- =====================================================
CREATE TABLE clients (
    client_id BIGINT,
    birth_number VARCHAR(15),
    district_id BIGINT
);

-- =====================================================
-- 4. TABLA: disp (disposición cliente-cuenta)
-- =====================================================
CREATE TABLE disp (
    disp_id BIGINT,
    client_id BIGINT,
    account_id BIGINT,
    type VARCHAR(9)         -- 'OWNER' o 'DISPONENT'
);

-- =====================================================
-- 5. TABLA: cards (tarjetas de crédito/débito)
-- =====================================================
CREATE TABLE cards (
    card_id BIGINT,
    disp_id BIGINT,
    type VARCHAR(7),        -- 'classic', 'gold', 'junior'
    issued VARCHAR(15)      -- Fecha emisión (YYMMDD como texto)
);

-- =====================================================
-- 6. TABLA: loans (préstamos)
-- =====================================================
CREATE TABLE loans (
    loan_id BIGINT,
    account_id BIGINT,
    date VARCHAR(15),       -- Fecha concesión (YYMMDD como texto)
    amount BIGINT,
    duration BIGINT,        -- Duración en meses
    payments NUMERIC,       -- Pagos mensuales
    status VARCHAR(1)       -- 'A' (activo), 'B' (pagado), 'C' (incumplido)
);

-- =====================================================
-- 7. TABLA: orders (órdenes de pago)
-- =====================================================
CREATE TABLE orders (
    order_id BIGINT,
    account_id BIGINT,
    bank_to VARCHAR(2),     -- Banco destino (código)
    account_to BIGINT,      -- Cuenta destino
    amount NUMERIC,
    k_symbol VARCHAR(8)     -- Propósito de la transacción
);

-- =====================================================
-- 8. TABLA: trans (transacciones bancarias)
-- =====================================================
CREATE TABLE trans (
    trans_id BIGINT,
    account_id BIGINT,
    date BIGINT,            -- Fecha transacción (YYMMDD como número)
    bank VARCHAR(2),        -- Banco (para transferencias)
    account BIGINT,         -- Cuenta (para transferencias)
    type VARCHAR(20),       -- 'PRIJEM' (ingreso), 'VYDAJ' (egreso)
    operation VARCHAR(50),  -- 'VKLAD' (depósito), 'VYBER' (retiro), etc.
    amount NUMERIC,         -- Monto
    balance NUMERIC,        -- Saldo después de la transacción
    k_symbol VARCHAR(20)    -- Código de transacción
);

-- =====================================================
-- VERIFICACIÓN
-- =====================================================
DO $$ 
BEGIN
    RAISE NOTICE '==========================================';
    RAISE NOTICE 'TABLAS CREADAS EXITOSAMENTE';
    RAISE NOTICE '==========================================';
    RAISE NOTICE 'Tablas creadas: districts, accounts, clients, disp, cards, loans, orders, trans';
    RAISE NOTICE '==========================================';
END $$;

-- Mostrar lista de tablas creadas
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
  AND table_type = 'BASE TABLE'
ORDER BY table_name;