# Cyclistic Bike-Share Analysis (2025)

## Google Data Analytics Professional Certificate – Capstone Case Study

**Author:** Michael Muema Masaku  
**Tools:** SQL Server (SSMS), SQL Server Express, Microsoft Excel, Power BI Desktop, GitHub

---

## 1. Project Overview

This project analyzes Cyclistic's 2025 bike-share trip data to understand how annual members and casual riders use the company's bicycles differently.

The analysis follows the Google Data Analytics framework: **Ask, Prepare, Process, Analyze, Share, and Act.**

Using SQL Server, I consolidated and cleaned more than 5.5 million trip records, performed exploratory and comparative analysis, developed ten analytical SQL views, and built an interactive Power BI dashboard.

The objective was to translate customer riding patterns into actionable insights that could help Cyclistic improve its marketing strategy and convert more casual riders into annual members.

## 2. Business Task – Ask

Cyclistic is a fictional bike-share company operating in Chicago. Its customers primarily fall into two categories:

- **Casual riders:** Customers who purchase single-ride or full-day passes.
- **Annual members:** Customers who purchase annual memberships.

The company's financial analysis indicates that annual members contribute more consistently to its business. However, casual riders represent an opportunity for membership growth.

The marketing team wants to understand how these two customer groups use Cyclistic bikes differently.

### Primary business question

**How do annual members and casual riders use Cyclistic bikes differently, and how can these differences inform strategies to convert casual riders into annual members?**

### Analytical objectives

1. Compare total rides and customer-group contribution.
2. Examine differences in average ride duration.
3. Identify hourly and weekly riding patterns.
4. Investigate monthly and seasonal riding trends.
5. Compare preferences across bike types.
6. Identify the busiest starting stations and their customer composition.
7. Translate the findings into practical marketing recommendations.

## 3. Data Sources – Prepare

The analysis used Cyclistic's historical trip data, made available by Motivate International Inc. for the Google Data Analytics capstone case study.

The dataset consisted of twelve monthly CSV files covering January to December 2025.

Each trip record included information such as:

- Ride ID
- Rideable type
- Started and ended timestamps
- Starting station name and ID
- Ending station name and ID
- Starting and ending coordinates
- Customer type (`member` or `casual`)

### Dataset consolidation

The twelve monthly files were imported into SQL Server staging tables and subsequently consolidated into a master table:

`dbo.Cyclistic_Trips`

| Dataset stage | Records |
|---|---:|
| Combined staging records | 5,552,994 |
| Invalid negative-duration records removed | 29 |
| Final master table | 5,552,965 |

The final master table contained 18 columns, including analytical fields created during data preparation.

**Reporting-period note:** Although the source files cover January–December 2025, the imported timestamps range from 31 December 2024 to 31 December 2025. The analysis therefore preserves the actual timestamps in the source records rather than silently changing their dates.

## 4. Data Cleaning and Preparation – Process

Data preparation was one of the most challenging stages of this project. Data preparation was performed using SQL Server Management Studio.

Several issues were encountered during the initial import process. These were investigated and resolved before proceeding with the analysis. The main objective was to create a consistent dataset suitable for customer segmentation, trend analysis, and dashboard development.

### 4.1 Data import and consolidation

The twelve monthly CSV files were imported into SQL Server and subsequently consolidated into a single master table:

Cyclistic_Trips

The monthly files were initially imported into separate staging tables. Their records were then appended into the master table using SQL INSERT INTO and UNION ALL.

This approach provided a centralized dataset for subsequent cleaning, transformation and analysis.

### 4.2 SQL Server Database Creation

A dedicated SQL Server database was established to store the Cyclistic trip data.

A master table named Cyclistic_Trips was manually created with appropriate column data types.

The monthly CSV files were imported into SQL Server using the SQL Server Import and Export Wizard.

## 4.3 Date and Time Conversion Issues

During the initial import attempts, the started_at and ended_at columns were incorrectly interpreted as dates associated with the year 1900.

This was inconsistent with the original 2025 dataset.

## Investigation:

The original CSV files were opened using Notepad to inspect the underlying values.

The timestamps were confirmed to be stored in the following format:

2025-01-01 00:23:54

## Resolution:

The import configuration and column data types were reviewed to ensure that SQL Server correctly interpreted the timestamp values.

The columns were configured using DATETIME2 to preserve the original date and time information.

