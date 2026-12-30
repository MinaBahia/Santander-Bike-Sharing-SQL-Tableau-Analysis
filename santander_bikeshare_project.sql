--------------------------------------------------------------
-------------------DATA EXPLORATION---------------------------
--------------------------------------------------------------

----investigatio of tables, columns and data types-------
SELECT * FROM santander_2016 LIMIT 10;

SELECT * FROM santander_2017 LIMIT 10;

SELECT * FROM santander_2018 LIMIT 10;

SELECT * FROM santander_2019 LIMIT 10;

SELECT * FROM santander_stations LIMIT 10;

SELECT table_name, column_name, data_type
FROM information_schema.columns
WHERE table_name LIKE 'santander%';

-----------counting the amount of rows per table-----------------

SELECT '2016' AS year, COUNT(*) AS total_rows--10178251
FROM santander_2016
UNION ALL

SELECT '2017', COUNT(*)--10205185
FROM santander_2017
UNION ALL

SELECT '2018', COUNT(*)--10441884
FROM santander_2018
UNION ALL

SELECT '2019', COUNT(*)--10310063
FROM santander_2019
ORDER BY year;

---------- inevstigations of date--------------------
SELECT '2016' AS year,
		MIN(start_date) AS earliest_trip,
		MAX(start_date) AS latest_trip
FROM santander_2016
UNION ALL

SELECT '2017' AS year,
		MIN(start_date) AS earliest_trip,
		MAX(start_date) AS latest_trip
FROM santander_2017
UNION ALL

SELECT '2018' AS year,
		MIN(start_date) AS earliest_trip,
		MAX(start_date) AS latest_trip
FROM santander_2018
UNION ALL

SELECT '2019' AS year,
		MIN(start_date) AS earliest_trip,
		MAX(start_date) AS latest_trip
FROM santander_2019
ORDER BY year;

-------number of trips each month for each year--------
SELECT 
	DATE_TRUNC('month',start_date) AS month,
	COUNT (*) AS total_trips
FROM santander_2016
GROUP BY month;-- all 12 months accounted for

SELECT 
	DATE_TRUNC('month',start_date) AS month,
	COUNT (*) AS total_trips
FROM santander_2017
GROUP BY month;-- all 12 months accounted for

SELECT 
	DATE_TRUNC('month',start_date) AS month,
	COUNT (*) AS total_trips
FROM santander_2018
GROUP BY month;-- all 12 months accounted for

SELECT 
	DATE_TRUNC('month',start_date) AS month,
	COUNT (*) AS total_trips
FROM santander_2019
GROUP BY month;-- all 12 months accounted for

-----------checking the unique identifiers--------------

SELECT
    COUNT(DISTINCT bike_id) AS unique_bikes,-- 12934
    COUNT(DISTINCT startstationid) AS departure_stations,--791
    COUNT(DISTINCT endstationid) AS arrival_stations--791
FROM santander_2016;

SELECT
    COUNT(DISTINCT bike_id) AS unique_bikes,--13118
    COUNT(DISTINCT startstationid) AS departure_stations,--788
    COUNT(DISTINCT endstationid) AS arrival_stations--789
FROM santander_2017;

SELECT
    COUNT(DISTINCT bike_id) AS unique_bikes,--12934
    COUNT(DISTINCT startstationid) AS departure_stations,--798
    COUNT(DISTINCT endstationid) AS arrival_stations--798
FROM santander_2018;

SELECT
    COUNT(DISTINCT bike_id) AS unique_bikes,--12943
    COUNT(DISTINCT startstationid) AS departure_stations,--797
    COUNT(DISTINCT endstationid) AS arrival_stations--797
FROM santander_2019;
--------2017 further investigation-----------------
----stations with arrivals but no departures----
SELECT endstationid
FROM santander_2017
WHERE endstationid IS NOT NULL
EXCEPT
SELECT startstationid
FROM santander_2017;-- 434

----stations with dpartures but no arrivals----
SELECT startstationid
FROM santander_2017
WHERE startstationid IS NOT NULL
EXCEPT
SELECT endstationid
FROM santander_2017;-- nothing

---investiagtion of table 434 in stations table------
SELECT *
FROM santander_stations
WHERE id = 434;--- theres no 434 in stations table

--how many trips affected
SELECT COUNT(*) AS total_arrivals
FROM santander_2017
WHERE endstationid = 434;--41

--when the station was used 
SELECT
    MIN(end_date) AS earliest_arrival,
    MAX(end_date) AS latest_arrival,
    COUNT(*) AS total_arrivals
FROM santander_2017
WHERE endstationid = 434;

--checking if the station appears else where
SELECT '2016' AS year, COUNT(*) AS affected_trips--96
FROM santander_2016
WHERE startstationid = 434 OR endstationid = 434
UNION ALL

SELECT '2017', COUNT(*)--41
FROM santander_2017
WHERE startstationid = 434 OR endstationid = 434
UNION ALL

SELECT '2018', COUNT(*)--0
FROM santander_2018
WHERE startstationid = 434 OR endstationid = 434
UNION ALL

SELECT '2019', COUNT(*)--0
FROM santander_2019
WHERE startstationid = 434 OR endstationid = 434
ORDER BY year;

-- is station 434 recorded in both departures and arrivals in 2016
SELECT
    COUNT(*) FILTER (WHERE startstationid = 434) AS departures,--0
    COUNT(*) FILTER (WHERE endstationid = 434) AS arrivals,--96
    MIN(start_date) AS earliest_trip,
    MAX(end_date) AS latest_trip
FROM santander_2016
WHERE startstationid = 434
OR endstationid = 434;
----number fo station in station table------
SELECT COUNT (*) AS total_stations-- 783
FROM santander_stations;

------------docking capacity--------------
SELECT
    MIN(docks) AS smallest_station,--10
    MAX(docks) AS largest_station,--64
    ROUND(AVG(docks), 2) AS average_docks,--26.27
    SUM(docks) AS total_docks--20572
