
-- ============================================================
-- File Name   : shared_pool_usage.sql
-- Description : Analyze Oracle shared pool memory utilization
-- Database    : Oracle Database 19c
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET VERIFY OFF

COLUMN pool FORMAT A20
COLUMN name FORMAT A40
COLUMN namespace FORMAT A25
COLUMN parameter FORMAT A35

PROMPT
PROMPT === SHARED POOL MEMORY SUMMARY ===

SELECT
    pool,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS total_size_mb
FROM
    v$sgastat
WHERE
    pool = 'shared pool'
GROUP BY
    pool;

PROMPT
PROMPT === SHARED POOL MEMORY BREAKDOWN ===

SELECT *
FROM (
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
)
WHERE ROWNUM <= 30;

PROMPT
PROMPT === SHARED POOL FREE MEMORY ===

SELECT
    pool,
    name,
    ROUND(bytes / 1024 / 1024, 2) AS free_memory_mb
FROM
    v$sgastat
WHERE
    pool = 'shared pool'
    AND name = 'free memory';

PROMPT
PROMPT === LIBRARY CACHE SUMMARY ===

SELECT
    namespace,
    gets,
    gethits,
    ROUND(
        gethits / NULLIF(gets, 0) * 100,
        2
    ) AS get_hit_pct,
    pins,
    pinhits,
    ROUND(
        pinhits / NULLIF(pins, 0) * 100,
        2
    ) AS pin_hit_pct,
    reloads,
    invalidations
FROM
    v$librarycache
ORDER BY
    gets DESC;

PROMPT
PROMPT === DICTIONARY CACHE SUMMARY ===

SELECT
    parameter,
    gets,
    getmisses,
    ROUND(
        (gets - getmisses) / NULLIF(gets, 0) * 100,
        2
    ) AS hit_pct
FROM
    v$rowcache
ORDER BY
    gets DESC;

PROMPT
PROMPT === SHARED POOL CONFIGURATION ===

SELECT
    name,
    display_value
FROM
    v$parameter
WHERE
    name IN (
        'shared_pool_size',
        'sga_target',
        'sga_max_size',
        'memory_target',
        'memory_max_target'
    )
ORDER BY
    name;

-- ============================================================
-- End of Script
-- ============================================================
