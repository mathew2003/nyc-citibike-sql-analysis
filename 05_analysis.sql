-- 05_analysis.sql
-- Analysis of NYC Citi Bike rides, June 2026
-- Rides starting June 1-30, 2026 (a few rides from May 30-31 are in the source files and excluded here)

USE citibike;

-- Check: trips that fall into two exclusion groups
-- (started in May AND longer than 24 hours). Explains why
-- 635 + 1,229 exclusions remove 1,836 trips, not 1,864.
SELECT COUNT(*) AS overlap
FROM citibike.trips
WHERE started_at < '2026-06-01'
  AND TIMESTAMPDIFF(SECOND, started_at, ended_at) > 86400;
  -- Result: 28

-- Q0a. What bike types exist, and how many rides of each?
SELECT rideable_type, COUNT(*) AS rides
FROM trips
GROUP BY rideable_type;

-- Q0b. Trip duration sanity check
SELECT SUM(ended_at < started_at) AS negative_duration,
       SUM(TIMESTAMPDIFF(SECOND, started_at, ended_at) > 86400) AS longer_than_24h,
       MAX(TIMESTAMPDIFF(SECOND, started_at, ended_at)) / 3600 AS longest_hours,
       ROUND(AVG(TIMESTAMPDIFF(SECOND, started_at, ended_at)) / 60, 1) AS avg_minutes
FROM trips;

-- Q1. Members vs casual riders: volume and average trip length
SELECT member_casual,
       COUNT(*) AS rides,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_rides,
       ROUND(AVG(TIMESTAMPDIFF(SECOND, started_at, ended_at)) / 60, 1) AS avg_minutes
FROM trips
WHERE started_at >= '2026-06-01' AND started_at < '2026-07-01'
  AND TIMESTAMPDIFF(SECOND, started_at, ended_at) <= 86400
GROUP BY member_casual;

-- Q2. Electric vs classic bikes: volume and average trip length
SELECT rideable_type,
       COUNT(*) AS rides,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_rides,
       ROUND(AVG(TIMESTAMPDIFF(SECOND, started_at, ended_at)) / 60, 1) AS avg_minutes
FROM trips
WHERE started_at >= '2026-06-01' AND started_at < '2026-07-01'
  AND TIMESTAMPDIFF(SECOND, started_at, ended_at) <= 86400
GROUP BY rideable_type;

-- Q3. Rides by hour of day, weekday vs weekend (average per day, since June 2026 has 22 weekdays and 8 weekend days)
SELECT CASE WHEN DAYOFWEEK(started_at) IN (1, 7) THEN 'Weekend' ELSE 'Weekday' END AS day_type,
       HOUR(started_at) AS hour_of_day,
       COUNT(*) AS rides,
       ROUND(COUNT(*) / COUNT(DISTINCT DATE(started_at))) AS avg_rides_per_day
FROM trips
WHERE started_at >= '2026-06-01' AND started_at < '2026-07-01'
GROUP BY day_type, hour_of_day
ORDER BY day_type, hour_of_day;

-- Q4. Top 10 busiest start stations (JOIN to the stations table)
SELECT s.station_name,
       COUNT(*) AS rides_started
FROM trips t
JOIN stations s ON s.station_id = t.start_station_id
WHERE t.started_at >= '2026-06-01' AND t.started_at < '2026-07-01'
GROUP BY s.station_id, s.station_name
ORDER BY rides_started DESC
LIMIT 10;

-- Q5. Rides per day with a 7-day rolling average (CTE + window function)
WITH daily AS (
    SELECT DATE(started_at) AS ride_date, COUNT(*) AS rides
    FROM trips
    WHERE started_at >= '2026-06-01' AND started_at < '2026-07-01'
    GROUP BY DATE(started_at)
)
SELECT ride_date,
       DAYNAME(ride_date) AS weekday,
       rides,
       ROUND(AVG(rides) OVER (ORDER BY ride_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW)) AS rolling_7day_avg
FROM daily
ORDER BY ride_date;

-- Q5b. Hourly rides on June 22, to see whether the dip is a data gap or a slow day
SELECT HOUR(started_at) AS hour_of_day, COUNT(*) AS rides
FROM trips
WHERE DATE(started_at) = '2026-06-22'
GROUP BY hour_of_day
ORDER BY hour_of_day;

-- Q6. Descriptive statistics table: trip duration (minutes) by rider type
-- Excludes rides over 24 hours. Percentiles use the nearest-rank method.
WITH d AS (
    SELECT member_casual,
           TIMESTAMPDIFF(SECOND, started_at, ended_at) / 60 AS mins,
           ROW_NUMBER() OVER (PARTITION BY member_casual
                              ORDER BY TIMESTAMPDIFF(SECOND, started_at, ended_at)) AS rn,
           COUNT(*) OVER (PARTITION BY member_casual) AS n
    FROM trips
    WHERE started_at >= '2026-06-01' AND started_at < '2026-07-01'
      AND TIMESTAMPDIFF(SECOND, started_at, ended_at) <= 86400
)
SELECT member_casual,
       COUNT(*)                                        AS rides,
       ROUND(AVG(mins), 1)                             AS mean_min,
       ROUND(STDDEV_SAMP(mins), 1)                     AS std_dev_min,
       ROUND(MIN(mins), 1)                             AS min_min,
       ROUND(MIN(CASE WHEN rn >= 0.25 * n THEN mins END), 1) AS p25_min,
       ROUND(MIN(CASE WHEN rn >= 0.50 * n THEN mins END), 1) AS median_min,
       ROUND(MIN(CASE WHEN rn >= 0.75 * n THEN mins END), 1) AS p75_min,
       ROUND(MAX(mins), 1)                             AS max_min
FROM d
GROUP BY member_casual;