FROM santander_stations;

/* Data quality issue 1: station 434

- 96 arrivals and 0 departures in 2016.
- 41 arrivals and 0 departures in 2017.
- No activity in 2018 or 2019.
- No matching record in the stations table.
- 137 affected trip records.
The station consistently appears as an arrival-only
location.

*/



----------------------------------------------------------------------------
-----------------------DATA QUALITY CHECKS----------------------------------
----------------------------------------------------------------------------

------Checking for null values----------------

SELECT
	COUNT(*) AS total_rows,--10178251
	COUNT(*) - COUNT(rental_id) AS missing_rental_id,--0
	COUNT(*) - COUNT(bike_id) AS missing_bike_id,--1
	COUNT(*) - COUNT(startstationid) AS missing_startstation_id,--232500
	COUNT(*) - COUNT(endstationid) AS missing_endstation_id,--333634
	COUNT(*) - COUNT(start_date) AS missing_start_date_id,--0
	COUNT(*) - COUNT(end_date) AS missing_end_date_id--103322
From santander_2016;
	

SELECT
	COUNT(*) AS total_rows,--10205185
	COUNT(*) - COUNT(rental_id) AS missing_rental_id,--0
	COUNT(*) - COUNT(bike_id) AS missing_bike_id,--17
	COUNT(*) - COUNT(startstationid) AS missing_startstation_id,--0
	COUNT(*) - COUNT(endstationid) AS missing_endstation_id,--65928
	COUNT(*) - COUNT(start_date) AS missing_start_date_id,--0
	COUNT(*) - COUNT(end_date) AS missing_end_date_id--65346
From santander_2017;

SELECT
	COUNT(*) AS total_rows,--10441884
	COUNT(*) - COUNT(rental_id) AS missing_rental_id,--0
	COUNT(*) - COUNT(bike_id) AS missing_bike_id,--0
	COUNT(*) - COUNT(startstationid) AS missing_startstation_id,--0
	COUNT(*) - COUNT(endstationid) AS missing_endstation_id,--196842
	COUNT(*) - COUNT(start_date) AS missing_start_date_id,--0
	COUNT(*) - COUNT(end_date) AS missing_end_date_id--0
From santander_2018;

SELECT
	COUNT(*) AS total_rows,--10310063
	COUNT(*) - COUNT(rental_id) AS missing_rental_id,--0
	COUNT(*) - COUNT(bike_id) AS missing_bike_id,--0
	COUNT(*) - COUNT(startstationid) AS missing_startstation_id,--0
	COUNT(*) - COUNT(endstationid) AS missing_endstation_id,--0
	COUNT(*) - COUNT(start_date) AS missing_start_date_id,--0
	COUNT(*) - COUNT(end_date) AS missing_end_date_id--0
From santander_2019;

SELECT
    COUNT(*) AS total_stations,--783
    COUNT(*) - COUNT(id) AS missing_id,--0
    COUNT(*) - COUNT(name) AS missing_name,--0
    COUNT(*) - COUNT(latitude) AS missing_latitude,--0
    COUNT(*) - COUNT(longitude) AS missing_longitude,--0
    COUNT(*) - COUNT(docks) AS missing_docks--0
FROM santander_stations;

----perecentage of the missing values in each table-----------------
SELECT
    COUNT(*) AS total_rows,--10178251
    COUNT(*) - COUNT(endstationid) AS missing_endstation,--333634
    ROUND((COUNT(*) - COUNT(endstationid)) * 100.0 / COUNT(*), 2 ) AS percentage_missing--3.28
FROM santander_2016;

--------------overlapping missing values--------------
-- Investigating overlapping missing values

SELECT
    COUNT(*) FILTER (
        WHERE endstationid IS NULL
        AND end_date IS NULL) AS both_missing,--103322

    COUNT(*) FILTER (
        WHERE endstationid IS NULL
        AND end_date IS NOT NULL) AS only_endstation_missing,--230312

    COUNT(*) FILTER (
        WHERE endstationid IS NOT NULL
        AND end_date IS NULL) AS only_enddate_missing--0
FROM santander_2016;

SELECT
    COUNT(*) FILTER (
        WHERE endstationid IS NULL
        AND end_date IS NULL) AS both_missing,--65277

    COUNT(*) FILTER (
        WHERE endstationid IS NULL
        AND end_date IS NOT NULL) AS only_endstation_missing,--651

    COUNT(*) FILTER (
        WHERE endstationid IS NOT NULL
        AND end_date IS NULL) AS only_enddate_missing--69
FROM santander_2017;

/* Data quality issue 2: Missing values
Missing values were found for 2016,2017 and 2018

2016 has the highesy number of missing values

There were no missing rental IDs or start dates

2019 and the station table had no NULL values

overlapping missing values were found for 2016 and 2017
2016:
- Both end station and end date missing: 103322
- Only end station missing: 230312
- Only end date missing: 0

2017:
- Both end station and end date missing: 65277
- Only end station missing: 651
- Only end date missing: 69
*/


----------records with at least one NULL value------------
SELECT
    COUNT(*) AS total_rows,--10178251
    COUNT(*) FILTER (
        WHERE rental_id IS NULL
        OR bike_id IS NULL
        OR startstationid IS NULL
        OR endstationid IS NULL
        OR start_date IS NULL
        OR end_date IS NULL
    ) AS incomplete_records--333634
FROM santander_2016;

SELECT
    COUNT(*) AS total_rows,--10205185
    COUNT(*) FILTER (
        WHERE rental_id IS NULL
        OR bike_id IS NULL
        OR startstationid IS NULL
        OR endstationid IS NULL
        OR start_date IS NULL
        OR end_date IS NULL
    ) AS incomplete_records--65997
FROM santander_2017;