## 4.4 Station Name Truncation

The Import Wizard initially encountered errors when processing long station names.

An example was:

Kildare Ave & 85th St (Kostner Ave & 87th St TEMPORARY)

The automatically inferred column width was insufficient to accommodate some station names.

## Resolution:

The station name columns were assigned an appropriately larger character capacity using:

NVARCHAR(255)

This prevented truncation during subsequent imports.

## 4.5 Missing Coordinate Values

The import process also encountered errors because some records contained missing destination coordinates.

Affected columns included:

end_lat

end_lng

## Resolution:

The relevant columns were configured to allow NULL values.

Missing geographical coordinates were preserved rather than replacing them with assumed values or unnecessarily deleting otherwise usable ride records.

## 4.6 Consolidating the Monthly Data

After successfully importing all twelve monthly files, the records were consolidated into the master table.

UNION ALL was used to combine the monthly staging datasets.

Unlike UNION, which removes duplicate rows, UNION ALL retains all records.

This was appropriate for the consolidation process because the objective was to preserve the original trip observations.

## 4.7 Duplicate Validation

Ride identifiers were inspected to evaluate the uniqueness of individual trip records.

The purpose was to identify duplicate ride IDs that could distort ride counts and customer comparisons.

Duplicate validation was treated separately from monthly data consolidation to avoid assuming that successful imports automatically guaranteed data integrity.

## 4.8 Invalid Ride Duration Investigation

The dataset was examined for records in which the ride ended before it started.

The validation condition was:

ended_at < started_at

## Findings:

29 rides were identified with negative durations.

All 29 records occurred in November.

These records were considered analytically invalid.

## Action taken:

The 29 invalid records were removed from the analytical dataset.

This prevented impossible ride durations from affecting the subsequent calculations.

## 4.9 Long Ride Duration Investigation

An additional investigation was conducted to identify unusually long rides.

A threshold of 24 hours was used to identify extended-duration trips.

Findings:

5,676 rides exceeded 24 hours.

All identified rides belonged to casual riders.

All identified rides used classic bikes.

The longest recorded ride lasted 1,574 minutes, approximately 26.2 hours.

## Analytical treatment:

Unlike the records with negative durations, these trips had logically ordered timestamps, with the ending time occurring after the starting time.

They were retained in the dataset rather than automatically classified as invalid.

However, timestamp consistency alone does not prove that an extended ride represents genuine continuous bicycle usage. These records were therefore treated as potential outliers requiring cautious interpretation.

This distinction was important because unusually long durations can substantially influence average ride-duration calculations.

## 5. Feature Engineering
After preparing the dataset, additional analytical fields were created to support deeper comparisons of customer behaviour.

| Feature | Description | Analytical purpose |
|---|---|---|
| `ride_length_minutes` | Duration of each ride in minutes | Compare trip duration |
| `day_of_week` | Day on which the ride started | Identify weekly patterns |
| `ride_month` | Month in which the ride started | Examine monthly trends |
| `season` | Season derived from the ride date | Investigate seasonal behaviour |
| `hour_of_day` | Hour in which the ride started | Examine hourly demand |

These fields made it possible to investigate how customer behaviour changes across time.

## 5.1 Ride Length

Ride duration was calculated using the difference between the ending and starting timestamps.

The resulting variable:

ride_length_minutes

was used to compare the average duration of member and casual trips.

## 5.2 Day of Week

The day of the week was extracted from started_at.

This enabled comparisons between:

Monday to Friday

Saturday and Sunday

The objective was to identify whether annual members demonstrate stronger weekday usage while casual riders are more active during weekends.

## 5.3 Month

The month was extracted from the starting timestamp.

This enabled monthly comparisons and identification of changes in riding activity throughout the year.

## 5.4 Season

The month variable was mapped into four seasonal categories:

Winter

Spring

Summer

Autumn

Seasonal grouping was used to investigate how weather-related demand patterns influence casual and member ridership.

## 5.5 Hour of Day

The starting hour was extracted from the trip timestamp.

This created an hourly usage dimension that could be used to identify potential morning and evening commuting peaks and differences in leisure riding patterns.

## 6. SQL Analysis – Analyze

SQL Server was used to perform exploratory data analysis, calculate key performance indicators, and create reusable analytical views.

The analysis focused on customer segmentation, riding duration, bike preferences, temporal patterns, and station activity.

### 6.1 Analytical SQL views

