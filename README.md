# Data Warehouse & Mart Build: Production ETL Pipeline


An end-to-end data engineering pipeline that transforms raw CSV files from Google Cloud Storage into a normalized star schema data warehouse, then builds analytical data marts.

![Data Pipeline Architecture](./Images/1_2_Project2_Data_Pipeline.png)

## Executive Summary

- **Pipeline scope:** Built a complete ETL pipeline from raw CSVs to star schema warehouse to analytical marts
- **Data modeling:** Designed a star schema with fact tables, dimensions, and bridge tables for many-to-many relationships
- **ETL development:** Implemented extract, transform, and load processes with idempotent operations and data quality checks
- **Mart architecture:** Created specialized data marts (flat, skills, priority) with additive measures and incremental update patterns 

## Problem & Context

**Challenge:** Data teams need a single source of truth system – a data warehouse – to enable consistent, reliable analysis across the organization. Additionally, speciallized data marts are required to optimize resources by pre-aggregating data for specific business use cases, reducing query complexity and impoving performance for common analytical patterns.

**Solution:** End-to-end ETL pipeline that extracts CSVs from cloud storage, normalizes them into a star schema warehouse (separating facts from dimensions), and creates specialized data marts optimized for specific use cases (flat queries, skill demand analysis, priority role tracking).

## Tech Stack

- **Database:** DuckDB (file-based OLAP database with GCS integration via httpfs)
- **Language:** SQL (DDL for schema design, DML for data loading and transformation)
- **Data Model:** Star schema (fact + dimension + bridge tables)
- **Development:** VS Code for SQL editing + Terminal for DuckDB CLI execution
- **Automation:** Master SQL script for pipeline orchestration
- **Version Control:** Git/GitHub for versioned pipeline scripts
- **Storage:** Google Cloud Storage for source CSV files

## Pipeline Architecture

![Data Pipeline Architecture](./Images/1_2_Project2_Data_Pipeline.png)

The pipeline transforms job posting CSVs from Google Cloud Storage into a normalized star schema data warehouse, then builds specialized analytical data marts. BI tools (Excel, Power BI, Tableau, Python) consume from both the warehouse and marts.

### Data Warehouse

The data warehouse implements a star schema with `company_dim`, `skills_dim`, `job_postings_fact`, and `skills_job_dim` tables.

![Data Warehouse](./Images/1_2_Data_Warehouse.png)

- **SQL Files:**
    - [`01_create_tables_dw.sql`](./01_create_tables_dw.sql) – Defines star schema with 4 core table
    - [`02_load_schema_dw.sql`](./02_load_schema_dw.sql) – Extracts CSVs from GCS and loads into warehouse tables

- **Purpose:** Star schema serving as single source of truth for analytical queries
- **Grain:** One row per job posting in the fact table (`job_postings_fact`)

### Flat Mart

![Flat Mart](./Images/1_2_Flat_Mart.png)

- **SQL File:** [`03_create_flat_mart.sql`](./03_create_flat_mart.sql) – Builds denormalized table with all dimensions joined
- **Purpose:** Denormalized table for quick ad-hoc queries
- **Grain:** One row per job posting with all dimensions joined

### Skills Mart

Time-series skill demand analysis with additive measures.

![Skills Mart](./Images/1_2_Skills_Mart.png)

- **SQL File:** [`04_create_skills_mart.sql`](./04_create_skills_mart.sql) – Builds time-series skill demand mart
- **Purpose:** Time-series analysis of skill demand over time with additive measures
- **Grain:** skill_id + month_start_date + job_title_short
- **Key Features:** All measures are additive (counts/sums) for safe re-aggregation

### Priority Mart

Priority role tracking with incremental updates using MERGE operations.

![Priority Mart](./Images/1_2_Priority_Mart.png)

- **SQL Files:**

    - [`05_create_priority_mart.sql`](./05_create_priority_mart.sql) – Initial build of priority roles and jobs snapshot
    - [`06_update_priority_mart.sql`](./06_update_priority_mart.sql) – Incremental update using MERGE (upsert pattern)
- **Purpose:** Track priority roles and job snapshots with incremental update capabilities
- **Grain:** One row per job posting with priority level assignment
- **Key Features:** MERGE operations for incremental updates - demonstrates production-ready upsert patterns (INSERT, UPDATE, DELETE in single statement)