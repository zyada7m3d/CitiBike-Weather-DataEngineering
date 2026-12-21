-- CitiBike Weather Data Warehouse
-- Read-only schema inspection.
-- Existing PostgreSQL tables are NOT recreated or modified.

SELECT
    table_name,
    ordinal_position,
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name IN (
      'dim_date',
      'dim_station',
      'fact_ride_weather'
  )
ORDER BY
    CASE table_name
        WHEN 'dim_date' THEN 1
        WHEN 'dim_station' THEN 2
        WHEN 'fact_ride_weather' THEN 3
    END,
    ordinal_position;

-- Inspect primary and foreign key constraints.
SELECT
    tc.table_name,
    tc.constraint_name,
    tc.constraint_type,
    kcu.column_name,
    ccu.table_name AS referenced_table,
    ccu.column_name AS referenced_column
FROM information_schema.table_constraints tc
LEFT JOIN information_schema.key_column_usage kcu
    ON tc.constraint_name = kcu.constraint_name
   AND tc.table_schema = kcu.table_schema
LEFT JOIN information_schema.constraint_column_usage ccu
    ON tc.constraint_name = ccu.constraint_name
   AND tc.table_schema = ccu.table_schema
WHERE tc.table_schema = 'public'
  AND tc.table_name IN (
      'dim_date',
      'dim_station',
      'fact_ride_weather'
  )
ORDER BY tc.table_name, tc.constraint_name;