SELECT
    COUNT(*) AS total_rows,--10441884
    COUNT(*) FILTER (
        WHERE rental_id IS NULL
        OR bike_id IS NULL
        OR startstationid IS NULL
        OR endstationid IS NULL
        OR start_date IS NULL
        OR end_date IS NULL
    ) AS incomplete_records--196842
FROM santander_2018;

SELECT
    COUNT(*) AS total_rows,--10310063
    COUNT(*) FILTER (
        WHERE rental_id IS NULL
        OR bike_id IS NULL
        OR startstationid IS NULL
        OR endstationid IS NULL
        OR start_date IS NULL
        OR end_date IS NULL
    ) AS incomplete_records--0
FROM santander_2019;

--------checking for duplicates--------------

--rental ID for each year


SELECT
    COUNT(*) AS total_records,--10178251
    COUNT(DISTINCT rental_id) AS unique_rentals,--10178251
    COUNT(*) - COUNT(DISTINCT rental_id) AS duplicatee_rental_records--0
FROM santander_2016;

SELECT
    COUNT(*) AS total_records,--10205185
    COUNT(DISTINCT rental_id) AS unique_rentals,--10205185
    COUNT(*) - COUNT(DISTINCT rental_id) AS duplicatee_rental_records--0
FROM santander_2017;

SELECT
    COUNT(*) AS total_records,--10441884
    COUNT(DISTINCT rental_id) AS unique_rentals,--10441884
    COUNT(*) - COUNT(DISTINCT rental_id) AS duplicatee_rental_records--0
FROM santander_2018;

SELECT
    COUNT(*) AS total_records,--10310063
    COUNT(DISTINCT rental_id) AS unique_rentals,--10310063
    COUNT(*) - COUNT(DISTINCT rental_id) AS duplicatee_rental_records--0
FROM santander_2019;


-- Checking for potentially duplicated journeys
--2016
SELECT
    bike_id,
    startstationid,
    endstationid,
    start_date,
    end_date,
    COUNT(*) AS occurrences--32
FROM santander_2016
GROUP BY
    bike_id,
    startstationid,
    endstationid,
    start_date,
    end_date
HAVING COUNT(*) > 1;

WITH duplicate_journeys AS (
    SELECT
        bike_id,
        startstationid,
        endstationid,
        start_date,
        end_date,
        COUNT(*) AS occurrences
    FROM santander_2016
    GROUP BY
        bike_id,
        startstationid,
        endstationid,
        start_date,
        end_date
    HAVING COUNT(*) > 1)
SELECT
    COUNT(*) AS duplicate_groups,--32
    SUM(occurrences) AS affected_records,--74
    SUM(occurrences - 1) AS potential_excess_records--42
FROM duplicate_journeys;

--2017
SELECT
    bike_id,
    startstationid,
    endstationid,
    start_date,
    end_date,
    COUNT(*) AS occurrences--37
FROM santander_2017
GROUP BY
    bike_id,
    startstationid,
    endstationid,
    start_date,
    end_date
HAVING COUNT(*) > 1;

--2018
SELECT
    bike_id,
    startstationid,
    endstationid,
    start_date,
    end_date,
    COUNT(*) AS occurrences-- nothing
FROM santander_2018
GROUP BY
    bike_id,
    startstationid,
    endstationid,
    start_date,
    end_date
HAVING COUNT(*) > 1;

--2019
SELECT
    bike_id,
    startstationid,
    endstationid,
    start_date,
    end_date,
    COUNT(*) AS occurrences-- nothing
FROM santander_2019
GROUP BY
    bike_id,
    startstationid,
    endstationid,
    start_date,
    end_date
HAVING COUNT(*) > 1;

/*
Data quality issue 3: potential duplicate values

2016: 32 groups
2017: 37 groups
2018: 0 groups
2019: 0 groups

All rental IDs are unique across the dataset.
Potential duplicate journey groups were identified
*/

------zero, negative or abnormal long durations-------
--2016
SELECT
    COUNT(*) AS total_records,--10178251

    COUNT(*) FILTER (
        WHERE end_date < start_date) AS negative_duration,--108

    COUNT(*) FILTER (
        WHERE end_date = start_date) AS zero_duration,--4731

    COUNT(*) FILTER (
        WHERE end_date - start_date > INTERVAL '24 hours') AS over_24_hours--3031
FROM santander_2016;

--2017
SELECT
    COUNT(*) AS total_records,--10205185

    COUNT(*) FILTER (
        WHERE end_date < start_date) AS negative_duration,--74

    COUNT(*) FILTER (
        WHERE end_date = start_date) AS zero_duration,--8130

    COUNT(*) FILTER (
        WHERE end_date - start_date > INTERVAL '24 hours') AS over_24_hours--2557
FROM santander_2017;

--2018
SELECT
    COUNT(*) AS total_records,--10441884

    COUNT(*) FILTER (
        WHERE end_date < start_date) AS negative_duration,--0

    COUNT(*) FILTER (
        WHERE end_date = start_date) AS zero_duration,--0

    COUNT(*) FILTER (
        WHERE end_date - start_date > INTERVAL '24 hours') AS over_24_hours--2180
FROM santander_2018;

--2019
SELECT
    COUNT(*) AS total_records,--10310063

    COUNT(*) FILTER (
        WHERE end_date < start_date) AS negative_duration,--0

    COUNT(*) FILTER (
        WHERE end_date = start_date) AS zero_duration,--0

    COUNT(*) FILTER (
        WHERE end_date - start_date > INTERVAL '24 hours') AS over_24_hours--2517
FROM santander_2019;

/*
Data quality issue 4: trip duration

Negative durations: 182
Zero durations: 12861
Durations over 24 hours: 10285

Proposed cleaning decisions:
- Exclude negative and zero durations from
  valid completed-trip analysis.
- Exclude durations over 24 hours from typical
  trip duration calculations.
- Retain unusually long rentals for potential
  operational analysis.
*/


