-- 03_stage_and_file_format.sql
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE COMPUTE_WH;
USE SCHEMA POWERBI.PBI_DATA;

CREATE OR REPLACE FILE FORMAT CSV_FORMAT
  TYPE                         = CSV
  FIELD_DELIMITER              = ','
  SKIP_HEADER                  = 1
  FIELD_OPTIONALLY_ENCLOSED_BY = '"'
  EMPTY_FIELD_AS_NULL          = TRUE;

CREATE OR REPLACE STAGE PBI_STAGE
  URL                 = 's3://powerbi.project/'
  STORAGE_INTEGRATION = PBI_Integration
  FILE_FORMAT         = CSV_FORMAT;

-- Connection test: this must list data_season.csv.
-- If it returns "Error assuming AWS_ROLE", the IAM trust policy does not
-- match DESC INTEGRATION (see README > Troubleshooting).
LIST @PBI_STAGE;
