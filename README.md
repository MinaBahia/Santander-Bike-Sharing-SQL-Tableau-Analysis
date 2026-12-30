# Santander Bike-Sharing Analysis | SQL & Tableau

## Project Overview

This project presents an end-to-end analysis of London's Santander bike-sharing scheme between 2016 and 2019 using PostgreSQL and Tableau.

The project analyses over 41 million original rental records to investigate cycling demand, seasonal trends, journey duration, station popularity, docking capacity and operational inefficiencies.

The objective is to transform large-scale transport data into meaningful insights that support operational planning, resource allocation and data-driven decision-making.

## Project Scope

| Metric | Result |
|---|---:|
| Original rental records | 41,135,383 |
| Reporting period | 2016–2019 |
| Annual datasets | 4 |
| Stations in reference dataset | 783 |
| Total docking capacity | 20,572 |
| Recorded calendar days | 1,445 |
| Tableau dashboards | 4 |
| Tableau worksheets | 15 |

## Tools and Technologies

- PostgreSQL
- SQL
- Tableau
- Data Cleaning and Transformation
- Exploratory Data Analysis (EDA)
- Geographical Data Visualisation
- Business Intelligence

## Dataset

The project uses four annual bike-sharing datasets and a station reference dataset.

| Dataset | Original Records |
|---|---:|
| Santander 2016 | 10,178,251 |
| Santander 2017 | 10,205,185 |
| Santander 2018 | 10,441,884 |
| Santander 2019 | 10,310,063 |
| **Total** | **41,135,383** |

The rental datasets contain rental identifiers, bicycle identifiers, departure and arrival stations, and journey timestamps.

The station reference dataset contains station names, geographical coordinates and docking capacity.

## Project Methodology

### 1. Data Exploration

- Investigated table structures and data types.
- Calculated annual record counts.
- Examined date coverage and monthly data availability.
- Identified unique bicycles and stations.
- Investigated station docking capacity.

### 2. Data Quality Assessment

Performed extensive data quality checks to identify:

- Missing values
- Potential duplicate journeys
- Invalid journey durations
- Unmatched station identifiers
- Missing calendar dates
- Invalid geographical coordinates
- Invalid docking capacity values

### 3. Data Cleaning

- Combined four annual datasets using UNION ALL.
- Excluded journeys with missing start or end timestamps.
- Excluded journeys with zero or negative durations.
- Retained unusually long journeys for operational analysis.
- Excluded journeys exceeding 24 hours from typical duration calculations.
- Used LEFT JOIN operations to preserve rental records with unmatched station information.

### 4. Feature Engineering

Created analytical variables including:

- Trip duration in minutes
- Trip year and month
- Hour of departure
- Day of the week
- Weekday and weekend classifications
- Seasonal classifications
- Station arrivals and departures
- Net station flow
- Total station activity
- Activity per dock
- Year-on-year demand growth

### 5. SQL Analysis

Developed analytical queries to investigate:

- Annual and monthly cycling demand
- Year-on-year growth
- Seasonal demand patterns
- Hourly and daily demand
- Weekday versus weekend usage
- Average and median journey duration
- Most and least popular stations
- Station arrival and departure imbalances
- Unusually long rentals
- Station activity relative to docking capacity

### 6. Tableau Data Preparation

Created three aggregated reporting datasets to support efficient Tableau visualisation.

| Dataset | Purpose |
|---|---|
| demand_analysis | Temporal demand patterns and trip metrics |
| station_performance | Station activity, geographical locations and operational metrics |
| annual_duration_statistics | Annual journey duration statistics |

Aggregating the data in PostgreSQL reduces the volume of data required for dashboard reporting.

## Data Quality Findings

The SQL investigation identified several important data quality issues.

| Data Quality Issue | Finding |
|---|---:|
| Negative journey durations | 182 |
| Zero-duration journeys | 12,861 |
| Journeys exceeding 24 hours | 10,285 |
| Potential duplicate journey groups in 2016 | 32 |
| Potential duplicate journey groups in 2017 | 37 |
| Missing calendar days | 16 |
| Journeys associated with unmatched station 434 | 137 |

Station 434 was identified as an arrival-only location with no matching record in the station reference dataset.

Missing calendar dates were identified during January 2016 and March 2017.

These findings informed the cleaning methodology and analytical limitations.

## Tableau Dashboards

The Tableau workbook contains four interactive dashboards and 15 analytical worksheets.

