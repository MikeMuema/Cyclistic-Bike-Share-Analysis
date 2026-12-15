
/*
========================================================
PROJECT: CYCLISTIC BIKE-SHARE ANALYSIS
FILE: 02_Analytical_Views.sql
DATABASE: Cyclistic_Trips

PURPOSE:
Contains the analytical SQL views used to investigate
differences between annual members and casual riders.
========================================================
*/


/*
========================================================
VIEW 1: BIKE TYPE ANALYSIS
========================================================

Purpose:
Compare bicycle usage and average ride duration
between annual members and casual riders.
*/

USE [Cyclistic_Trips];
GO

SET ANSI_NULLS ON;
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE VIEW [dbo].[vw_bike_type_analysis] AS
SELECT
    rideable_type,
    member_casual,
    COUNT(*) AS Total_Rides,
    CAST(AVG(ride_length_minutes) AS DECIMAL(10,2)) AS Average_Ride_Length
FROM Cyclistic_Trips
GROUP BY
    rideable_type,
    member_casual;
GO

/*
========================================================
VIEW 2: CUSTOMER SUMMARY
========================================================

Purpose:
Summarise ride volume, average ride duration and
percentage contribution by customer category.
*/

CREATE VIEW [dbo].[vw_customer_summary] AS
SELECT
    member_casual,
    COUNT(*) AS Total_Rides,
    CAST(AVG(ride_length_minutes) AS DECIMAL(10,2)) AS Average_Ride_Length,
    CAST(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER()
        AS DECIMAL(5,2)
    ) AS Percentage
FROM Cyclistic_Trips
GROUP BY member_casual;
GO

/*
========================================================
VIEW 3: EXECUTIVE KPIs
========================================================

Purpose:
Generate high-level performance indicators for the
Cyclistic bike-share analysis.

Metrics include:
- Total rides
- Member and casual ride counts
- Customer category percentages
- Average ride durations
- Longest ride
- Earliest and latest trip timestamps
*/

CREATE VIEW [dbo].[vw_executive_kpis] AS

