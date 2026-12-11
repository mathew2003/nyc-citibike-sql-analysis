-- 02_load_data.sql
-- Loads the six June 2026 Citi Bike CSVs into citibike.trips (one LOAD DATA run per file),
-- then checks the data: row count, duplicate ride IDs, date range, days covered.
-- WARNING: the LOAD DATA below is for file _6. Running it again duplicates that file's rows,
-- so highlight only the statement you want before running.

USE citibike;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/202606-citibike-tripdata_6.csv'
INTO TABLE trips
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(ride_id, rideable_type, @started_at, @ended_at, @start_station_name, @start_station_id,
 @end_station_name, @end_station_id, @start_lat, @start_lng, @end_lat, @end_lng, @member_casual)
SET
  started_at         = NULLIF(@started_at, ''),
  ended_at           = NULLIF(@ended_at, ''),
  start_station_name = NULLIF(@start_station_name, ''),
  start_station_id   = NULLIF(@start_station_id, ''),
  end_station_name   = NULLIF(@end_station_name, ''),
  end_station_id     = NULLIF(@end_station_id, ''),
  start_lat          = NULLIF(@start_lat, ''),
  start_lng          = NULLIF(@start_lng, ''),
  end_lat            = NULLIF(@end_lat, ''),
  end_lng            = NULLIF(@end_lng, ''),
  member_casual      = NULLIF(TRIM(TRAILING '\r' FROM @member_casual), '');
  
  SELECT COUNT(*) FROM citibike.trips;
  
  SELECT COUNT(*) AS total,
       COUNT(DISTINCT ride_id) AS distinct_rides,
       SUM(started_at IS NULL) AS null_start,
       SUM(ended_at < started_at) AS negative_duration,
       MIN(started_at) AS first_ride,
       MAX(started_at) AS last_ride
FROM citibike.trips;

SELECT DATE(started_at) AS ride_date, COUNT(*) AS rides
FROM citibike.trips
GROUP BY DATE(started_at)
ORDER BY ride_date;

SELECT COUNT(DISTINCT DATE(started_at)) AS days_covered FROM citibike.trips;

SELECT COUNT(*) AS total,
       COUNT(DISTINCT ride_id) AS distinct_rides
FROM citibike.trips;

SELECT COUNT(*) AS rides,
       SUM(start_station_id IS NULL) AS no_start_station,
       SUM(end_station_id IS NULL) AS no_end_station,
       COUNT(DISTINCT start_station_id) AS start_ids,
       COUNT(DISTINCT start_station_name) AS start_names
FROM citibike.trips;

SELECT start_station_name,
       COUNT(DISTINCT start_station_id) AS id_count,
       GROUP_CONCAT(DISTINCT start_station_id) AS ids
FROM citibike.trips
WHERE start_station_name IS NOT NULL
GROUP BY start_station_name
HAVING COUNT(DISTINCT start_station_id) > 1;

SELECT 'start' AS side, start_station_id AS id, COUNT(*) AS rides
FROM citibike.trips
WHERE start_station_id LIKE '%\_%'
GROUP BY start_station_id
UNION ALL
SELECT 'end', end_station_id, COUNT(*)
FROM citibike.trips
WHERE end_station_id LIKE '%\_%'
GROUP BY end_station_id;