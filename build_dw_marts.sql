-- To build locally run 'duckdb dw_marts.duckdb -c ".read build_dw_marts.sql"'
-- To build on Mother Duck run 'duckdb md:dw_marts -c ".read build_dw_marts.sql"'

.read 01_create_tables_dw.sql

.read 02_load_schema_dw.sql

.read 03_create_flat_mart.sql

.read 04_create_skills_mart.sql

.read 05_create_priority_mart.sql

.read 06_update_priority_mart.sql