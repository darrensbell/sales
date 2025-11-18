-- This script grants the necessary permissions for the 'anon' role to access and manage objects
-- within the 'dbce_sales' schema. This is required for the application to interact with the database.

-- 1. Grant USAGE on the schema
-- Allows the 'anon' role to see and access the schema.
GRANT USAGE ON SCHEMA dbce_sales TO anon;

-- 2. Grant permissions on all CURRENT tables in the schema
-- Allows the 'anon' role to perform CRUD operations on any tables that already exist.
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA dbce_sales TO anon;

-- 3. Grant permissions on all CURRENT sequences in the schema
-- This is important for allowing the use of auto-incrementing primary keys.
GRANT USAGE, SELECT, UPDATE ON ALL SEQUENCES IN SCHEMA dbce_sales TO anon;

-- 4. Set DEFAULT privileges for FUTURE tables
-- This is a critical step to ensure that any new tables or views created in the schema
-- will automatically have the correct permissions for the 'anon' role.
ALTER DEFAULT PRIVILEGES IN SCHEMA dbce_sales GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO anon;

-- 5. Set DEFAULT privileges for FUTURE sequences
-- Ensures that new sequences will also have the correct permissions.
ALTER DEFAULT PRIVILEGES IN SCHEMA dbce_sales GRANT USAGE, SELECT, UPDATE ON SEQUENCES TO anon;
