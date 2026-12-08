
-- ============================================================
-- File Name    : streams_pool_usage.sql
-- Purpose      : Monitor Oracle Streams Pool memory allocation
-- Database     : Oracle 19c
-- Description  : Reports Streams Pool configuration, memory
--                components, allocated memory, and free memory.
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET VERIFY OFF

COLUMN pool FORMAT A18
COLUMN name FORMAT A40
COLUMN allocated_mb FORMAT 999,999,990.00
COLUMN free_mb FORMAT 999,999,990.00
COLUMN total_mb FORMAT 999,999,990.00
COLUMN parameter_value FORMAT A25

PROMPT
PROMPT ============================================================
PROMPT STREAMS POOL CONFIGURATION
PROMPT ============================================================

SELECT
    name,
    display_value AS parameter_value
FROM v$parameter
WHERE name IN (
    'streams_pool_size',
    'sga_target',
    'sga_max_size',
    'memory_target',
    'memory_max_target',
    'statistics_level'
)
ORDER BY name;

PROMPT
PROMPT ============================================================
PROMPT STREAMS POOL MEMORY COMPONENTS
PROMPT ============================================================

SELECT
    pool,
    name,
    ROUND(bytes / 1024 / 1024, 2) AS allocated_mb
FROM v$sgastat
WHERE pool = 'streams pool'
ORDER BY bytes DESC;

PROMPT
PROMPT ============================================================
PROMPT STREAMS POOL ALLOCATED AND FREE MEMORY
PROMPT ============================================================

SELECT
    pool,
    ROUND(
        SUM(CASE WHEN name = 'free memory' THEN bytes ELSE 0 END)
        / 1024 / 1024, 2
    ) AS free_mb,
    ROUND(
        SUM(CASE WHEN name <> 'free memory' THEN bytes ELSE 0 END)
        / 1024 / 1024, 2
    ) AS allocated_mb,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS total_mb
FROM v$sgastat
WHERE pool = 'streams pool'
GROUP BY pool;

PROMPT
PROMPT ============================================================
PROMPT END OF STREAMS POOL REPORT
PROMPT ============================================================

SET VERIFY ON