----checking if station ids match from trip table to station table----
--2016
SELECT
    COUNT(*) FILTER (
        WHERE s2016.startstationid IS NOT NULL
        AND station1.id IS NULL) AS unmatched_startstations,--181781

    COUNT(*) FILTER (
        WHERE s2016.endstationid IS NOT NULL
        AND station2.id IS NULL) AS unmatched_endstations--182214

FROM santander_2016 AS s2016

LEFT JOIN santander_stations AS station1
    ON s2016.startstationid = station1.id

LEFT JOIN santander_stations AS station2
    ON s2016.endstationid = station2.id;

--2017
SELECT
    COUNT(*) FILTER (
        WHERE s2017.startstationid IS NOT NULL
        AND station1.id IS NULL) AS unmatched_startstations,--83722

    COUNT(*) FILTER (
        WHERE s2017.endstationid IS NOT NULL
        AND station2.id IS NULL) AS unmatched_endstations--85765

FROM santander_2017 AS s2017

LEFT JOIN santander_stations AS station1
    ON s2017.startstationid = station1.id

LEFT JOIN santander_stations AS station2
    ON s2017.endstationid = station2.id;
--2018
SELECT
    COUNT(*) FILTER (
        WHERE s2018.startstationid IS NOT NULL
        AND station1.id IS NULL) AS unmatched_startstations,--82472

    COUNT(*) FILTER (
        WHERE s2018.endstationid IS NOT NULL
        AND station2.id IS NULL) AS unmatched_endstations--80926

FROM santander_2018 AS s2018

LEFT JOIN santander_stations AS station1
    ON s2018.startstationid = station1.id

LEFT JOIN santander_stations AS station2
    ON s2018.endstationid = station2.id;

--2019
SELECT
    COUNT(*) FILTER (
        WHERE s2019.startstationid IS NOT NULL
        AND station1.id IS NULL) AS unmatched_startstations,--60231

    COUNT(*) FILTER (
        WHERE s2019.endstationid IS NOT NULL
        AND station2.id IS NULL) AS unmatched_endstations--59156

FROM santander_2019 AS s2019

LEFT JOIN santander_stations AS station1
    ON s2019.startstationid = station1.id

LEFT JOIN santander_stations AS station2
    ON s2019.endstationid = station2.id;

/* data quality issue 5: unmatched station ids


Some station IDs in the trip tables do not
exist in the station reference table.

LEFT JOIN will be used to preserve rental records.
Unmatched station locations will be excluded
from geographical visualisations.
*/


------------station table validation-----------------------
SELECT
    COUNT(*) AS total_stations,--783

    COUNT(*) FILTER (
        WHERE latitude NOT BETWEEN -90 AND 90
        OR longitude NOT BETWEEN -180 AND 180) AS invalid_coordinates,--0

    COUNT(*) FILTER (
        WHERE docks <= 0) AS invalid_dock_capacity--0
FROM santander_stations;


-----------------------------------------------------------------
----------------------DATA CLEANING------------------------------
-----------------------------------------------------------------

--joined clean trips with departure and arrival stations

WITH all_trips AS (
    SELECT * FROM santander_2016
    UNION ALL
    SELECT * FROM santander_2017
    UNION ALL
    SELECT * FROM santander_2018
    UNION ALL
    SELECT * FROM santander_2019),
cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date)
SELECT
    trips.rental_id,
    trips.bike_id,
    trips.startstationid,
    trips.endstationid,
    trips.start_date,
    trips.end_date,
	
    departure_station.name AS start_station_name,
    departure_station.latitude AS start_latitude,
    departure_station.longitude AS start_longitude,
    departure_station.docks AS start_docks,

    arrival_station.name AS end_station_name,
    arrival_station.latitude AS end_latitude,
    arrival_station.longitude AS end_longitude,
    arrival_station.docks AS end_docks
FROM cleaned_trips AS trips
LEFT JOIN santander_stations AS departure_station
    ON trips.startstationid = departure_station.id
LEFT JOIN santander_stations AS arrival_station
    ON trips.endstationid = arrival_station.id
LIMIT 10;

--------validation of this dataset---------
WITH all_trips AS (
    SELECT * FROM santander_2016
    UNION ALL
    SELECT * FROM santander_2017
    UNION ALL
    SELECT * FROM santander_2018
    UNION ALL
    SELECT * FROM santander_2019),

cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date)

SELECT
    COUNT(*) AS total_joined_records
FROM cleaned_trips AS trips
LEFT JOIN santander_stations AS departure_station
    ON trips.startstationid = departure_station.id
LEFT JOIN santander_stations AS arrival_station
    ON trips.endstationid = arrival_station.id;

------------------------------------------------------------
---------------------FEATURES-------------------------------
------------------------------------------------------------

---trip duration---

WITH all_trips AS (
    SELECT * FROM santander_2016
    UNION ALL
    SELECT * FROM santander_2017
    UNION ALL
    SELECT * FROM santander_2018
    UNION ALL
    SELECT * FROM santander_2019),
cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date)
SELECT
    rental_id,
    bike_id,
    startstationid,
    endstationid,
    start_date,
    end_date,
    ROUND(
        EXTRACT(EPOCH FROM (end_date - start_date)) / 60, 2) AS trip_duration_minutes
FROM cleaned_trips
LIMIT 10;
---- year and month extraction---
WITH all_trips AS (
    SELECT * FROM santander_2016
    UNION ALL
    SELECT * FROM santander_2017
    UNION ALL
    SELECT * FROM santander_2018
    UNION ALL
    SELECT * FROM santander_2019),
cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date)
SELECT
    rental_id,
    start_date,
    EXTRACT(YEAR FROM start_date AT TIME ZONE 'Europe/London') AS trip_year,
    EXTRACT(MONTH FROM start_date AT TIME ZONE 'Europe/London') AS trip_month,
    EXTRACT(HOUR FROM start_date AT TIME ZONE 'Europe/London') AS trip_hour,
    EXTRACT(ISODOW FROM start_date AT TIME ZONE 'Europe/London') AS day_of_week
