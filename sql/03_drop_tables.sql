-- =====================================================
-- ELT BERKA - Eliminación de Tablas 
-- Base de datos: source_berka (PostgreSQL)
-- =====================================================

-- Eliminar todas las tablas en orden correcto
DROP TABLE IF EXISTS trans CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS loans CASCADE;
DROP TABLE IF EXISTS cards CASCADE;
DROP TABLE IF EXISTS disp CASCADE;
DROP TABLE IF EXISTS accounts CASCADE;
DROP TABLE IF EXISTS clients CASCADE;
DROP TABLE IF EXISTS districts CASCADE;

-- Verificar que se eliminaron
SELECT 'Todas las tablas han sido eliminadas' AS status;

-- Mostrar tablas restantes (debería estar vacío)
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
  AND table_type = 'BASE TABLE';