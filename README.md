# NYC Citi Bike Ridership Analysis (MySQL)

An analysis of 5.38 million Citi Bike trips from June 2026, written in SQL and run in MySQL. Citi Bike reported 5,494,600 trips for the month, its highest monthly total on record.

Author: Mathew Scaria

## Questions

- When do people ride, and how do weekdays differ from weekends?
- How do members and casual riders differ in volume and trip length?
- How do electric and classic bikes compare?
- Which stations are busiest?

## Key findings

| Metric | Result |
|---|---|
| Rides analyzed (June 1-30, trips of 24 hours or less) | 5,382,632 |
| Member share of rides | 79.5% |
| Electric bike share of rides | 72.1% |
| Average trip, members | 12.1 min |
| Average trip, casual riders | 19.6 min |
| Busiest day | June 3 (204,801 rides) |
| Busiest weekday hour | 5 PM (average 17,440 rides) |
| Busiest start station | W 21 St & 6 Ave (18,105 rides) |

Trip length in minutes, by rider type:

| | Rides | Mean | Median | 25th to 75th percentile | Std. dev. |
|---|---|---|---|---|---|
| Members | 4,277,592 | 12.1 | 9.0 | 5.3 to 15.3 | 14.6 |
| Casual riders | 1,105,040 | 19.6 | 13.4 | 8.0 to 22.9 | 31.5 |

What the data shows:

- **Weekdays have two commute peaks.** Ridership peaks at 8 AM (about 13,000 rides per hour) and again at 5 PM (about 17,400), with a lull around 10 AM. Weekends have no morning peak. Rides build through the morning and stay near 12,000 per hour from 1 to 6 PM.
- **Casual riders take longer trips.** The typical casual trip (median 13.4 min) is about 49% longer than the typical member trip (9.0 min). Both groups have a long right tail, so means sit well above medians.
- **E-bikes are most of the system.** Electric bikes account for 72.1% of rides, in line with Citi Bike's own reporting of over 70%. Average trip length is almost the same for both bike types (13.6 min electric, 13.7 min classic).
- **Ridership is spread out.** The 10 busiest start stations account for about 3% of rides, out of more than 2,300 stations.
- **One slow day.** Monday, June 22 had 105,559 rides, against 173,000 to 192,000 on other Mondays. Morning ridership was near normal and the drop came in the afternoon. The cause is not identified here.

## Data

- Source: [Citi Bike System Data](https://citibikenyc.com/system-data), file `202606-citibike-tripdata` (six CSVs). The trip files are not stored in this repository because of their size.
- 5,384,468 trips were loaded. Citi Bike's published files leave out trips under 60 seconds, staff trips, and trips to or from test stations.
- Each trip has start and end time, start and end station, bike type, and member or casual rider type.

## Data preparation

- **Loading:** the six CSVs were loaded with `LOAD DATA INFILE`, with blank fields stored as NULL.
- **Checks:** the row count in MySQL (5,384,468) matches the six source CSVs exactly, there are no duplicate ride IDs, and every day from May 30 to June 30 is present.
- **Station ID cleanup:** five stations appeared under two IDs because of stray suffixes (such as `5303.06_` and `3184.07_OLD`). They were merged, which updated 3,043 start IDs and 3,126 end IDs.
- **Missing stations:** 3,154 rides have no start station and 14,211 have no end station, which fits e-bikes ended away from a dock. They count in ride totals but not in station rankings.
- **Date filter:** 635 rides in the June file started on May 30 or 31. They are left out of the analysis.
- **Long trips:** about 1,200 trips lasting over 24 hours (about 0.02% of rides) are left out of trip-length and rider-mix statistics.
- **Stations table:** built from the trip data, one row per station, with its most common name and average coordinates.

## SQL skills demonstrated

Joins, CTEs, window functions (rolling average, ROW_NUMBER for percentiles), conditional aggregation, UNION ALL, subqueries, date and time functions, data cleaning with UPDATE, and bulk loading.

## Repository contents

| File | Purpose |
|---|---|
| `01_create_tables.sql` | Creates the database and the `trips` table |
| `02_load_data.sql` | Loads the CSVs and runs data-quality checks |
| `03_clean_data.sql` | Fixes the station ID suffixes |
| `04_create_stations.sql` | Builds the `stations` table |
| `05_analysis.sql` | The analysis queries |
| `06_summary_table.sql` | The key findings table |

## How to reproduce

1. Download `202606-citibike-tripdata.zip` from the link above and unzip it.
2. Copy the CSVs into the folder MySQL allows for file loading (run `SHOW VARIABLES LIKE 'secure_file_priv';` to find it).
3. Run the scripts in order. In `02_load_data.sql`, change the file number in the `LOAD DATA` statement and run it once per file, checking `COUNT(*)` after each.

Built with MySQL 8.0 and MySQL Workbench on Windows.

## Limitations

- This is one month, so the results say nothing about seasons or year-over-year change.
- The analysis is descriptive. It covers the full published file for the month, not a sample.
- The loaded count (5,384,468) is about 2% below the 5,494,600 trips Citi Bike reported for June. The loaded count matches the published CSVs exactly, so the difference is not from loading. The published files leave out some trips, but I did not confirm that this explains the gap or how the reported total is defined.
- Weekday and weekend hourly averages assume 22 weekdays and 8 weekend days in June 2026. Juneteenth counts as a weekday.
- Station coordinates are averages of the recorded positions, and there is no borough field in the data.