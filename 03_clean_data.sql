-- 03_clean_data.sql
-- Fix station IDs with stray suffixes (e.g. 5303.06_ and 3184.07_OLD)
-- so each station has a single ID. Original CSVs are unchanged.

USE citibike;

SET SQL_SAFE_UPDATES = 0;  -- Workbench blocks updates on tables with no key; this table has none

UPDATE trips
SET start_station_id = SUBSTRING_INDEX(start_station_id, '_', 1)
WHERE start_station_id LIKE '%\_%';

UPDATE trips
SET end_station_id = SUBSTRING_INDEX(end_station_id, '_', 1)
WHERE end_station_id LIKE '%\_%';

SET SQL_SAFE_UPDATES = 1;

SELECT COUNT(DISTINCT start_station_id) AS start_ids,
       COUNT(DISTINCT start_station_name) AS start_names,
       SUM(start_station_id LIKE '%\_%') AS still_has_underscore
FROM citibike.trips;

SELECT start_station_id,
       COUNT(DISTINCT start_station_name) AS name_count,
       GROUP_CONCAT(DISTINCT start_station_name SEPARATOR ' | ') AS names
FROM citibike.trips
WHERE start_station_id IS NOT NULL
GROUP BY start_station_id
HAVING COUNT(DISTINCT start_station_name) > 1;