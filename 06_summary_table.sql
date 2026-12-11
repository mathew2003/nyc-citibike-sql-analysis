-- 06_summary_table.sql
-- Key findings in one table. June 1-30, 2026. Averages and shares exclude trips over 24 hours.
USE citibike;

WITH jun AS (
    SELECT * FROM trips
    WHERE started_at >= '2026-06-01' AND started_at < '2026-07-01'
),
jun24 AS (
    SELECT * FROM jun
    WHERE TIMESTAMPDIFF(SECOND, started_at, ended_at) <= 86400
),
busiest_day AS (
    SELECT DATE(started_at) AS d, COUNT(*) AS rides
    FROM jun GROUP BY DATE(started_at) ORDER BY rides DESC LIMIT 1
),
busiest_hour AS (
    SELECT HOUR(started_at) AS h, COUNT(*) AS rides
    FROM jun WHERE DAYOFWEEK(started_at) NOT IN (1, 7)
    GROUP BY HOUR(started_at) ORDER BY rides DESC LIMIT 1
),
busiest_station AS (
    SELECT s.station_name, COUNT(*) AS rides
    FROM jun t JOIN stations s ON s.station_id = t.start_station_id
    GROUP BY s.station_id, s.station_name ORDER BY rides DESC LIMIT 1
)
SELECT 1 AS sort_order, 'Rides analyzed' AS metric, FORMAT(COUNT(*), 0) AS value
FROM jun24
UNION ALL
SELECT 2, 'Member share of rides',
       CONCAT(ROUND(100 * AVG(member_casual = 'member'), 1), '%') FROM jun24
UNION ALL
SELECT 3, 'Electric bike share of rides',
       CONCAT(ROUND(100 * AVG(rideable_type = 'electric_bike'), 1), '%') FROM jun24
UNION ALL
SELECT 4, 'Average trip, members',
       CONCAT(ROUND(AVG(CASE WHEN member_casual = 'member'
                        THEN TIMESTAMPDIFF(SECOND, started_at, ended_at) END) / 60, 1), ' min')
FROM jun24
UNION ALL
SELECT 5, 'Average trip, casual riders',
       CONCAT(ROUND(AVG(CASE WHEN member_casual = 'casual'
                        THEN TIMESTAMPDIFF(SECOND, started_at, ended_at) END) / 60, 1), ' min')
FROM jun24
UNION ALL
SELECT 6, 'Busiest day', CONCAT(d, ' (', FORMAT(rides, 0), ' rides)') FROM busiest_day
UNION ALL
SELECT 7, 'Busiest weekday hour', CONCAT(h, ':00 (avg ', FORMAT(ROUND(rides / 22), 0), ' rides)') FROM busiest_hour
UNION ALL
SELECT 8, 'Busiest start station', CONCAT(station_name, ' (', FORMAT(rides, 0), ' rides)') FROM busiest_station
ORDER BY sort_order;
