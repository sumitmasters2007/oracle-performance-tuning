
-- ============================================================
-- File Name    : memory_advisor_summary.sql
-- Purpose      : Consolidated Oracle memory advisor report
-- Database     : Oracle 19c
-- Description  : Summarizes SGA, PGA, buffer cache, and
--                shared pool advisor recommendations.
-- ============================================================

SET LINESIZE 240
SET PAGESIZE 100
SET VERIFY OFF

COLUMN advisor FORMAT A20
COLUMN recommended_size_mb FORMAT 999,999,990.00
COLUMN size_factor FORMAT 990.00
COLUMN estimated_metric FORMAT A35
COLUMN estimated_value FORMAT 999,999,999,999,990.00
COLUMN parameter_name FORMAT A30
COLUMN parameter_value FORMAT A25

PROMPT
PROMPT ============================================================
PROMPT 1. CURRENT MEMORY CONFIGURATION
PROMPT ============================================================

SELECT
    name AS parameter_name,
    display_value AS parameter_value
FROM v$parameter
WHERE name IN (
    'memory_target',
    'memory_max_target',
    'sga_target',
    'sga_max_size',
    'pga_aggregate_target',
    'pga_aggregate_limit',
    'shared_pool_size',
    'db_cache_size',
    'statistics_level'
)
ORDER BY name;

PROMPT
PROMPT ============================================================
PROMPT 2. SGA TARGET ADVISOR
PROMPT ============================================================

SELECT
    'SGA' AS advisor,
    ROUND(sga_size / 1024, 2) AS recommended_size_mb,
    sga_size_factor AS size_factor,
    'ESTIMATED DB TIME' AS estimated_metric,
    estd_db_time AS estimated_value
FROM v$sga_target_advice
ORDER BY sga_size;

PROMPT
PROMPT ============================================================
PROMPT 3. PGA TARGET ADVISOR
PROMPT ============================================================

SELECT
    'PGA' AS advisor,
    ROUND(pga_target_for_estimate / 1024 / 1024, 2)
        AS recommended_size_mb,
    pga_target_factor AS size_factor,
    'CACHE HIT PERCENTAGE' AS estimated_metric,
    estd_pga_cache_hit_percentage AS estimated_value
FROM v$pga_target_advice
ORDER BY pga_target_for_estimate;

PROMPT
PROMPT ============================================================
PROMPT 4. BUFFER CACHE ADVISOR
PROMPT ============================================================

SELECT
    'BUFFER CACHE' AS advisor,
    ROUND(size_for_estimate * block_size / 1024 / 1024, 2)
        AS recommended_size_mb,
    size_factor,
    'ESTIMATED PHYSICAL READS' AS estimated_metric,
    estd_physical_reads AS estimated_value
FROM v$db_cache_advice
WHERE advice_status = 'ON'
ORDER BY block_size, size_for_estimate;

PROMPT
PROMPT ============================================================
PROMPT 5. SHARED POOL ADVISOR
PROMPT ============================================================

SELECT
    'SHARED POOL' AS advisor,
    ROUND(shared_pool_size / 1024 / 1024, 2)
        AS recommended_size_mb,
    shared_pool_size_factor AS size_factor,
    'ESTIMATED LIBRARY CACHE TIME SAVED' AS estimated_metric,
    estd_lc_time_saved AS estimated_value
FROM v$shared_pool_advice
ORDER BY shared_pool_size;

PROMPT
PROMPT ============================================================
PROMPT 6. CURRENT PGA STATISTICS
PROMPT ============================================================

SELECT
    name,
    ROUND(value / 1024 / 1024, 2) AS value_mb
FROM v$pgastat
WHERE name IN (
    'total PGA allocated',
    'maximum PGA allocated',
    'total PGA inuse',
    'aggregate PGA auto target'
)
ORDER BY name;

PROMPT
PROMPT ============================================================
PROMPT END OF MEMORY ADVISOR SUMMARY
PROMPT ============================================================

SET VERIFY ON

