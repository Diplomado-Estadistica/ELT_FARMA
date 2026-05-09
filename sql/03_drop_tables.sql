-- =====================================================
-- ELT FARMA - Eliminación de Tablas 
-- Base de datos: source_farma (PostgreSQL)
-- =====================================================

-- Eliminar todas las tablas en orden correcto
DROP TABLE IF EXISTS stock CASCADE;
DROP TABLE IF EXISTS historical_sales CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS branches CASCADE;
DROP TABLE IF EXISTS tenants CASCADE;

-- Verificar que se eliminaron
SELECT 'Todas las tablas han sido eliminadas' AS status;

-- Mostrar tablas restantes (debería estar vacío)
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
  AND table_type = 'BASE TABLE';