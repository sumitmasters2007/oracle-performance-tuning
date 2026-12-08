
-- ============================================================
-- File Name    : pga_memory_pressure.sql
-- Purpose      : Identify Oracle PGA memory pressure
-- Database     : Oracle 19c
-- Description  : Reviews PGA allocation, over-allocation,
--                workarea execution statistics, and active
--                workareas using temporary storage.
-- ============================================================

SET LINESIZE 240
SET PAGESIZE 100
SET VERIFY OFF

COLUMN name FORMAT A42
COLUMN value FORMAT 999,999,999,999,990
COLUMN pga_target_mb FORMAT 999,999,990.00
COLUMN pga_limit_mb FORMAT 999,999,990.00
COLUMN actual_mem_mb FORMAT 999,999,990.00
COLUMN tempseg_mb FORMAT 999,999,990.00
COLUMN username FORMAT A20
COLUMN sql_id FORMAT A15
COLUMN operation_type FORMAT A20

PROMPT
PROMPT ============================================================
PROMPT 1. PGA CONFIGURATION
PROMPT ============================================================

SELECT
    name,
    display_value
FROM v$parameter
WHERE name IN (
    'pga_aggregate_target',
    'pga_aggregate_limit',
    'workarea_size_policy',
    'statistics_level'
)
ORDER BY name;

PROMPT
PROMPT ============================================================
PROMPT 2. PGA MEMORY STATISTICS
PROMPT ============================================================

SELECT
    name,
    value,
    CASE
        WHEN name IN (
            'aggregate PGA target parameter',
            'aggregate PGA auto target',
            'total PGA allocated',
            'maximum PGA allocated',
            'total PGA inuse'
        )
        THEN ROUND(value / 1024 / 1024, 2)
    END AS value_mb
FROM v$pgastat
WHERE name IN (
    'aggregate PGA target parameter',
    'aggregate PGA auto target',
    'total PGA allocated',
    'maximum PGA allocated',
    'total PGA inuse',
    'over allocation count',
    'cache hit percentage',
    'process count',
    'maximum PGA allocated'
)
ORDER BY name;

PROMPT
PROMPT ============================================================
PROMPT 3. PGA WORKAREA EXECUTION STATISTICS
PROMPT ============================================================

SELECT
    name,
    value
FROM v$sysstat
WHERE name IN (
    'workarea executions - optimal',
    'workarea executions - onepass',
    'workarea executions - multipass'
)
ORDER BY name;

PROMPT
PROMPT ============================================================
PROMPT 4. ACTIVE WORKAREAS USING TEMPORARY STORAGE
PROMPT ============================================================

SELECT
    w.sid,
    s.serial#,
    s.username,
    s.sql_id,
    w.operation_type,
    ROUND(w.actual_mem_used / 1024 / 1024, 2)
        AS actual_mem_mb,
    ROUND(w.tempseg_size / 1024 / 1024, 2)
        AS tempseg_mb,
    w.number_passes
FROM v$sql_workarea_active w
LEFT JOIN v$session s
    ON s.sid = w.sid
WHERE NVL(w.tempseg_size, 0) > 0
ORDER BY w.tempseg_size DESC;

PROMPT
PROMPT ============================================================
PROMPT 5. PGA TARGET ADVISOR
PROMPT ============================================================

SELECT
    ROUND(pga_target_for_estimate / 1024 / 1024, 2)
        AS pga_target_mb,
    pga_target_factor,
    estd_pga_cache_hit_percentage,
    estd_overalloc_count,
    ROUND(estd_extra_bytes_rw / 1024 / 1024, 2)
        AS estd_extra_mb_rw
FROM v$pga_target_advice
ORDER BY pga_target_for_estimate;

PROMPT
PROMPT ============================================================
PROMPT END OF PGA MEMORY PRESSURE REPORT
PROMPT ============================================================

SET VERIFY ON
