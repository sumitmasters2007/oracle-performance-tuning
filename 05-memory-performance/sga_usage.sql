
-- ============================================================
-- File Name   : sga_usage.sql
-- Description : Analyze Oracle SGA memory utilization
-- Database    : Oracle Database 19c
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET VERIFY OFF

COLUMN component FORMAT A35
COLUMN pool FORMAT A25
COLUMN name FORMAT A35

PROMPT
PROMPT === TOTAL SGA ALLOCATION ===

SELECT
    name,
    ROUND(value / 1024 / 1024, 2) AS size_mb
FROM
    v$sga
ORDER BY
    value DESC;

PROMPT
PROMPT === SGA COMPONENT BREAKDOWN ===

SELECT
    component,
    ROUND(current_size / 1024 / 1024, 2) AS current_size_mb,
    ROUND(min_size / 1024 / 1024, 2) AS min_size_mb,
    ROUND(max_size / 1024 / 1024, 2) AS max_size_mb,
    ROUND(user_specified_size / 1024 / 1024, 2)
        AS configured_size_mb,
    oper_count
FROM
    v$sga_dynamic_components
ORDER BY
    current_size DESC;

PROMPT
PROMPT === SGA MEMORY PARAMETERS ===

SELECT
    name,
    display_value
FROM
    v$parameter
WHERE
    name IN (
        'sga_target',
        'sga_max_size',
        'db_cache_size',
        'shared_pool_size',
        'large_pool_size',
        'java_pool_size',
        'streams_pool_size',
        'memory_target',
        'memory_max_target'
    )
ORDER BY
    name;

PROMPT
PROMPT === BUFFER CACHE SIZE ===

SELECT
    name,
    block_size,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS cache_size_mb
FROM
    v$buffer_pool
GROUP BY
    name,
    block_size
ORDER BY
    cache_size_mb DESC;

PROMPT
PROMPT === SHARED POOL MEMORY SUMMARY ===

SELECT
    pool,
    name,
    ROUND(bytes / 1024 / 1024, 2) AS size_mb
FROM
    v$sgastat
WHERE
    pool = 'shared pool'
ORDER BY
    bytes DESC
FETCH FIRST 20 ROWS ONLY;

PROMPT
PROMPT === SGA MEMORY SUMMARY ===

SELECT
    ROUND(SUM(value) / 1024 / 1024, 2) AS total_sga_mb
FROM
    v$sga;

-- ============================================================
-- End of Script
-- ============================================================
