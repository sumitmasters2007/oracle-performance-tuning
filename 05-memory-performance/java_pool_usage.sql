
-- ============================================================
-- File Name    : java_pool_usage.sql
-- Purpose      : Monitor Oracle Java Pool memory allocation
-- Database     : Oracle 19c
-- Description  : Reports Java Pool configuration, allocated
--                memory, free memory, and memory components.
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
PROMPT JAVA POOL CONFIGURATION
PROMPT ============================================================

SELECT
    name,
    display_value AS parameter_value
FROM v$parameter
WHERE name IN (
    'java_pool_size',
    'sga_target',
    'sga_max_size',
    'memory_target',
    'memory_max_target',
    'statistics_level'
)
ORDER BY name;

PROMPT
PROMPT ============================================================
PROMPT JAVA POOL MEMORY COMPONENTS
PROMPT ============================================================

SELECT
    pool,
    name,
    ROUND(bytes / 1024 / 1024, 2) AS allocated_mb
FROM v$sgastat
WHERE pool = 'java pool'
ORDER BY bytes DESC;

PROMPT
PROMPT ============================================================
PROMPT JAVA POOL ALLOCATED AND FREE MEMORY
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
WHERE pool = 'java pool'
GROUP BY pool;

PROMPT
PROMPT ============================================================
PROMPT END OF JAVA POOL REPORT
PROMPT ============================================================

SET VERIFY ON
