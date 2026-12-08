
-- ============================================================
-- File Name    : shared_pool_advisor.sql
-- Purpose      : Analyze Oracle Shared Pool Advisor estimates
-- Database     : Oracle 19c
-- Description  : Reviews estimated shared pool sizes, memory
--                usage, and library cache reload estimates.
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET VERIFY OFF

COLUMN shared_pool_size_mb FORMAT 999,999,990.00
COLUMN shared_pool_size_factor FORMAT 990.00
COLUMN estd_lc_size_mb FORMAT 999,999,990.00
COLUMN estd_lc_memory_objects FORMAT 999,999,999,990
COLUMN estd_lc_time_saved FORMAT 999,999,999,990
COLUMN estd_lc_time_saved_factor FORMAT 990.000

PROMPT
PROMPT ============================================================
PROMPT SHARED POOL CONFIGURATION
PROMPT ============================================================

SELECT
    name,
    display_value
FROM v$parameter
WHERE name IN (
    'shared_pool_size',
    'sga_target',
    'sga_max_size',
    'statistics_level'
)
ORDER BY name;

PROMPT
PROMPT ============================================================
PROMPT SHARED POOL ADVISOR RECOMMENDATIONS
PROMPT ============================================================

SELECT
    shared_pool_size,
    ROUND(shared_pool_size / 1024 / 1024, 2)
        AS shared_pool_size_mb,
    shared_pool_size_factor,
    estd_lc_size,
    ROUND(estd_lc_size / 1024 / 1024, 2)
        AS estd_lc_size_mb,
    estd_lc_memory_objects,
    estd_lc_time_saved,
    estd_lc_time_saved_factor
FROM v$shared_pool_advice
ORDER BY shared_pool_size;

PROMPT
PROMPT ============================================================
PROMPT CURRENT SHARED POOL ADVISOR ROW
PROMPT ============================================================

SELECT
    shared_pool_size,
    ROUND(shared_pool_size / 1024 / 1024, 2)
        AS shared_pool_size_mb,
    shared_pool_size_factor,
    estd_lc_size,
    estd_lc_memory_objects,
    estd_lc_time_saved,
    estd_lc_time_saved_factor
FROM v$shared_pool_advice
WHERE shared_pool_size_factor = 1;

PROMPT
PROMPT ============================================================
PROMPT SHARED POOL MEMORY COMPONENTS
PROMPT ============================================================

SELECT
    pool,
    name,
    ROUND(bytes / 1024 / 1024, 2) AS allocated_mb
FROM v$sgastat
WHERE pool = 'shared pool'
ORDER BY bytes DESC;

PROMPT
PROMPT ============================================================
PROMPT END OF SHARED POOL ADVISOR REPORT
PROMPT ============================================================

SET VERIFY ON