### 1. Executive Overview

Provides a high-level summary of bike-sharing performance through key indicators and demand trends.

### 2. Demand Patterns

Investigates temporal cycling behaviour, including:

- Monthly demand trends
- Seasonal demand
- Hourly demand heatmaps
- Day-of-week demand
- Weekday versus weekend comparisons

### 3. Station Demand

Explores geographical and station-level cycling activity, including:

- Station activity maps
- Top 10 stations
- Bottom 10 stations
- Comparative station demand

### 4. Operational Performance

Investigates operational performance through:

- Arrival and departure imbalances
- Station activity relative to docking capacity
- Operational inefficiency indicators

## Key Performance Indicators

| KPI | Description |
|---|---|
| Total Trips | Number of rental records meeting the analytical validity criteria |
| Year-on-Year Growth | Percentage change in annual rental demand |
| Average Trip Duration | Average duration of journeys lasting up to 24 hours |
| Total Station Activity | Combined arrivals and departures |
| Net Station Flow | Arrivals minus departures |
| Activity per Dock | Total station activity divided by docking capacity |

## Advanced SQL Techniques Demonstrated

- Common Table Expressions (CTEs)
- UNION ALL
- LEFT JOIN
- Window functions
- LAG()
- Conditional aggregation
- FILTER clauses
- CASE expressions
- DATE_TRUNC()
- EXTRACT()
- PERCENTILE_CONT()
- GENERATE_SERIES()
- COALESCE()
- NULLIF()
- EXCEPT
- Aggregate functions
- Date and time transformations
- Time zone handling

## Analytical Questions

The project investigates the following questions:

1. How did cycling demand change between 2016 and 2019?
2. Which months and seasons experienced the highest demand?
3. At what times of day was bike-sharing demand highest?
4. How did weekday and weekend usage differ?
5. Which stations experienced the highest and lowest activity?
6. Which stations experienced significant arrival and departure imbalances?
7. Which stations experienced high activity relative to docking capacity?
8. How can data quality issues affect operational reporting?

## Business Applications

The analytical techniques demonstrated in this project can support:

- Transport demand forecasting
- Bicycle redistribution planning
- Docking station capacity assessment
- Infrastructure investment decisions
- Operational performance monitoring
- Urban mobility planning
- Resource allocation
- Sustainable transport strategies

## Repository Contents

| File | Description |
|---|---|
| santander_bikeshare_project.sql | SQL exploration, data cleaning, validation, feature engineering and analytical queries |
| Santander Tableau Workbook.twbx | Packaged Tableau workbook containing four dashboards, 15 worksheets and three embedded data extracts |
| README.md | Project documentation |

## How to View the Project

### Tableau

1. Download the packaged Tableau workbook.
2. Open it using Tableau Desktop or a compatible version of Tableau Public.
3. Navigate to the Executive Overview dashboard.
4. Explore the Demand Patterns, Station Demand and Operational Performance dashboards.

### PostgreSQL

1. Install PostgreSQL.
2. Create a database for the Santander bike-sharing project.
3. Import the four annual rental datasets and station reference dataset.
4. Ensure the table names and column types match those referenced in the SQL script.
5. Execute the SQL queries in the documented sequence.
6. Export the aggregated reporting datasets for Tableau.

## Limitations

- The analysis covers historical data from 2016 to 2019.
- Sixteen calendar days are missing from the reporting period.
- Some rental records contain unmatched station identifiers.
- Potential duplicate journeys were identified despite unique rental IDs within each annual dataset.
- Station reference data may not reflect historical changes in docking capacity.
- Net station flow indicates potential redistribution requirements but does not directly measure bicycle availability.
- Activity per dock is a relative demand indicator rather than a direct measure of station occupancy.

## Future Improvements

- Extend the analysis to more recent years.
- Incorporate weather and public holiday data.
- Develop predictive models for cycling demand.
- Automate data ingestion and cleaning.
- Investigate origin-to-destination journey patterns.
- Incorporate historical docking capacity information.
- Develop bicycle redistribution optimisation models.

## Conclusion

This project demonstrates my ability to work with large-scale datasets, investigate complex data quality issues, develop advanced SQL queries and communicate operational insights through interactive Tableau dashboards.

By combining database analytics with business intelligence, the project highlights my ability to deliver an end-to-end analytical solution for a real-world urban transport problem.

## Author

**Mina Bahia**

GitHub: [MinaBahia](https://github.com/MinaBahia)