SELECT
    COUNT(*) AS Total_Rides,

    SUM(CASE
            WHEN member_casual = 'member'
            THEN 1
            ELSE 0
        END) AS Total_Members,

    SUM(CASE
            WHEN member_casual = 'casual'
            THEN 1
            ELSE 0
        END) AS Total_Casual,

    CAST(
        SUM(CASE WHEN member_casual = 'member' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Member_Percentage,

    CAST(
        SUM(CASE WHEN member_casual = 'casual' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Casual_Percentage,

    CAST(
        AVG(CASE
                WHEN member_casual = 'member'
                THEN ride_length_minutes
            END)
        AS DECIMAL(10,2)
    ) AS Avg_Member_Ride_Minutes,

    CAST(
        AVG(CASE
                WHEN member_casual = 'casual'
                THEN ride_length_minutes
            END)
        AS DECIMAL(10,2)
    ) AS Avg_Casual_Ride_Minutes,

    MAX(ride_length_minutes) AS Longest_Ride_Minutes,

    MIN(started_at) AS Earliest_Ride,

    MAX(started_at) AS Latest_Ride

FROM Cyclistic_Trips;
GO

/*
========================================================
VIEW 4: HOURLY USAGE
========================================================

Purpose:
Analyse hourly riding patterns by customer category.

The view provides ride counts and average ride duration
for each hour of the day.
*/

CREATE VIEW [dbo].[vw_hourly_usage] AS
SELECT
    hour_of_day,
    RIGHT('0' + CAST(hour_of_day AS VARCHAR(2)), 2) + ':00' AS Hour_Label,
    member_casual,
    COUNT(*) AS Total_Rides,
    CAST(AVG(ride_length_minutes) AS DECIMAL(10,2)) AS Average_Ride_Length
FROM Cyclistic_Trips
GROUP BY
    hour_of_day,
    member_casual;
GO

/*
========================================================
VIEW 5: MONTHLY TRENDS
========================================================

Purpose:
Analyse monthly ride volumes and average ride duration
by customer category.
*/

CREATE VIEW [dbo].[vw_monthly_trends] AS
SELECT
    MONTH(started_at) AS Month_Number,
    ride_month,
    member_casual,
    COUNT(*) AS Total_Rides,
    CAST(AVG(ride_length_minutes) AS DECIMAL(10,2)) AS Average_Ride_Length
FROM Cyclistic_Trips
GROUP BY
    MONTH(started_at),
    ride_month,
    member_casual;
GO

/*
========================================================
VIEW 6: RIDE LENGTH DISTRIBUTION
========================================================

Purpose:
Group rides into duration categories and compare
ride volumes between annual members and casual riders.
*/

CREATE VIEW [dbo].[vw_ride_length_distribution] AS

SELECT
    CASE
        WHEN ride_length_minutes < 10
            THEN 'Under 10 Minutes'
        WHEN ride_length_minutes BETWEEN 10 AND 19
            THEN '10–19 Minutes'
        WHEN ride_length_minutes BETWEEN 20 AND 29
            THEN '20–29 Minutes'
        WHEN ride_length_minutes BETWEEN 30 AND 44
            THEN '30–44 Minutes'
        WHEN ride_length_minutes BETWEEN 45 AND 59
            THEN '45–59 Minutes'
        ELSE '60+ Minutes'
    END AS Ride_Length_Group,

    member_casual,

    COUNT(*) AS Total_Rides

FROM Cyclistic_Trips

GROUP BY
    CASE
        WHEN ride_length_minutes < 10
            THEN 'Under 10 Minutes'
        WHEN ride_length_minutes BETWEEN 10 AND 19
            THEN '10–19 Minutes'
        WHEN ride_length_minutes BETWEEN 20 AND 29
            THEN '20–29 Minutes'
        WHEN ride_length_minutes BETWEEN 30 AND 44
            THEN '30–44 Minutes'
        WHEN ride_length_minutes BETWEEN 45 AND 59
            THEN '45–59 Minutes'
        ELSE '60+ Minutes'
    END,
    member_casual;
GO

-- =====================================================
-- VIEW 7: SEASONAL BEHAVIOUR
-- Purpose: Compare riding patterns across seasons
-- for annual members and casual riders.
-- =====================================================

CREATE VIEW [dbo].[vw_seasonal_behavior] AS
SELECT
    CASE season
        WHEN 'Winter' THEN 1
        WHEN 'Spring' THEN 2
        WHEN 'Summer' THEN 3
        WHEN 'Autumn' THEN 4
    END AS Season_Number,
    season,
    member_casual,
    COUNT(*) AS Total_Rides,
    CAST(AVG(ride_length_minutes) AS DECIMAL(10,2)) AS Average_Ride_Length
FROM Cyclistic_Trips
GROUP BY
    season,
    member_casual;
GO

-- =====================================================
-- VIEW 8: TOP 5 BUSIEST STARTING STATIONS
-- Purpose: Identify the five starting stations
-- with the highest ride volumes.
-- =====================================================

CREATE VIEW [dbo].[vw_top5_busiest_stations] AS

SELECT TOP (5)
    start_station_name,
    COUNT(*) AS Total_Rides,
    COUNT(DISTINCT member_casual) AS Customer_Types,
    CAST(AVG(ride_length_minutes) AS DECIMAL(10,2)) AS Avg_Ride_Length_Minutes
FROM Cyclistic_Trips
WHERE start_station_name IS NOT NULL
GROUP BY start_station_name
ORDER BY Total_Rides DESC;
GO

-- =====================================================
-- VIEW 9: TOP 5 BUSIEST STATIONS BY CUSTOMER TYPE
-- Purpose: Compare member and casual rider activity
-- at the five busiest starting stations.
-- =====================================================

CREATE VIEW [dbo].[vw_top5_busiest_stations_by_customer] AS

WITH RankedStations AS
(
    SELECT
        start_station_name,
        COUNT(*) AS Total_Rides
    FROM Cyclistic_Trips
    WHERE start_station_name IS NOT NULL
    GROUP BY start_station_name
)

SELECT
    c.start_station_name,
    c.member_casual,
    COUNT(*) AS Total_Rides,
    CAST(AVG(c.ride_length_minutes) AS DECIMAL(10,2))
        AS Avg_Ride_Length_Minutes
FROM Cyclistic_Trips c
INNER JOIN
(
    SELECT TOP (5) start_station_name
    FROM RankedStations
    ORDER BY Total_Rides DESC
) t
    ON c.start_station_name = t.start_station_name
GROUP BY
    c.start_station_name,
    c.member_casual;
GO

-- =====================================================
-- VIEW 10: WEEKLY RIDING BEHAVIOUR
-- Purpose: Compare member and casual rider activity
-- across the seven days of the week.
-- =====================================================

CREATE VIEW [dbo].[vw_weekly_riding_behavior] AS

SELECT
    CASE day_of_week
        WHEN 'Monday' THEN 1
        WHEN 'Tuesday' THEN 2
        WHEN 'Wednesday' THEN 3
        WHEN 'Thursday' THEN 4
        WHEN 'Friday' THEN 5
        WHEN 'Saturday' THEN 6
        WHEN 'Sunday' THEN 7
    END AS Day_Number,
    day_of_week,
    member_casual,
    COUNT(*) AS Total_Rides,
    CAST(AVG(ride_length_minutes) AS DECIMAL(10,2)) AS Average_Ride_Length
FROM Cyclistic_Trips
GROUP BY
    day_of_week,
    member_casual;
GO