FROM cleaned_trips
LIMIT 10;

--------- weekday/weekend seasonal categories
WITH all_trips AS (
    SELECT * FROM santander_2016
    UNION ALL
    SELECT * FROM santander_2017
    UNION ALL
    SELECT * FROM santander_2018
    UNION ALL
    SELECT * FROM santander_2019),
cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date),

date_features AS (
    SELECT
        rental_id,
        start_date,
        EXTRACT(MONTH FROM start_date AT TIME ZONE 'Europe/London') AS trip_month,
        EXTRACT(ISODOW FROM start_date AT TIME ZONE 'Europe/London') AS day_of_week
    FROM cleaned_trips)

SELECT
    rental_id,
    start_date,
    trip_month,
    day_of_week,
    CASE
        WHEN day_of_week IN (6, 7) THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type,
    CASE
        WHEN trip_month IN (12, 1, 2) THEN 'Winter'
        WHEN trip_month IN (3, 4, 5) THEN 'Spring'
        WHEN trip_month IN (6, 7, 8) THEN 'Summer'
        ELSE 'Autumn'
    END AS season
FROM date_features
LIMIT 10;

----station flow metrics----
WITH all_trips AS (
    SELECT * FROM santander_2016
    UNION ALL
    SELECT * FROM santander_2017
    UNION ALL
    SELECT * FROM santander_2018
    UNION ALL
    SELECT * FROM santander_2019),
cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date),
departures AS (
    SELECT
        startstationid,
        COUNT(*) AS total_departures
    FROM cleaned_trips
    WHERE startstationid IS NOT NULL
    GROUP BY startstationid),
arrivals AS (
    SELECT
        endstationid,
        COUNT(*) AS total_arrivals
    FROM cleaned_trips
    WHERE endstationid IS NOT NULL
    GROUP BY endstationid)

SELECT
    stations.id AS station_id,
    stations.name AS station_name,
    COALESCE(departures.total_departures, 0) AS total_departures,
    COALESCE(arrivals.total_arrivals, 0) AS total_arrivals,
    COALESCE(arrivals.total_arrivals, 0)
    - COALESCE(departures.total_departures, 0) AS net_flow
FROM santander_stations AS stations
LEFT JOIN departures
    ON stations.id = departures.startstationid
LEFT JOIN arrivals
    ON stations.id = arrivals.endstationid;

--------------------------------------------------------------------
----------------------DATA ANALYSIS---------------------------------
--------------------------------------------------------------------

---annual demand
WITH all_trips AS (
    SELECT * FROM santander_2016--10070090
    UNION ALL
    SELECT * FROM santander_2017--10131635
    UNION ALL
    SELECT * FROM santander_2018--10441884
    UNION ALL
    SELECT * FROM santander_2019),--10310063
cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date)
SELECT
	EXTRACT(YEAR FROM start_date AT TIME ZONE 'Europe/London') AS trip_year,
	COUNT (*) AS total_trips
FROM cleaned_trips
GROUP BY trip_year
ORDER BY trip_year;

--year on year growth
WITH all_trips AS (
    SELECT * FROM santander_2016--10070090
    UNION ALL
    SELECT * FROM santander_2017--10131635
    UNION ALL
    SELECT * FROM santander_2018--10441884
    UNION ALL
    SELECT * FROM santander_2019),--10310063
cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date),
annual_demand AS(
	SELECT
		EXTRACT (YEAR FROM start_date AT TIME ZONE 'Europe/London') AS trip_year,
		COUNT (*) AS total_trips
	FROM cleaned_trips
	GROUP BY trip_year),
annual_comparison AS(
	SELECT
		trip_year,
		total_trips,
		LAG(total_trips) OVER (ORDER BY trip_year) AS previous_year_trips
	FROM annual_demand)
	
SELECT
    trip_year,
    total_trips,
    previous_year_trips,
    total_trips - previous_year_trips AS change_in_trips,
    ROUND(
        (total_trips - previous_year_trips)
        * 100.0 / NULLIF(previous_year_trips, 0),
        2
    ) AS yoy_growth_pct
FROM annual_comparison
ORDER BY trip_year;

----Monthly demand
WITH all_trips AS (
    SELECT * FROM santander_2016--10070090
    UNION ALL
    SELECT * FROM santander_2017--10131635
    UNION ALL
    SELECT * FROM santander_2018--10441884
    UNION ALL
    SELECT * FROM santander_2019),--10310063
cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date)
SELECT
	DATE_TRUNC ('month',start_date AT TIME ZONE 'Europe/London') AS trip_month,
	COUNT(*) AS total_trips
FROM cleaned_trips
GROUP BY trip_month
ORDER BY trip_month;

---- Seasonal demand
WITH all_trips AS (
    SELECT * FROM santander_2016--10070090
    UNION ALL
    SELECT * FROM santander_2017--10131635
    UNION ALL
    SELECT * FROM santander_2018--10441884
    UNION ALL
    SELECT * FROM santander_2019),--10310063
cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date),
date_features AS (
	SELECT 
		EXTRACT (YEAR FROM start_date AT TIME ZONE'Europe/London') AS trip_year,
		EXTRACT (MONTH FROM start_date AT TIME ZONE 'Europe/London') AS trip_month
	FROM cleaned_trips),
seasonal_features AS (
	SELECT
		trip_year,
		CASE
		    WHEN trip_month IN (12, 1, 2) THEN 'Winter'
            WHEN trip_month IN (3, 4, 5) THEN 'Spring'
            WHEN trip_month IN (6, 7, 8) THEN 'Summer'
            ELSE 'Autumn'
        END AS season
    FROM date_features)
