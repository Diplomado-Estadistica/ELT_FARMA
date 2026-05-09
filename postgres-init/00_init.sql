-- =====================================================
-- ELT FARMA - Inicialización Automática de Tablas
-- Ejecuta el script de creación de tablas existente
-- =====================================================

\echo '=========================================='
\echo 'CREANDO TABLAS VACÍAS...'
\echo '=========================================='

\i /sql-scripts/01_create_tables.sql

\echo '=========================================='
\echo 'TABLAS CREADAS EXITOSAMENTE'
\echo '=========================================='
\echo 'Ahora ejecuta Pentaho para cargar los datos'
\echo '=========================================='