-- 06_analysis_queries.sql
-- Business questions answered from the clean view.
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE COMPUTE_WH;
USE SCHEMA POWERBI.PBI_DATA;

-- Q1. Which crops contribute the most total yield?
SELECT CROP,
       COUNT(*)                                                    AS records,
       SUM(AREA)                                                   AS total_area,
       SUM(YIELD_QTY)                                              AS total_yield,
       ROUND(100 * RATIO_TO_REPORT(SUM(YIELD_QTY)) OVER (), 1)     AS pct_of_total_yield
FROM CROP_YIELD_CLEAN
GROUP BY CROP
ORDER BY total_yield DESC;

-- Q2. Which locations produce the most?
SELECT LOCATION,
       COUNT(*)                                                    AS records,
       SUM(YIELD_QTY)                                              AS total_yield,
       ROUND(100 * RATIO_TO_REPORT(SUM(YIELD_QTY)) OVER (), 1)     AS pct_of_total_yield
FROM CROP_YIELD_CLEAN
GROUP BY LOCATION
ORDER BY total_yield DESC;

-- Q3. How is yield split across seasons?
SELECT SEASON,
       COUNT(*)                                                    AS records,
       SUM(YIELD_QTY)                                              AS total_yield,
       ROUND(100 * RATIO_TO_REPORT(SUM(YIELD_QTY)) OVER (), 1)     AS pct_of_total_yield
FROM CROP_YIELD_CLEAN
GROUP BY SEASON
ORDER BY total_yield DESC;

-- Q4. Yearly trend. Records per year are very uneven (2004 has 914, 2019 has
--     18), so always read total yield next to the record count.
SELECT YEAR,
       COUNT(*)                          AS records,
       SUM(YIELD_QTY)                    AS total_yield,
       ROUND(AVG(YIELD_QTY), 0)          AS avg_yield_per_record
FROM CROP_YIELD_CLEAN
GROUP BY YEAR
ORDER BY YEAR;

-- Q5. Crop x season matrix of total yield.
SELECT CROP,
       SUM(IFF(SEASON = 'Kharif', YIELD_QTY, 0)) AS kharif,
       SUM(IFF(SEASON = 'Rabi',   YIELD_QTY, 0)) AS rabi,
       SUM(IFF(SEASON = 'Zaid',   YIELD_QTY, 0)) AS zaid
FROM CROP_YIELD_CLEAN
GROUP BY CROP
ORDER BY CROP;

-- Q6. Typical yield per unit area by crop. MEDIAN is used because the
--     row-level ratio is extremely skewed (see README > Data quality).
SELECT CROP,
       COUNT(*)                          AS records,
       ROUND(MEDIAN(YIELD_PER_AREA), 2)  AS median_yield_per_area
FROM CROP_YIELD_CLEAN
GROUP BY CROP
ORDER BY median_yield_per_area DESC;

-- Q7. Irrigation method used per crop. Almost every crop uses one method,
--     so irrigation and crop are confounded: do not compare irrigation
--     methods on raw yield.
SELECT CROP,
       COUNT_IF(IRRIGATION_METHOD = 'Drip')  AS drip,
       COUNT_IF(IRRIGATION_METHOD = 'Basin') AS basin,
       COUNT_IF(IRRIGATION_METHOD = 'Spray') AS spray
FROM CROP_YIELD_CLEAN
GROUP BY CROP
ORDER BY CROP;

-- Q8. Climate profile per location (valid temperatures only).
SELECT LOCATION,
       ROUND(AVG(RAINFALL_MM), 0)                                        AS avg_rainfall_mm,
       ROUND(AVG(HUMIDITY_PCT), 1)                                       AS avg_humidity_pct,
       ROUND(AVG(IFF(IS_TEMPERATURE_VALID, TEMPERATURE_C, NULL)), 1)     AS avg_valid_temp_c
FROM CROP_YIELD_CLEAN
GROUP BY LOCATION
ORDER BY LOCATION;

-- Q9. Data-quality summary.
SELECT COUNT(*)                              AS total_rows,
       COUNT_IF(NOT IS_TEMPERATURE_VALID)    AS invalid_temperature_rows,
       COUNT_IF(IS_RAINFALL_SUSPECT)         AS suspect_rainfall_rows,
       COUNT_IF(SOIL_TYPE = 'Unknown')       AS missing_soil_rows
FROM CROP_YIELD_CLEAN;
