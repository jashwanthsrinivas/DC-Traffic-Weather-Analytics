-- ---------------------------------------------------------
-- 1. Select your database
-- ---------------------------------------------------------
USE JashwanthDW;

-- ---------------------------------------------------------
-- 2. Check if tables exist
-- ---------------------------------------------------------
SHOW TABLES;

-- ---------------------------------------------------------
-- 3. Count rows in each table (to verify data insert later)
-- ---------------------------------------------------------
SELECT COUNT(*) AS mv_rows FROM MovingViolations;
SELECT COUNT(*) AS weather_rows FROM WeatherData;

-- ---------------------------------------------------------
-- 4. View structure of both tables
-- ---------------------------------------------------------
DESCRIBE MovingViolations;

DESCRIBE WeatherData;

USE JashwanthDW;
SELECT COUNT(*) AS weather_rows FROM WeatherData;

USE JashwanthDW;

-- Total rows loaded
SELECT COUNT(*) AS total_rows
FROM MovingViolations;

-- Date range
SELECT MIN(ISSUE_DATE) AS first_date,
       MAX(ISSUE_DATE) AS last_date
FROM MovingViolations;

-- A quick peek at the data
SELECT *
FROM MovingViolations
LIMIT 10;

SELECT * 
FROM WeatherData
LIMIT 10;

-- Step 1: getting summary of the date
select count(*) from JashwanthDW.WeatherData;
select count(distinct DATE(datetime)) from JashwanthDW.WeatherData;

-- Moving Violations summary
select count(*) from JashwanthDW.movingviolations;
select count(distinct ISSUE_DATE) from JashwanthDW.movingviolations;

USE JashwanthDW;

SET SQL_SAFE_UPDATES = 0;

#ALTER TABLE JashwanthDW.WeatherData ADD Year CHAR(4);
#ALTER TABLE JashwanthDW.WeatherData ADD Month CHAR(2);

-- Update Year/Month Columns
UPDATE JashwanthDW.WeatherData
SET Year = YEAR(datetime),
    Month = LPAD(MONTH(datetime), 2, '0');
    
    SELECT datetime, Year, Month
FROM JashwanthDW.WeatherData
LIMIT 10;


UPDATE JashwanthDW.movingviolations
SET Year  = YEAR(ISSUE_DATE),
    Month = LPAD(MONTH(ISSUE_DATE), 2, '0');
    
    SELECT datetime, Year, Month
FROM JashwanthDW.WeatherData
LIMIT 10;    
    
    
SET SQL_SAFE_UPDATES = 1;


-- ===== Moving Violations: add Year / Month =====
USE JashwanthDW;

-- Temporarily allow bulk UPDATEs
SET SQL_SAFE_UPDATES = 0;

-- 1) Add Year and Month columns (run once)
#ALTER TABLE JashwanthDW.movingviolations
 # ADD COLUMN Year  CHAR(4),
  #ADD COLUMN Month CHAR(2);

-- 2) Populate them from ISSUE_DATE
UPDATE JashwanthDW.movingviolations
SET Year  = YEAR(ISSUE_DATE),
    Month = LPAD(MONTH(ISSUE_DATE), 2, '0');

-- 3) Turn safe updates back ON
SET SQL_SAFE_UPDATES = 1;

-- 4) Quick check
SELECT ISSUE_DATE, Year, Month
FROM JashwanthDW.movingviolations
LIMIT 10;

DESCRIBE JashwanthDW.movingviolations;

  SELECT ISSUE_DATE, Year, Month
FROM JashwanthDW.movingviolations
LIMIT 10;





-- =========================================================
-- Analysis Queries (Project Questions a - h)
-- =========================================================


-- (a) List every agency that issued moving violation tickets for each month
--     Columns: ISSUING_AGENCY_NAME, Year, Month, TicketsIssued ####

SELECT
    ISSUING_AGENCY_NAME,
    Year,
    Month,
    COUNT(*) AS TicketsIssued
FROM JashwanthDW.movingviolations
GROUP BY ISSUING_AGENCY_NAME, Year, Month
ORDER BY Year, Month, TicketsIssued DESC;

