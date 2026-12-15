
/*
Project: Cyclistic Bike-Share Analysis
Purpose: Database and master table setup
Database: Cyclistic_Trips
Platform: Microsoft SQL Server

This script documents the final master table structure
recovered from the SQL Server database.

Note:
The five analytical columns were added during the
feature engineering stage.
This is a recovered schema snapshot, not necessarily the
original chronological table-creation script.
*/

USE [Cyclistic_Trips];
GO

SET ANSI_NULLS ON;
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE [dbo].[Cyclistic_Trips]
(
    [ride_id] NVARCHAR(50) NULL,
    [rideable_type] NVARCHAR(50) NULL,
    [started_at] DATETIME2(7) NULL,
    [ended_at] DATETIME2(7) NULL,
    [start_station_name] NVARCHAR(255) NULL,
    [start_station_id] NVARCHAR(100) NULL,
    [end_station_name] NVARCHAR(255) NULL,
    [end_station_id] NVARCHAR(100) NULL,
    [start_lat] FLOAT NULL,
    [start_lng] FLOAT NULL,
    [end_lat] FLOAT NULL,
    [end_lng] FLOAT NULL,
    [member_casual] NVARCHAR(20) NULL,
    [ride_length_minutes] INT NULL,
    [day_of_week] NVARCHAR(20) NULL,
    [ride_month] NVARCHAR(20) NULL,
    [season] NVARCHAR(20) NULL,
    [hour_of_day] INT NULL
);
GO

/*
========================================================
SECTION 2: DATA CONSOLIDATION AND VALIDATION
========================================================

Source:
12 monthly staging tables covering 2025.

Total records across staging tables: 5,552,994
Invalid records identified: 29
Invalid records backed up: dbo.Invalid_Rides
Final master table records: 5,552,965

All 29 invalid records:
- Were from November 2025.
- Had ended_at earlier than started_at.
- Were retained in the Invalid_Rides backup table.

Monthly reconciliation confirmed that the only
difference between staging and master calendar-month
counts was November, accounting for the 29 excluded rows.
*/


-- 1. Verify master table record count

SELECT COUNT(*) AS Master_Table_Records
FROM dbo.Cyclistic_Trips;


-- 2. Verify invalid records backup

SELECT
    COUNT(*) AS Total_Invalid_Rides,
    SUM(
        CASE
            WHEN ended_at < started_at THEN 1
            ELSE 0
        END
    ) AS Negative_Duration_Rides
FROM dbo.Invalid_Rides;


-- 3. Verify master table date range

SELECT
    MIN(started_at) AS First_Trip_Date,
    MAX(started_at) AS Last_Trip_Date,
    COUNT(*) AS Total_Records
FROM dbo.Cyclistic_Trips;


-- 4. Verify master table monthly distribution

SELECT
    YEAR(started_at) AS Trip_Year,
    MONTH(started_at) AS Trip_Month,
    COUNT(*) AS Total_Rides
FROM dbo.Cyclistic_Trips
GROUP BY
    YEAR(started_at),
    MONTH(started_at)
ORDER BY
    Trip_Year,
    Trip_Month;


-- 5. Verify invalid records by month

SELECT
    YEAR(started_at) AS Trip_Year,
    MONTH(started_at) AS Trip_Month,
    COUNT(*) AS Invalid_Rides
FROM dbo.Invalid_Rides
GROUP BY
    YEAR(started_at),
    MONTH(started_at)
ORDER BY
    Trip_Year,
    Trip_Month;
/*
========================================================
SECTION 3: MONTHLY DATA CONSOLIDATION
========================================================

Status: Reconstructed documentation

The 12 monthly staging tables were consolidated into
dbo.Cyclistic_Trips.

*/

INSERT INTO Cyclistic_Trips (
    ride_id,
    rideable_type,
    started_at,
    ended_at,
    start_station_name,
    start_station_id,
    end_station_name,
    end_station_id,
    start_lat,
    start_lng,
    end_lat,
    end_lng,
    member_casual
)
SELECT
    ride_id, rideable_type, started_at, ended_at,
    start_station_name, start_station_id,
    end_station_name, end_station_id,
    start_lat, start_lng, end_lat, end_lng,
    member_casual
FROM [202501-divvy-tripdata]

UNION ALL

