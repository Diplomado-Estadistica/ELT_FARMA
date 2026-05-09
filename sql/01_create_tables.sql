-- =====================================================
-- ELT FARMA - Creación de Tablas
-- Base de datos: source_farma (PostgreSQL)
-- Tablas: tenants, branches, products, historical_sales, stock
-- =====================================================

-- Eliminar tablas si existen (orden correcto por dependencias)
DROP TABLE IF EXISTS stock CASCADE;
DROP TABLE IF EXISTS historical_sales CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS branches CASCADE;
DROP TABLE IF EXISTS tenants CASCADE;

-- =====================================================
-- 1. TABLA: tenants (inquilinos / empresas)
-- =====================================================
CREATE TABLE tenants (
    id BIGINT PRIMARY KEY,
    name VARCHAR(14),
    nit BIGINT,
    country VARCHAR(2),
    isActive BOOLEAN,
    createdAt TIMESTAMP
);

-- =====================================================
-- 2. TABLA: branches (sucursales)
-- =====================================================
CREATE TABLE branches (
    id BIGINT PRIMARY KEY,
    tenant_id BIGINT,
    name VARCHAR(100),
    city VARCHAR(50),
    address VARCHAR(200),
    phone TEXT,
    created_at TIMESTAMP,
    FOREIGN KEY (tenant_id) REFERENCES tenants(id)
);

-- =====================================================
-- 3. TABLA: products (productos)
-- =====================================================
CREATE TABLE products (
    id BIGINT PRIMARY KEY,
    tenant_id BIGINT,
    code VARCHAR(20),
    description VARCHAR(100),
    brand_id NUMERIC(6, 1),
    product_line_id NUMERIC(6, 1),
    currency VARCHAR(3),
    active_ingredient_id DOUBLE PRECISION,
    therapeutic_action_id DOUBLE PRECISION,
    is_prescription_only BOOLEAN,
    sin_product_code_id NUMERIC(5, 1),
    sin_unit_of_measure_id NUMERIC(6, 1),
    fraction BIGINT,
    is_invoiceable BOOLEAN,
    product_type VARCHAR(50),
    exclude_from_replenishment BOOLEAN,
    barcode VARCHAR(50),
    FOREIGN KEY (tenant_id) REFERENCES tenants(id)
);

-- =====================================================
-- 4. TABLA: historical_sales (ventas históricas)
-- =====================================================
CREATE TABLE historical_sales (
    id BIGINT PRIMARY KEY,
    tenant_id BIGINT,
    product_id BIGINT,
    branch_id BIGINT,
    sold_date TIMESTAMP,
    units_sold BIGINT,
    source VARCHAR(100),
    imported_at TIMESTAMP,
    FOREIGN KEY (tenant_id) REFERENCES tenants(id),
    FOREIGN KEY (product_id) REFERENCES products(id),
    FOREIGN KEY (branch_id) REFERENCES branches(id)
);

-- =====================================================
-- 5. TABLA: stock (inventario / movimientos de stock)
-- =====================================================
CREATE TABLE stock (
    id BIGINT PRIMARY KEY,
    tenant_id BIGINT,
    product_id BIGINT,
    branch_id BIGINT,
    batch_id BIGINT,
    movement_type VARCHAR(3),      -- 'IN' (entrada), 'OUT' (salida), 'ADJ' (ajuste)
    quantity BIGINT,
    reference_type VARCHAR(8),     -- 'SALE', 'PURCHASE', 'RETURN', etc.
    reference_id BIGINT,
    notes VARCHAR(100),
    created_at TIMESTAMP,
    created_by BIGINT,
    FOREIGN KEY (tenant_id) REFERENCES tenants(id),
    FOREIGN KEY (product_id) REFERENCES products(id),
    FOREIGN KEY (branch_id) REFERENCES branches(id)
);

-- =====================================================
-- ÍNDICES para mejorar rendimiento
-- =====================================================

-- Índices para historical_sales
CREATE INDEX idx_historical_sales_sold_date ON historical_sales(sold_date);
CREATE INDEX idx_historical_sales_product_id ON historical_sales(product_id);
CREATE INDEX idx_historical_sales_branch_id ON historical_sales(branch_id);
CREATE INDEX idx_historical_sales_tenant_id ON historical_sales(tenant_id);

-- Índices para stock
CREATE INDEX idx_stock_product_id ON stock(product_id);
CREATE INDEX idx_stock_branch_id ON stock(branch_id);
CREATE INDEX idx_stock_movement_type ON stock(movement_type);
CREATE INDEX idx_stock_created_at ON stock(created_at);
CREATE INDEX idx_stock_tenant_id ON stock(tenant_id);

-- Índices para branches
CREATE INDEX idx_branches_tenant_id ON branches(tenant_id);

-- Índices para products
CREATE INDEX idx_products_tenant_id ON products(tenant_id);
CREATE INDEX idx_products_code ON products(code);
CREATE INDEX idx_products_description ON products(description);

-- =====================================================
-- VERIFICACIÓN
-- =====================================================
DO $$ 
BEGIN
    RAISE NOTICE '==========================================';
    RAISE NOTICE 'TABLAS CREADAS EXITOSAMENTE';
    RAISE NOTICE '==========================================';
    RAISE NOTICE 'Tablas creadas: tenants, branches, products, historical_sales, stock';
    RAISE NOTICE '==========================================';
END $$;

-- Mostrar lista de tablas creadas
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
  AND table_type = 'BASE TABLE'
ORDER BY table_name;