-- ============================================================================
-- PEREKONNA PORTFELLIHALDUS - Database Initialization Script
-- ============================================================================
-- This script initializes the entire database:
--   1. Creates schema (tables, indexes, triggers)
--   2. Creates views
--   3. Seeds reference data
-- ============================================================================
-- Usage: psql -U postgres -d portfolio_db -f database/init.sql
-- ============================================================================

\echo 'Initializing database schema...'
\i database/schema.sql

\echo 'Creating views...'
\i database/views.sql

\echo 'Seeding reference data...'
\i database/seeds/01_reference_data.sql
\i database/seeds/02_exchanges_and_brokers.sql

\echo 'Database initialization complete!'