SELECT
    trip_year,
    season,
    COUNT(*) AS total_trips
FROM seasonal_features
GROUP BY trip_year, season
ORDER BY trip_year, total_trips DESC;

----hourly demand
WITH all_trips AS (
    SELECT * FROM santander_2016
    UNION ALL
    SELECT * FROM santander_2017
    UNION ALL
    SELECT * FROM santander_2018
    UNION ALL
    SELECT * FROM santander_2019),
cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date)

SELECT
    EXTRACT(HOUR FROM start_date AT TIME ZONE 'Europe/London') AS trip_hour,
    COUNT(*) AS total_trips
FROM cleaned_trips
GROUP BY trip_hour
ORDER BY trip_hour;

----daily demand
WITH all_trips AS (
    SELECT * FROM santander_2016
    UNION ALL
    SELECT * FROM santander_2017
    UNION ALL
    SELECT * FROM santander_2018
    UNION ALL
    SELECT * FROM santander_2019),
cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date)
SELECT
   EXTRACT(ISODOW FROM start_date AT TIME ZONE 'Europe/London') AS day_of_week,
    TO_CHAR(start_date AT TIME ZONE 'Europe/London', 'FMDay') AS day_name,
    COUNT(*) AS total_trips
FROM cleaned_trips
GROUP BY day_of_week, day_name
ORDER BY day_of_week;

----weekday vs weekend demand
WITH all_trips AS (
    SELECT * FROM santander_2016
    UNION ALL
    SELECT * FROM santander_2017
    UNION ALL
    SELECT * FROM santander_2018
    UNION ALL
    SELECT * FROM santander_2019),
cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date),
date_features AS (
    SELECT
        CAST(start_date AT TIME ZONE 'Europe/London' AS DATE) AS trip_date,
        EXTRACT(ISODOW FROM start_date AT TIME ZONE 'Europe/London') AS day_of_week
    FROM cleaned_trips),
day_categories AS (
    SELECT
        trip_date,
        CASE
            WHEN day_of_week IN (6, 7) THEN 'Weekend'
            ELSE 'Weekday'
        END AS day_type
    FROM date_features)

SELECT
    day_type,
    COUNT(*) AS total_trips,
    COUNT(DISTINCT trip_date) AS total_days,
    ROUND(
        COUNT(*) * 1.0 / COUNT(DISTINCT trip_date), 2) AS avg_daily_trips
FROM day_categories
GROUP BY day_type
ORDER BY day_type;
		
----trip duration analysis
WITH all_trips AS (
    SELECT * FROM santander_2016
    UNION ALL
    SELECT * FROM santander_2017
    UNION ALL
    SELECT * FROM santander_2018
    UNION ALL
    SELECT * FROM santander_2019),
cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date),
duration_features AS (
    SELECT
        EXTRACT(YEAR FROM start_date AT TIME ZONE 'Europe/London') AS trip_year,
        EXTRACT(EPOCH FROM (end_date - start_date)) / 60.0 AS trip_duration_minutes
    FROM cleaned_trips)

SELECT
    trip_year,
    COUNT(*) AS total_trips,
    ROUND(AVG(trip_duration_minutes), 2) AS avg_duration,
    ROUND(
        CAST(PERCENTILE_CONT(0.5) WITHIN GROUP
        (ORDER BY trip_duration_minutes) AS NUMERIC), 2
    ) AS median_duration,
    ROUND(MIN(trip_duration_minutes), 2) AS min_duration,
    ROUND(MAX(trip_duration_minutes), 2) AS max_duration
FROM duration_features
WHERE trip_duration_minutes <= 1440
GROUP BY trip_year
ORDER BY trip_year;

----10 most popular stations
WITH all_trips AS (
    SELECT * FROM santander_2016
    UNION ALL
    SELECT * FROM santander_2017
    UNION ALL
    SELECT * FROM santander_2018
    UNION ALL
    SELECT * FROM santander_2019),
cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date),
departures AS (
    SELECT
        startstationid,
        COUNT(*) AS total_departures
    FROM cleaned_trips
    WHERE startstationid IS NOT NULL
    GROUP BY startstationid),
arrivals AS (
    SELECT
        endstationid,
        COUNT(*) AS total_arrivals
    FROM cleaned_trips
    WHERE endstationid IS NOT NULL
    GROUP BY endstationid)

SELECT
    stations.id AS station_id,
    stations.name AS station_name,
    COALESCE(departures.total_departures, 0) AS total_departures,
    COALESCE(arrivals.total_arrivals, 0) AS total_arrivals,
    COALESCE(departures.total_departures, 0)
    + COALESCE(arrivals.total_arrivals, 0) AS total_activity
FROM santander_stations AS stations
LEFT JOIN departures
    ON stations.id = departures.startstationid
LEFT JOIN arrivals
    ON stations.id = arrivals.endstationid
ORDER BY total_activity DESC
LIMIT 10;

---bottom 10 least popular stations
WITH all_trips AS (
    SELECT * FROM santander_2016
    UNION ALL
    SELECT * FROM santander_2017
    UNION ALL
    SELECT * FROM santander_2018
    UNION ALL
    SELECT * FROM santander_2019),
cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date),
departures AS (
    SELECT
        startstationid,
        COUNT(*) AS total_departures
    FROM cleaned_trips
    WHERE startstationid IS NOT NULL
    GROUP BY startstationid),
arrivals AS (
    SELECT
        endstationid,
        COUNT(*) AS total_arrivals
    FROM cleaned_trips
    WHERE endstationid IS NOT NULL
    GROUP BY endstationid)

SELECT
    stations.id AS station_id,
    stations.name AS station_name,
    COALESCE(departures.total_departures, 0) AS total_departures,
    COALESCE(arrivals.total_arrivals, 0) AS total_arrivals,
    COALESCE(departures.total_departures, 0)
    + COALESCE(arrivals.total_arrivals, 0) AS total_activity