Ten SQL views were developed to organize the analysis.

| No. | SQL view | Purpose |
|---:|---|---|
| 1 | `vw_bike_type_analysis` | Compares bike-type usage between customer groups |
| 2 | `vw_customer_summary` | Summarizes rides, average duration, and customer-group percentages |
| 3 | `vw_executive_kpis` | Provides high-level business performance indicators |
| 4 | `vw_hourly_usage` | Examines riding activity by hour |
| 5 | `vw_monthly_trends` | Compares monthly riding patterns |
| 6 | `vw_ride_length_distribution` | Examines the distribution of ride durations |
| 7 | `vw_seasonal_behavior` | Compares seasonal riding behaviour |
| 8 | `vw_top5_busiest_stations` | Identifies the five busiest starting stations |
| 9 | `vw_top5_busiest_stations_by_customer` | Compares busy stations by customer type |
| 10 | `vw_weekly_riding_behavior` | Examines riding patterns across the days of the week |

These views provided structured datasets for reporting and Power BI visualization.

## 6.1.1 Executive KPI Analysis

## View: vw_executive_kpis

This view provides an overview of Cyclistic's overall riding activity and compares the two customer segments.

## Metrics include:

Total rides.

Total member rides.

Total casual rides.

Member ride percentage.

Casual ride percentage.

Average member ride duration.

Average casual ride duration.

Longest recorded ride.

## Business question:

What is the overall composition of Cyclistic's customer activity?

## 6.1.2 Customer Behavior Analysis

## View: vw_customer_summary

This analysis compares annual members and casual riders using total ride counts, proportions and average ride durations.

## Business question:

How do the two customer segments differ in their overall riding behavior?

## 6.1.3 Weekly Riding Behavior

## View: vw_weekly_riding_behavior

This analysis examines ride volumes and average ride durations across the days of the week.

## Business question:

Do annual members and casual riders demonstrate different weekday and weekend usage patterns?

## 6.1.4 Monthly Riding Trends

## View: vw_monthly_trends

This analysis investigates changes in riding activity throughout the twelve months of 2025.

## Business question:

How does riding demand change throughout the year?

## 6.1.5 Seasonal Behavior

## View: vw_seasonal_behavior

This analysis groups riding activity into four seasons to investigate differences in seasonal demand.

## Business question:

How does seasonality influence member and casual rider behavior?

## 6.1.6 Hourly Usage Analysis

## View: vw_hourly_usage

This analysis evaluates ride frequency across the 24 hours of the day.

It supports the identification of:

Morning usage peaks.

Evening usage peaks.

Midday riding activity.

Differences in hourly patterns between customer groups.

## Business question:

When do annual members and casual riders use Cyclistic bikes?

## 6.1.7 Bike Type Preference

View: vw_bike_type_analysis

This analysis compares the use of available bike types across customer segments.

The investigation focuses on classic and electric bicycle usage.

## Business question:

Do annual members and casual riders demonstrate different bike preferences?

## 6.1.8 Top Five Busiest Stations

## View: vw_top5_busiest_stations_by_customer

This analysis identifies the five busiest starting stations and compares ride volumes between members and casual riders.

The view supports the investigation of customer composition across high-demand locations.

## Business question:

Which starting stations generate the highest activity, and how do the two customer segments use them?

## 6.1.9 Ride Length Distribution

## View: vw_ride_length_distribution

Ride durations were grouped into intervals to examine the distribution of short, medium and extended trips.

The categories include:

Ride Duration        Category

Under 10 minutes      Short rides

10–19 minutes         Short-to-medium rides

20–29 minutes          Medium rides

30–44 minutes          Extended rides

45–59 minutes          Long rides

60+ minutes             Very long rides

The distribution was compared across annual members and casual riders.

## Business question:

How does the distribution of trip durations differ between the two customer segments?

## 7. Power BI Dashboard – Share

Power BI Desktop was used to transform the SQL analytical outputs into an interactive business intelligence dashboard.

The dashboard was designed to communicate the most important findings while allowing users to explore different dimensions of customer behavior.

## Dashboard Objectives

Present executive-level performance indicators.

Compare annual members and casual riders.

Highlight differences in temporal riding behavior.

Identify bike preferences.

Examine station utilization.

Explore trip-duration patterns.

## 7.1 Executive KPI Cards

The dashboard incorporates KPI cards displaying:

Total Rides

