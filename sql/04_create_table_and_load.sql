-- 04_create_table_and_load.sql
-- RAW layer: mirrors the CSV exactly (including the source's 'YEILDS' typo).
-- All fixes happen later in the clean view, so the raw data stays auditable.
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE COMPUTE_WH;
USE SCHEMA POWERBI.PBI_DATA;

CREATE OR REPLACE TABLE CROP_YIELD_RAW (
  YEAR        NUMBER(4,0),
  LOCATION    VARCHAR,
  AREA        NUMBER(10,0),
  RAINFALL    FLOAT,
  TEMPERATURE FLOAT,
  SOIL_TYPE   VARCHAR,
  IRRIGATION  VARCHAR,
  YEILDS      FLOAT,
  HUMIDITY    FLOAT,
  CROPS       VARCHAR,
  PRICE       NUMBER(10,0),
  SEASON      VARCHAR
);

-- ABORT_STATEMENT stops on the first bad row so load problems are visible.
-- (ON_ERROR = 'CONTINUE' would silently skip bad rows.)
COPY INTO CROP_YIELD_RAW
  FROM @PBI_STAGE
  FILES       = ('data_season.csv')
  FILE_FORMAT = (FORMAT_NAME = 'CSV_FORMAT')
  ON_ERROR    = 'ABORT_STATEMENT';

-- Check 1: row count (the source file has 3,158 data rows).
SELECT COUNT(*) AS loaded_rows FROM CROP_YIELD_RAW;

-- Check 2: load history for the last hour.
SELECT FILE_NAME, STATUS, ROW_COUNT, ROW_PARSED, FIRST_ERROR_MESSAGE
FROM TABLE(INFORMATION_SCHEMA.COPY_HISTORY(
       TABLE_NAME => 'CROP_YIELD_RAW',
       START_TIME => DATEADD(HOUR, -1, CURRENT_TIMESTAMP())));
