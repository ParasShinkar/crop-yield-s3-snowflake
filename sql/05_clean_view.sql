-- 05_clean_view.sql
-- CLEAN layer: the view Power BI will connect to.
-- Rules (each one comes from profiling the raw file, see README):
--   * rename YEILDS -> YIELD_QTY, CROPS -> CROP, fix 'Cardamum' -> 'Cardamom'
--   * trim soil labels ('Sandy loam ' and 'Sandy loam' are the same soil),
--     unify capitalisation, and label missing values 'Unknown'
--   * TEMPERATURE: 767 rows hold impossible values (up to 222 C, rising by 1
--     per row). They are set to NULL and flagged, not deleted.
--   * RAINFALL: 509 rows are below 500 mm with the same counter-like pattern.
--     They are only flagged, because low rainfall can be real.
--   * PRICE: kept as PRICE_RAW only. The same 24 values repeat across all
--     crops and do not correlate with anything, so it is not used for revenue.
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE COMPUTE_WH;
USE SCHEMA POWERBI.PBI_DATA;

CREATE OR REPLACE VIEW CROP_YIELD_CLEAN AS
SELECT
    YEAR,
    TRIM(LOCATION)                                         AS LOCATION,
    IFF(TRIM(CROPS) = 'Cardamum', 'Cardamom', TRIM(CROPS)) AS CROP,
    TRIM(SEASON)                                           AS SEASON,
    COALESCE(
      UPPER(SUBSTR(TRIM(SOIL_TYPE), 1, 1)) || LOWER(SUBSTR(TRIM(SOIL_TYPE), 2)),
      'Unknown')                                           AS SOIL_TYPE,
    TRIM(IRRIGATION)                                       AS IRRIGATION_METHOD,
    AREA,
    YEILDS                                                 AS YIELD_QTY,
    ROUND(YEILDS / NULLIF(AREA, 0), 4)                     AS YIELD_PER_AREA,
    RAINFALL                                               AS RAINFALL_MM,
    (RAINFALL < 500)                                       AS IS_RAINFALL_SUSPECT,
    IFF(TEMPERATURE BETWEEN 10 AND 50, TEMPERATURE, NULL)  AS TEMPERATURE_C,
    (TEMPERATURE BETWEEN 10 AND 50)                        AS IS_TEMPERATURE_VALID,
    HUMIDITY                                               AS HUMIDITY_PCT,
    PRICE                                                  AS PRICE_RAW
FROM CROP_YIELD_RAW;

SELECT COUNT(*) AS clean_rows FROM CROP_YIELD_CLEAN;   -- expect 3158
