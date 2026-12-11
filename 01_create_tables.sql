-- 01_create_tables.sql
-- NYC Citi Bike ridership analysis, June 2026
--
-- Creates the citibike database and the empty trips table.
-- Data source: Citi Bike System Data, monthly trip file 202606-citibike-tripdata
-- (six CSV files, loaded in 02_load_data.sql).
-- Each row in trips is one ride.

CREATE DATABASE IF NOT EXISTS citibike;
USE citibike;

CREATE TABLE trips (
    ride_id             VARCHAR(32),    -- unique ID for each ride
    rideable_type       VARCHAR(20),    -- classic_bike or electric_bike
    started_at          DATETIME(3),    -- ride start time, with milliseconds
    ended_at            DATETIME(3),    -- ride end time, with milliseconds
    start_station_name  VARCHAR(120),
    start_station_id    VARCHAR(20),    -- text, not a number: IDs look like 7962.01
    end_station_name    VARCHAR(120),
    end_station_id      VARCHAR(20),
    start_lat           DECIMAL(11,8),  -- coordinates rounded to 8 decimals on load
    start_lng           DECIMAL(11,8),
    end_lat             DECIMAL(11,8),
    end_lng             DECIMAL(11,8),
    member_casual       VARCHAR(10)     -- member or casual
);

-- No primary key on purpose: the CSVs were loaded first, then ride_id
-- uniqueness was checked (5,384,468 rows, 5,384,468 distinct ride IDs).