SELECT
    ride_id, rideable_type, started_at, ended_at,
    start_station_name, start_station_id,
    end_station_name, end_station_id,
    start_lat, start_lng, end_lat, end_lng,
    member_casual
FROM [202502-divvy-tripdata]

UNION ALL

SELECT
    ride_id, rideable_type, started_at, ended_at,
    start_station_name, start_station_id,
    end_station_name, end_station_id,
    start_lat, start_lng, end_lat, end_lng,
    member_casual
FROM [202503-divvy-tripdata]

UNION ALL

SELECT
    ride_id, rideable_type, started_at, ended_at,
    start_station_name, start_station_id,
    end_station_name, end_station_id,
    start_lat, start_lng, end_lat, end_lng,
    member_casual
FROM [202504-divvy-tripdata]

UNION ALL

SELECT
    ride_id, rideable_type, started_at, ended_at,
    start_station_name, start_station_id,
    end_station_name, end_station_id,
    start_lat, start_lng, end_lat, end_lng,
    member_casual
FROM [202505-divvy-tripdata]

UNION ALL

SELECT
    ride_id, rideable_type, started_at, ended_at,
    start_station_name, start_station_id,
    end_station_name, end_station_id,
    start_lat, start_lng, end_lat, end_lng,
    member_casual
FROM [202506-divvy-tripdata]

UNION ALL

SELECT
    ride_id, rideable_type, started_at, ended_at,
    start_station_name, start_station_id,
    end_station_name, end_station_id,
    start_lat, start_lng, end_lat, end_lng,
    member_casual
FROM [202507-divvy-tripdata]

UNION ALL

SELECT
    ride_id, rideable_type, started_at, ended_at,
    start_station_name, start_station_id,
    end_station_name, end_station_id,
    start_lat, start_lng, end_lat, end_lng,
    member_casual
FROM [202508-divvy-tripdata]

UNION ALL

SELECT
    ride_id, rideable_type, started_at, ended_at,
    start_station_name, start_station_id,
    end_station_name, end_station_id,
    start_lat, start_lng, end_lat, end_lng,
    member_casual
FROM [202509-divvy-tripdata]

UNION ALL

SELECT
    ride_id, rideable_type, started_at, ended_at,
    start_station_name, start_station_id,
    end_station_name, end_station_id,
    start_lat, start_lng, end_lat, end_lng,
    member_casual
FROM [202510-divvy-tripdata]

UNION ALL

SELECT
    ride_id, rideable_type, started_at, ended_at,
    start_station_name, start_station_id,
    end_station_name, end_station_id,
    start_lat, start_lng, end_lat, end_lng,
    member_casual
FROM [202511-divvy-tripdata]

UNION ALL

SELECT
    ride_id, rideable_type, started_at, ended_at,
    start_station_name, start_station_id,
    end_station_name, end_station_id,
    start_lat, start_lng, end_lat, end_lng,
    member_casual
FROM [202512-divvy-tripdata];
GO

/*
========================================================
SECTION 4: DATA CLEANING AND INVALID RECORDS
========================================================

A total of 29 records with negative ride durations
were identified in the master table.

The invalid records:
- Were all from November 2025.
- Had ended_at earlier than started_at.
- Were preserved in dbo.Invalid_Rides.
- Were excluded from the cleaned master table.

--------------------------------------------------------
1. ISOLATING INVALID RECORDS
--------------------------------------------------------

Status: Reconstructed SQL

-- Reconstructed statement: Isolate invalid records

*/

SELECT *
INTO dbo.Invalid_Rides
FROM dbo.Cyclistic_Trips
WHERE ended_at < started_at;

/*

--------------------------------------------------------
3. REMOVAL OF INVALID RECORDS
--------------------------------------------------------

Status: Original DELETE statement recovered.

The statement removes records whose ending timestamp
is earlier than their starting timestamp.

*/

DELETE
FROM Cyclistic_Trips
WHERE ended_at < started_at;


/*
--------------------------------------------------------
4. CLEANING VALIDATION RESULTS
--------------------------------------------------------

Total staging records:       5,552,994
Invalid records identified:         29
Invalid records backed up:          29
Final master table records:  5,552,965

All 29 invalid records were from November 2025.

The staging and master table monthly counts reconcile,
with the only difference being the 29 invalid records.

*/