FROM santander_stations AS stations
LEFT JOIN departures
    ON stations.id = departures.startstationid
LEFT JOIN arrivals
    ON stations.id = arrivals.endstationid
ORDER BY total_activity ASC
LIMIT 10;

---stations with departure imbalance
WITH all_trips AS (
    SELECT * FROM santander_2016
    UNION ALL
    SELECT * FROM santander_2017
    UNION ALL
    SELECT * FROM santander_2018
    UNION ALL
    SELECT * FROM santander_2019),
cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date),
departures AS (
    SELECT
        startstationid,
        COUNT(*) AS total_departures
    FROM cleaned_trips
    WHERE startstationid IS NOT NULL
    GROUP BY startstationid),
arrivals AS (
    SELECT
        endstationid,
        COUNT(*) AS total_arrivals
    FROM cleaned_trips
    WHERE endstationid IS NOT NULL
    GROUP BY endstationid)

SELECT
    stations.id AS station_id,
    stations.name AS station_name,
    COALESCE(departures.total_departures, 0) AS total_departures,
    COALESCE(arrivals.total_arrivals, 0) AS total_arrivals,
    COALESCE(arrivals.total_arrivals, 0)
    - COALESCE(departures.total_departures, 0) AS net_flow
FROM santander_stations AS stations
LEFT JOIN departures
    ON stations.id = departures.startstationid
LEFT JOIN arrivals
    ON stations.id = arrivals.endstationid
ORDER BY net_flow ASC
LIMIT 10;

----Unusually long journeys
WITH all_trips AS (
    SELECT * FROM santander_2016
    UNION ALL
    SELECT * FROM santander_2017
    UNION ALL
    SELECT * FROM santander_2018
    UNION ALL
    SELECT * FROM santander_2019),
cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date),
duration_features AS (
    SELECT
        EXTRACT(YEAR FROM start_date AT TIME ZONE 'Europe/London') AS trip_year,
        EXTRACT(EPOCH FROM (end_date - start_date)) / 60.0 AS trip_duration_minutes
    FROM cleaned_trips)

SELECT
    trip_year,
    COUNT(*) AS total_trips,
    COUNT(*) FILTER (
        WHERE trip_duration_minutes > 1440) AS long_trips,
    ROUND(
        COUNT(*) FILTER (
            WHERE trip_duration_minutes > 1440
        ) * 100.0 / COUNT(*), 4) AS long_trips_pct
FROM duration_features
GROUP BY trip_year
ORDER BY trip_year;

---station activity relatiev tp docking capacity
WITH all_trips AS (
    SELECT * FROM santander_2016
    UNION ALL
    SELECT * FROM santander_2017
    UNION ALL
    SELECT * FROM santander_2018
    UNION ALL
    SELECT * FROM santander_2019),
cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date),
departures AS (
    SELECT
        startstationid,
        COUNT(*) AS total_departures
    FROM cleaned_trips
    WHERE startstationid IS NOT NULL
    GROUP BY startstationid),
arrivals AS (
    SELECT
        endstationid,
        COUNT(*) AS total_arrivals
    FROM cleaned_trips
    WHERE endstationid IS NOT NULL
    GROUP BY endstationid)

SELECT
    stations.id AS station_id,
    stations.name AS station_name,
    stations.docks,
    COALESCE(departures.total_departures, 0) AS total_departures,
    COALESCE(arrivals.total_arrivals, 0) AS total_arrivals,

    COALESCE(departures.total_departures, 0)
    + COALESCE(arrivals.total_arrivals, 0) AS total_activity,

    ROUND(
        (COALESCE(departures.total_departures, 0)
        + COALESCE(arrivals.total_arrivals, 0))
        * 1.0 / NULLIF(stations.docks, 0), 2 ) AS activity_per_dock

FROM santander_stations AS stations
LEFT JOIN departures
    ON stations.id = departures.startstationid
LEFT JOIN arrivals
    ON stations.id = arrivals.endstationid
ORDER BY activity_per_dock DESC NULLS LAST;


--------------------------------------------------
---------validation of analytical results---------
--------------------------------------------------

WITH all_trips AS (
    SELECT * FROM santander_2016
    UNION ALL
    SELECT * FROM santander_2017
    UNION ALL
    SELECT * FROM santander_2018
    UNION ALL
    SELECT * FROM santander_2019),
cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date)
SELECT
    COUNT(*) AS total_valid_trips,
    COUNT(*) FILTER (
        WHERE end_date - start_date <= INTERVAL '24 hours'
    ) AS typical_duration_trips,
    COUNT(*) FILTER (
        WHERE end_date - start_date > INTERVAL '24 hours'
    ) AS long_trips,
    COUNT(DISTINCT CAST(
        start_date AT TIME ZONE 'Europe/London' AS DATE
    )) AS total_days,
    COUNT(DISTINCT bike_id) AS unique_bikes,
    COUNT(DISTINCT startstationid) AS departure_stations,
    COUNT(DISTINCT endstationid) AS arrival_stations
FROM cleaned_trips;

-- 16 missing days
----identification of the missing dates
WITH all_trips AS (
    SELECT * FROM santander_2016
    UNION ALL
    SELECT * FROM santander_2017
    UNION ALL
    SELECT * FROM santander_2018
    UNION ALL
    SELECT * FROM santander_2019),
cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date),
expected_dates AS (
    SELECT CAST(GENERATE_SERIES(
        TIMESTAMP '2016-01-01',
        TIMESTAMP '2019-12-31',
        INTERVAL '1 day'
    ) AS DATE) AS trip_date),
recorded_dates AS (
    SELECT DISTINCT
        CAST(start_date AT TIME ZONE 'Europe/London'
        AS DATE) AS trip_date
    FROM cleaned_trips)
