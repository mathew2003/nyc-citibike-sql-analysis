-- 04_create_stations.sql
-- Builds one row per station from the trip data (start and end stations combined).
-- Name: the most common name used for that station ID.
-- Coordinates: the average of all coordinates recorded for that station ID.

USE citibike;

CREATE TABLE stations (
    station_id    VARCHAR(20) PRIMARY KEY,
    station_name  VARCHAR(120),
    lat           DECIMAL(9,6),
    lng           DECIMAL(9,6)
);

INSERT INTO stations (station_id, station_name, lat, lng)
SELECT c.station_id, n.station_name, c.lat, c.lng
FROM (
    SELECT station_id, ROUND(AVG(lat), 6) AS lat, ROUND(AVG(lng), 6) AS lng
    FROM (
        SELECT start_station_id AS station_id, start_lat AS lat, start_lng AS lng
        FROM trips WHERE start_station_id IS NOT NULL
        UNION ALL
        SELECT end_station_id, end_lat, end_lng
        FROM trips WHERE end_station_id IS NOT NULL
    ) pts
    GROUP BY station_id
) c
JOIN (
    SELECT station_id, station_name
    FROM (
        SELECT station_id, station_name,
               ROW_NUMBER() OVER (PARTITION BY station_id
                                  ORDER BY COUNT(*) DESC, station_name) AS rn
        FROM (
            SELECT start_station_id AS station_id, start_station_name AS station_name
            FROM trips
            WHERE start_station_id IS NOT NULL AND start_station_name IS NOT NULL
            UNION ALL
            SELECT end_station_id, end_station_name
            FROM trips
            WHERE end_station_id IS NOT NULL AND end_station_name IS NOT NULL
        ) nm
        GROUP BY station_id, station_name
    ) ranked
    WHERE rn = 1
) n ON n.station_id = c.station_id;

SELECT COUNT(*) AS stations,
       MIN(lat) AS min_lat, MAX(lat) AS max_lat,
       MIN(lng) AS min_lng, MAX(lng) AS max_lng
FROM citibike.stations;

SELECT COUNT(*) AS end_only_stations
FROM citibike.stations
WHERE station_id NOT IN (
    SELECT DISTINCT start_station_id FROM citibike.trips WHERE start_station_id IS NOT NULL
);