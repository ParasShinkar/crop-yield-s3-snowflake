-- 01_setup_db_schema.sql
-- Creates the database, schema and warehouse used by the project.
USE ROLE ACCOUNTADMIN;

CREATE DATABASE IF NOT EXISTS POWERBI;
CREATE SCHEMA   IF NOT EXISTS POWERBI.PBI_DATA;

CREATE WAREHOUSE IF NOT EXISTS COMPUTE_WH
  WITH WAREHOUSE_SIZE = 'XSMALL'
       AUTO_SUSPEND   = 60      -- seconds idle before it pauses (saves credits)
       AUTO_RESUME    = TRUE;

USE WAREHOUSE COMPUTE_WH;
USE SCHEMA POWERBI.PBI_DATA;