SELECT trip_date
FROM expected_dates
EXCEPT
SELECT trip_date
FROM recorded_dates
ORDER BY trip_date;
-- DATA QUALITY ISSUE: Missing calendar dates--
-- Expected calendar days: 1,461
-- Recorded days: 1,445
-- Missing days: 16 
-- Missing periods:
-- 2016-01-01 to 2016-01-09 (9 days)
-- 2017-03-15 to 2017-03-21 (7 days)

--======================================================
-------------TABLEAU DATASET PREPARATION----------------
--======================================================
----demand analysis
WITH all_trips AS (
    SELECT * FROM santander_2016
    UNION ALL
    SELECT * FROM santander_2017
    UNION ALL
    SELECT * FROM santander_2018
    UNION ALL
    SELECT * FROM santander_2019),
cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date),
trip_features AS (
    SELECT
        CAST(start_date AT TIME ZONE 'Europe/London' AS DATE) AS trip_date,
        EXTRACT(YEAR FROM start_date AT TIME ZONE 'Europe/London') AS trip_year,
        EXTRACT(MONTH FROM start_date AT TIME ZONE 'Europe/London') AS trip_month,
        EXTRACT(HOUR FROM start_date AT TIME ZONE 'Europe/London') AS trip_hour,
        EXTRACT(ISODOW FROM start_date AT TIME ZONE 'Europe/London') AS day_of_week,
        TO_CHAR(start_date AT TIME ZONE 'Europe/London', 'FMDay') AS day_name,
        EXTRACT(EPOCH FROM (end_date - start_date)) / 60.0 AS trip_duration_minutes
    FROM cleaned_trips),
trip_categories AS (
    SELECT
        trip_date,
        trip_year,
        trip_month,
        trip_hour,
        day_of_week,
        day_name,
        trip_duration_minutes,
        CASE
            WHEN day_of_week IN (6, 7) THEN 'Weekend'
            ELSE 'Weekday'
        END AS day_type,
        CASE
            WHEN trip_month IN (12, 1, 2) THEN 'Winter'
            WHEN trip_month IN (3, 4, 5) THEN 'Spring'
            WHEN trip_month IN (6, 7, 8) THEN 'Summer'
            ELSE 'Autumn'
        END AS season
    FROM trip_features)

SELECT
    trip_date,
    trip_year,
    trip_month,
    trip_hour,
    day_of_week,
    day_name,
    day_type,
    season,
    COUNT(*) AS total_trips,
    COUNT(*) FILTER (
        WHERE trip_duration_minutes <= 1440) AS typical_duration_trips,
    SUM(trip_duration_minutes) FILTER (
        WHERE trip_duration_minutes <= 1440) AS total_duration_minutes,
    COUNT(*) FILTER (
        WHERE trip_duration_minutes > 1440) AS long_trips
FROM trip_categories
GROUP BY
    trip_date,trip_year,trip_month,trip_hour,day_of_week,day_name,day_type,season
ORDER BY trip_date, trip_hour;

----station performance
WITH all_trips AS (
    SELECT * FROM santander_2016
    UNION ALL
    SELECT * FROM santander_2017
    UNION ALL
    SELECT * FROM santander_2018
    UNION ALL
    SELECT * FROM santander_2019
),
cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date
),
departures AS (
    SELECT
        startstationid,
        COUNT(*) AS total_departures
    FROM cleaned_trips
    WHERE startstationid IS NOT NULL
    GROUP BY startstationid
),
arrivals AS (
    SELECT
        endstationid,
        COUNT(*) AS total_arrivals
    FROM cleaned_trips
    WHERE endstationid IS NOT NULL
    GROUP BY endstationid
)
SELECT
    stations.id AS station_id,
    stations.name AS station_name,
    stations.latitude,
    stations.longitude,
    stations.docks,
    COALESCE(departures.total_departures, 0)AS total_departures,
    COALESCE(arrivals.total_arrivals, 0)AS total_arrivals,
    COALESCE(departures.total_departures, 0)
        + COALESCE(arrivals.total_arrivals, 0)AS total_activity,
    COALESCE(arrivals.total_arrivals, 0)
        - COALESCE(departures.total_departures, 0)AS net_flow,
    ROUND(
        (COALESCE(departures.total_departures, 0) + COALESCE(arrivals.total_arrivals, 0))
        * 1.0 / NULLIF(stations.docks, 0), 2) AS activity_per_dock
FROM santander_stations AS stations
LEFT JOIN departures
    ON stations.id = departures.startstationid
LEFT JOIN arrivals
    ON stations.id = arrivals.endstationid
ORDER BY total_activity DESC;


----annual duration statistics
WITH all_trips AS (
    SELECT * FROM santander_2016
    UNION ALL
    SELECT * FROM santander_2017
    UNION ALL
    SELECT * FROM santander_2018
    UNION ALL
    SELECT * FROM santander_2019),
cleaned_trips AS (
    SELECT *
    FROM all_trips
    WHERE start_date IS NOT NULL
        AND end_date IS NOT NULL
        AND end_date > start_date),
duration_features AS (
    SELECT
        EXTRACT(YEAR FROM start_date
            AT TIME ZONE 'Europe/London') AS trip_year,
        EXTRACT(EPOCH FROM (end_date - start_date))
            / 60.0 AS trip_duration_minutes
    FROM cleaned_trips)
SELECT
    trip_year,
    COUNT(*) AS typical_duration_trips,
    ROUND(AVG(trip_duration_minutes), 2)AS avg_duration,
    ROUND(CAST(
        PERCENTILE_CONT(0.5) WITHIN GROUP
        (ORDER BY trip_duration_minutes)
        AS NUMERIC), 2) AS median_duration,
    ROUND(MIN(trip_duration_minutes), 2)AS min_duration,
    ROUND(MAX(trip_duration_minutes), 2)AS max_duration
FROM duration_features
WHERE trip_duration_minutes <= 1440
GROUP BY trip_year
ORDER BY trip_year;