Annual Members

Casual Riders

Average Member Ride Duration

Average Casual Ride Duration

These indicators provide an immediate overview of customer activity.

## 7.2 Customer Composition

## Visual: Donut Chart

The donut chart compares member and casual ride volumes.

It provides a quick understanding of the contribution of each customer segment to total riding activity.

## 7.3 Average Ride Duration

## Visual: Clustered Bar Chart

This visual compares average ride duration between annual members and casual riders.

It helps establish whether one customer segment consistently takes longer trips.

## 7.4 Weekly Riding Behavior

## Visual: Clustered Column Chart

Displays ride volumes across the seven days of the week.

The comparison helps identify differences between routine weekday usage and weekend leisure activity.

## 7.5 Monthly Riding Trends

## Visual: Line Chart

Shows how ride volumes change from January through December.

This visual supports the identification of seasonal fluctuations and periods of increased demand.

## 7.6 Seasonal Riding Behavior

## Visual: Stacked Column Chart

Compares member and casual ride volumes across winter, spring, summer and autumn.

It helps establish whether the two customer groups respond differently to seasonal changes.

## 7.7 Hourly Usage Patterns

## Visual: Line Chart

Displays ride activity across the 24 hours of the day.

This is particularly useful for identifying potential commuting peaks and contrasting them with leisure-oriented usage.

## 7.8 Bike Type Preferences

## Visual: Stacked Bar Chart

Compares the number of rides taken using different bicycle types across the two customer segments.

## 7.9 Top Five Busiest Stations

## Visual: Stacked Horizontal Bar Chart

Displays the five busiest starting stations, segmented by customer type.

This provides an opportunity to identify locations where membership marketing could be concentrated.

## 7.10 Ride Length Distribution

## Visual: Stacked Column Chart

Displays the number of rides falling into each duration category.

The chart makes it easier to compare short, medium and extended trips across the two customer segments.


## 8. Key Findings

The analysis identified several differences between annual members and casual riders.

### 8.1 Annual members account for the majority of rides

| Customer type | Total rides | Percentage |
|---|---:|---:|
| Annual members | 3,553,477 | 63.99% |
| Casual riders | 1,999,488 | 36.01% |
| **Total** | **5,552,965** | **100%** |

Annual members generated approximately 64% of all recorded rides, demonstrating their importance to Cyclistic's overall riding activity.

Casual riders nevertheless accounted for more than one-third of all rides, representing a substantial audience for potential membership marketing.

### 8.2 Casual riders take longer trips on average

| Customer type | Average ride duration |
|---|---:|
| Annual members | 12 minutes |
| Casual riders | 22 minutes |

Casual riders averaged approximately 22 minutes per trip, compared with 12 minutes for annual members.

This indicates different usage patterns and suggests that casual riders may have different riding needs or motivations.

### 8.3 Members demonstrate stronger weekday usage patterns

The weekly and hourly analysis identified differences in how the two customer groups distribute their rides.

Annual members exhibit stronger weekday riding patterns, including morning and evening activity peaks. This is consistent with routine or commuter-related use, although trip-purpose information was not directly available in the dataset.

### 8.4 Casual riding is more seasonal and weekend-oriented

Casual riders demonstrate stronger seasonal variation, with higher activity during warmer months and weekends.

This suggests that recreational and leisure-related riding may be an important part of casual customer behaviour.

### 8.5 Bike-type preferences differ across customer groups

The bike-type analysis identified electric bikes as the dominant category in overall usage.

The comparison of customer groups also provides an opportunity to understand how bike preferences relate to membership status and riding behaviour.

### 8.6 Extended rides are concentrated among casual riders

The analysis identified 5,676 rides exceeding 24 hours. All were associated with casual riders using classic bikes.

These unusually long rides are an important data-quality and customer-behaviour consideration. They should not be assumed to represent typical casual riding behaviour.

### 8.7 Busy stations provide potential marketing opportunities

The station analysis identified the busiest starting locations and compared their usage by customer group.

These locations can help Cyclistic identify where targeted membership campaigns may reach active casual riders.

## 9. Business Recommendations – Act

Based on the observed riding patterns, the following three recommendations are proposed.

### Recommendation 1: Introduce seasonal membership campaigns

Cyclistic should develop targeted membership campaigns during periods of increased casual riding activity.

**Proposed actions:**