-- 1) Tickets issued per agency per month ####
SELECT
    ISSUING_AGENCY_NAME,
    Year,
    Month,
    COUNT(*) AS TicketsIssued
FROM JashwanthDW.movingviolations
GROUP BY ISSUING_AGENCY_NAME, Year, Month
ORDER BY Year, Month, TicketsIssued DESC;


-- 2) How many tickets were issued since 1 Oct 2024 ####
#(b1) total since 2024-10-01
SELECT 
    ISSUING_AGENCY_NAME,
    COUNT(*) AS TicketsIssued
FROM JashwanthDW.movingviolations
WHERE ISSUE_DATE >= '2024-10-01'
GROUP BY ISSUING_AGENCY_NAME
ORDER BY TicketsIssued DESC;



-- (b) How many tickets have been issued by agencies since October 1, 2024? ####
#(b2) breakdown by agency
SELECT
    COUNT(*) AS TicketsSince_2024_10_01
FROM JashwanthDW.movingviolations
WHERE ISSUE_DATE >= '2024-10-01';







-- (c) Average number of tickets issued by day of the week ####

SELECT
    DAYNAME(ISSUE_DATE) AS DayOfWeek,
    COUNT(*) / COUNT(DISTINCT ISSUE_DATE) AS AvgTicketsPerDay
FROM JashwanthDW.movingviolations
GROUP BY DayOfWeek
ORDER BY FIELD(DayOfWeek,
               'Sunday','Monday','Tuesday','Wednesday',
               'Thursday','Friday','Saturday');

-- (d) Number of tickets issued during periods of rain ####

SELECT
    mv.ISSUE_DATE,
    COUNT(*) AS TicketsDuringRain
FROM JashwanthDW.movingviolations mv
JOIN JashwanthDW.WeatherData wd
    ON DATE(mv.ISSUE_DATE) = DATE(wd.datetime)
WHERE wd.preciptype LIKE '%rain%'
GROUP BY mv.ISSUE_DATE
ORDER BY mv.ISSUE_DATE;

-- (e) Total precipitation for each month ####

SELECT
    Year,
    Month,
    SUM(CAST(precip AS DECIMAL(38,2))) AS Total_Precipitation
FROM JashwanthDW.WeatherData
GROUP BY Year, Month
ORDER BY Year, Month;

-- (f) Total fine each month for vehicles traveling >10 mph over speed limit ####

SELECT
    Year,
    Month,
    VIOLATION_PROCESS_DESC,
    SUM(CAST(FINE_AMOUNT AS DECIMAL(38,2))) AS TotalFine
FROM JashwanthDW.movingviolations
WHERE VIOLATION_PROCESS_DESC LIKE '%SPEED%'
  AND VIOLATION_PROCESS_DESC LIKE '%OVER THE SPEED LIMIT%'
GROUP BY Year, Month, VIOLATION_PROCESS_DESC
ORDER BY Year, Month, TotalFine DESC;


-- =====================================================
-- (g) Average number of tickets written for each hour of a standard day ####
-- =====================================================

SELECT
    CONCAT(
        LPAD(IssueHour, 2, '0'), ':00 - ',
        LPAD(IssueHour + 1, 2, '0'), ':00'
    ) AS HourRange,
    COUNT(*) / COUNT(DISTINCT DATE(ISSUE_DATE)) AS AvgTicketsPerDay
FROM (
    SELECT
        ISSUE_DATE,
        FLOOR(ISSUE_TIME / 100) AS IssueHour   -- convert HHMM → hour
    FROM JashwanthDW.movingviolations
) t
GROUP BY IssueHour
ORDER BY IssueHour;



-- (h) Compare tickets associated with accidents on rainy days vs non-rainy days ####

SELECT
    CASE
        WHEN wd.preciptype LIKE '%rain%' THEN 'Rainy Day'
        ELSE 'Non-Rainy Day'
    END AS Category,
    COUNT(*) AS AccidentTickets
FROM JashwanthDW.movingviolations mv
JOIN JashwanthDW.WeatherData wd
    ON DATE(mv.ISSUE_DATE) = DATE(wd.datetime)
WHERE mv.ACCIDENT_INDICATOR = 'Y'
GROUP BY Category;

SET SQL_SAFE_UPDATES = 0;



  
