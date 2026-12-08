
-- ============================================================
-- File Name    : sga_memory_pressure.sql
-- Purpose      : Identify potential Oracle SGA memory pressure
-- Database     : Oracle 19c
-- Description  : Reviews SGA allocation, dynamic component
--                resizing, shared pool availability, buffer
--                cache statistics, and SGA advisor estimates.
-- ============================================================

SET LINESIZE 240
SET PAGESIZE 100
SET VERIFY OFF

COLUMN component FORMAT A35
COLUMN name FORMAT A40
COLUMN current_mb FORMAT 999,999,990.00
COLUMN free_mb FORMAT 999,999,990.00
COLUMN allocated_mb FORMAT 999,999,990.00
COLUMN total_sga_mb FORMAT 999,999,990.00
COLUMN sga_size_mb FORMAT 999,999,990.00

PROMPT
PROMPT ============================================================
PROMPT 1. SGA CONFIGURATION
PROMPT ============================================================

SELECT
    name,
    display_value
FROM v$parameter
WHERE name IN (
    'sga_target',
    'sga_max_size',
    'memory_target',
    'memory_max_target',
    'shared_pool_size',
    'db_cache_size',
    'statistics_level'
)
ORDER BY name;

PROMPT
PROMPT ============================================================
PROMPT 2. TOTAL SGA MEMORY
PROMPT ============================================================

SELECT
    ROUND(SUM(value) / 1024 / 1024, 2) AS total_sga_mb
FROM v$sga;

PROMPT
PROMPT ============================================================
PROMPT 3. SGA DYNAMIC COMPONENT ALLOCATION
PROMPT ============================================================

SELECT
    component,
    ROUND(current_size / 1024 / 1024, 2) AS current_mb,
    ROUND(min_size / 1024 / 1024, 2) AS minimum_mb,
    ROUND(max_size / 1024 / 1024, 2) AS maximum_mb,
    oper_count,
    last_oper_type,
    last_oper_mode,
    last_oper_time
FROM v$sga_dynamic_components
ORDER BY current_size DESC;

PROMPT
PROMPT ============================================================
PROMPT 4. SHARED POOL MEMORY AVAILABILITY
PROMPT ============================================================

SELECT
    ROUND(
        SUM(CASE WHEN name = 'free memory'
                 THEN bytes ELSE 0 END) / 1024 / 1024, 2
    ) AS free_mb,
    ROUND(
        SUM(CASE WHEN name <> 'free memory'
                 THEN bytes ELSE 0 END) / 1024 / 1024, 2
    ) AS allocated_mb,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS total_mb
FROM v$sgastat
WHERE pool = 'shared pool';

PROMPT
PROMPT ============================================================
PROMPT 5. BUFFER CACHE ADVISOR
PROMPT ============================================================

SELECT
    name,
    block_size,
    size_for_estimate,
    size_factor,
    estd_physical_reads,
    estd_physical_read_factor
FROM v$db_cache_advice
WHERE advice_status = 'ON'
ORDER BY block_size, size_for_estimate;

PROMPT
PROMPT ============================================================
PROMPT 6. SGA TARGET ADVISOR
PROMPT ============================================================

SELECT
    ROUND(sga_size / 1024, 2) AS sga_size_mb,
    sga_size_factor,
    estd_db_time,
    estd_db_time_factor,
    estd_physical_reads,
    estd_physical_read_factor
FROM v$sga_target_advice
ORDER BY sga_size;

PROMPT
PROMPT ============================================================
PROMPT END OF SGA MEMORY PRESSURE REPORT
PROMPT ============================================================

SET VERIFY ON