- Run membership promotions during warmer months.
- Use weekend-focused campaigns to reach casual riders.
- Promote the convenience and benefits of annual membership before and during periods of higher demand.
- Test campaign performance against membership conversion rates.

**Business objective:** Convert seasonal casual riders into recurring annual members.

### Recommendation 2: Target frequent and longer-duration casual riders

Casual riders average longer trips than annual members. Cyclistic should investigate whether frequent casual customers would benefit from annual membership.

**Proposed actions:**

- Identify casual riders with repeated usage patterns, where privacy-compliant data permits.
- Target these customer segments with personalized membership offers.
- Communicate the convenience and benefits of annual membership.
- Test conversion campaigns using actual membership uptake rather than assuming longer trips automatically make membership more economical.

**Business objective:** Identify high-engagement casual riders with potential to become annual members.

### Recommendation 3: Use high-traffic stations as marketing touchpoints

Cyclistic should use the busiest starting stations as potential locations for targeted membership awareness campaigns.

**Proposed actions:**

- Prioritize stations with substantial casual-rider activity.
- Use station-level insights to guide campaign placement.
- Promote membership benefits through digital and physical marketing touchpoints.
- Measure campaign engagement and subsequent membership conversions.

**Business objective:** Reach potential members at locations where they already use Cyclistic services.

## 10. Tools and Technologies

| Tool | Application |
|---|---|
| SQL Server Express | Database environment |
| SQL Server Management Studio (SSMS) | Data import, cleaning, validation, and analysis |
| Microsoft Excel | Supporting data inspection |
| Power BI Desktop | Data visualization and dashboard development |
| GitHub | Version control and portfolio publication |
| GitHub Desktop | Repository management |

## 11 Technical Skills Demonstrated

This project demonstrates practical application of several data analytics and business intelligence skills.

## SQL Server

Database and table creation.

CSV data ingestion.

Data consolidation using UNION ALL.

Data type management.

Data validation.

Duplicate identification.

NULL value handling.

Date and time manipulation.

Feature engineering.

Aggregate functions.

Conditional logic using CASE.

SQL views.

Exploratory data analysis.

Business-oriented analytical queries.

## Power BI

SQL Server data connectivity.

Data loading.

Data modeling.

KPI card development.

Donut charts.

Clustered column charts.

Stacked bar charts.

Line charts.

Interactive slicers.

Cross-filtering.

Visual formatting.

Business intelligence reporting.

## Analytical and Business Skills

Problem definition.

Data preparation.

Data quality assessment.

Exploratory data analysis.

Behavioral segmentation.

Temporal analysis.

Outlier investigation.

Business insight generation.

Data storytelling.

Strategic recommendations.

## Key Learning

One of the most important lessons from this project was that successful data import does not necessarily mean that data is ready for analysis.

Data must be inspected, validated and transformed before analytical conclusions can be trusted.

The investigation of negative and unusually long ride durations reinforced the importance of distinguishing between invalid observations and legitimate but atypical records.

## 12. Project Limitations

Several considerations should be kept in mind when interpreting the findings.

1. The analysis covers one calendar year, so conclusions about long-term behavioral changes should be made cautiously.

2. Missing station information and coordinates may limit some geographical analyses.

3. Extended-duration rides may include unusual rental or docking circumstances and require additional validation.

4. Ride volume does not necessarily represent the number of unique customers because an individual can take multiple rides.

5. The dataset describes historical usage and does not, by itself, establish why customers choose particular membership options.

6. The analysis does not directly measure membership profitability, customer lifetime value or conversion rates.

7. Further analysis using membership pricing, customer retention and transaction data would strengthen the financial case for the recommendations.

## 13. Conclusion

The Cyclistic Bike-Share Analysis demonstrates an end-to-end data analytics workflow, transforming twelve monthly CSV files into a consolidated analytical dataset and subsequently developing business-focused insights using SQL Server and Power BI.

Through data cleaning, validation, feature engineering and behavioral analysis, the project establishes a structured approach to understanding differences between annual members and casual riders.

The analysis explores customer composition, ride duration, weekly and monthly trends, seasonal demand, hourly usage, bicycle preferences, station activity and ride-length distribution.

The findings provide a foundation for targeted customer acquisition and membership conversion strategies.

Ultimately, the project demonstrates how data can be transformed into meaningful business intelligence to support better marketing decisions and operational planning.

From raw data to actionable insights: turning data into decisions. 