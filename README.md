# Manufacturing Performance Analysis – 2025

## Project Overview

This project analyzes manufacturing and operational performance throughout 2025 using SQL and MySQL.

The objective is to transform raw production and machine downtime data into meaningful operational insights by evaluating production trends, production line performance, operational stability, product efficiency, product mix, and downtime patterns.

The analysis focuses on identifying performance variations, evaluating resource utilization, and highlighting potential operational improvement opportunities to support data-driven decision-making in a manufacturing environment.

## Business Objectives

The project addresses nine key business questions:

1. **Monthly Production KPIs:** Calculate monthly production volume, operating hours, energy consumption, number of production operations, and active production lines.

2. **Monthly Production Growth:** Measure month-over-month production changes, calculate growth percentages, and identify the months with the highest growth and largest decline.

3. **Production Line Performance:** Evaluate production lines based on total output, operating hours, average production per operation, production per hour, and energy consumption per unit.

4. **Production Line Dependency & Efficiency:** Assess each line's contribution to total factory production and compare productivity and energy efficiency across production lines.

5. **Production Stability & Volatility:** Analyze monthly production fluctuations using statistical measures to identify the most and least stable production lines.

6. **Product Efficiency Analysis:** Compare product types based on production output per operating hour and energy consumption per unit.

7. **Production Line & Product Mix Analysis:** Examine product distribution across production lines, identify dominant product types, and evaluate production mix patterns.

8. **Production Trend Analysis:** Analyze monthly production trends using month-over-month growth, three-month moving averages, and sustained improvement or decline classifications.

9. **Downtime & Operational Impact:** Identify production lines with the highest downtime, analyze the main downtime causes, and explore the relationship between downtime and production efficiency.

## Dataset Structure

The analysis uses two relational tables:

### 1. Production

Contains production and resource consumption records.

| Column | Description |
|---|---|
| production_id | Unique production record identifier |
| production_date | Date of production |
| line_id | Production line identifier |
| product_type | Manufactured product category |
| quantity_produced | Production output quantity |
| production_hours | Production operating hours |
| energy_consumption | Energy consumed during production |

### 2. Machine Downtime

Contains machine downtime records and their associated causes.

| Column | Description |
|---|---|
| downtime_id | Unique downtime record identifier |
| production_id | Associated production record |
| line_id | Production line identifier |
| downtime_hours | Duration of downtime |
| downtime_reason | Recorded reason for downtime |

**Analysis Period:** January 1, 2025 – December 31, 2025.

## Tools & Technologies

- **MySQL:** Data querying and analysis.
- **SQL:** Data aggregation, transformation, calculations, and performance analysis.
- **Window Functions:** `LAG()`, `DENSE_RANK()`, `AVG()`, `SUM()`, `STDDEV_POP()`, and other analytical functions.
- **CTEs (Common Table Expressions):** Organizing complex analytical queries into structured and readable steps.
- **Date Functions:** Monthly grouping and time-based comparisons.

## Key Analytical Methods

The project applies several SQL-based analytical techniques:

- **KPI Analysis:** Aggregating production volume, operating hours, and energy consumption.
- **Month-over-Month (MoM) Analysis:** Measuring production growth and decline.
- **Productivity Metrics:** Calculating production output per operating hour.
- **Energy Efficiency:** Measuring energy consumption per production unit.
- **Statistical Stability Analysis:** Using standard deviation, Coefficient of Variation (CV), Range Ratio (RR), and Mean Absolute Monthly Change (MAMC).
- **Time Series Analysis:** Applying moving averages and window functions to identify production trends.
- **Product Mix Analysis:** Calculating each product type's contribution to individual production lines.
- **Downtime Analysis:** Measuring downtime hours, downtime frequency, downtime causes, and downtime ratios.

## Analytical Assumptions

- The analysis is restricted to production records from 2025.
- Monthly growth is calculated relative to the previous month's production.
- A ±2% threshold is used as an analytical assumption to classify monthly production changes:
  - Improving: Growth above +2%.
  - Stable: Growth between -2% and +2%.
  - Declining: Growth below -2%.
- Sustained improvement or decline requires the monthly growth rate to remain above +2% or below -2%, respectively, for three consecutive monthly periods.
- Production stability is evaluated using the Coefficient of Variation (CV), where a lower CV indicates more consistent monthly production relative to its average.
- Energy efficiency is measured as energy consumption per unit produced, where lower values indicate better energy efficiency.
- Downtime ratio is calculated as total downtime hours divided by total production operating hours, multiplied by 100.

These thresholds and metrics are analytical definitions used in this project and should be interpreted in the context of the available dataset.

## Repository Structure

```text
Manufacturing-Performance-Analysis-2025/
│
├── README.md
│
├── SQL/
│   ├── Q1_Monthly_Production_KPIs.sql
│   ├── Q2_Monthly_Production_Growth.sql
│   ├── Q3_Production_Line_Performance.sql
│   ├── Q4_Line_Dependency_and_Efficiency.sql
│   ├── Q5_Production_Stability_and_Volatility.sql
│   ├── Q6_Product_Efficiency.sql
│   ├── Q7_Product_Mix_Analysis.sql
│   ├── Q8_Production_Trend_Analysis.sql
│   └── Q9_Downtime_Analysis.sql
│
└── Results/
    └── [Analysis outputs and reports]
```

*The folder structure represents the proposed organization of the project repository.*

## Project Outcome

This project demonstrates the application of SQL for manufacturing performance analysis, combining operational KPIs, statistical measurements, and time-series techniques to investigate production efficiency and operational challenges.

The analysis provides a structured foundation for identifying production performance gaps, evaluating resource utilization, understanding downtime patterns, and supporting continuous improvement initiatives.

---

**Author:** [shathaAbdelhalim]

**Project:** Manufacturing Performance Analysis – 2025

**Database:** MySQL
