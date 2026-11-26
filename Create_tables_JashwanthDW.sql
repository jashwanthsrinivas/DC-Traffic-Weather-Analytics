-- =====================================================
-- Create database and use it
-- =====================================================

CREATE DATABASE IF NOT EXISTS JashwanthDW;
USE JashwanthDW;

-- =====================================================
-- Drop tables if they already exist (for reruns)
-- =====================================================

DROP TABLE IF EXISTS MovingViolations;
DROP TABLE IF EXISTS WeatherData;

-- =====================================================
-- WeatherData table
-- =====================================================

CREATE TABLE WeatherData (
    name               VARCHAR(255),
    datetime           DATETIME,
    tempmax            FLOAT,
    tempmin            FLOAT,
    temp               FLOAT,
    feelslikemax       FLOAT,
    feelslikemin       FLOAT,
    feelslike          FLOAT,
    dew                FLOAT,
    humidity           FLOAT,
    precip             FLOAT,
    precipprob         FLOAT,
    precipcover        FLOAT,
    preciptype         VARCHAR(50),
    snow               FLOAT,
    snowdepth          FLOAT,
    windgust           FLOAT,
    windspeed          FLOAT,
    winddir            FLOAT,
    sealevelpressure   FLOAT,
    cloudcover         FLOAT,
    visibility         FLOAT,
    solarradiation     FLOAT,
    solarenergy        FLOAT,
    uvindex            FLOAT,
    severerisk         FLOAT,
    sunrise            DATETIME,
    sunset             DATETIME,
    moonphase          FLOAT,
    conditions         VARCHAR(255),
    description        TEXT,
    icon               VARCHAR(50),
    stations           VARCHAR(255),

    -- extra fields used for analysis
    Year               CHAR(4),
    Month              CHAR(2),

    PRIMARY KEY (name, datetime)
);

-- =====================================================
-- MovingViolations table
-- =====================================================

CREATE TABLE MovingViolations (
    OBJECTID                INT PRIMARY KEY,
    LOCATION                VARCHAR(255),
    XCOORD                  DECIMAL(10, 2),
    YCOORD                  DECIMAL(10, 2),
    ISSUE_DATE              DATETIME,
    ISSUE_TIME              INT,
    ISSUING_AGENCY_CODE     INT,
    ISSUING_AGENCY_NAME     VARCHAR(255),
    ISSUING_AGENCY_SHORT    VARCHAR(50),
    VIOLATION_CODE          VARCHAR(50),
    VIOLATION_PROCESS_DESC  VARCHAR(255),
    PLATE_STATE             VARCHAR(2),
    ACCIDENT_INDICATOR      CHAR(1),
    DISPOSITION_CODE        INT,
    DISPOSITION_TYPE        VARCHAR(50),
    DISPOSITION_DATE        DATETIME,
    FINE_AMOUNT             DECIMAL(10, 2),
    TOTAL_PAID              DECIMAL(10, 2),
    PENALTY_1               DECIMAL(10, 2),
    PENALTY_2               DECIMAL(10, 2),
    PENALTY_3               DECIMAL(10, 2),
    PENALTY_4               DECIMAL(10, 2),
    PENALTY_5               DECIMAL(10, 2),
    RP_MULT_OWNER_NO        INT,
    BODY_STYLE              VARCHAR(50),
    LATITUDE                DECIMAL(9, 6),
    LONGITUDE               DECIMAL(9, 6),
    MAR_ID                  INT,
    GIS_LAST_MOD_DTTM       DATETIME,

    -- extra fields used for analysis
    Year                    CHAR(4),
    Month                   CHAR(2)

    -- Note: Relationship to WeatherData is logical (by date),
    -- not enforced as a foreign key in this project.
);