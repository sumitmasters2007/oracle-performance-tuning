
-- ============================================================
-- File Name   : buffer_cache_usage.sql
-- Description : Analyze Oracle database buffer cache
-- Database    : Oracle Database 19c
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET VERIFY OFF

COLUMN name FORMAT A30
COLUMN statistic_name FORMAT A40
COLUMN value FORMAT A25

PROMPT
PROMPT === BUFFER CACHE CONFIGURATION ===

SELECT
    name,
    block_size,
    current_size,
    buffers,
    ROUND(current_size / 1024 / 1024, 2) AS cache_size_mb
FROM
    v$buffer_pool
ORDER BY
    name;

PROMPT
PROMPT === BUFFER CACHE HIT RATIO ===

SELECT
    ROUND(
        (1 - (
            physical.value /
            NULLIF(
                dbblock.value + consistent.value,
                0
            )
        )) * 100,
        2
    ) AS buffer_cache_hit_pct
FROM
    v$sysstat physical
JOIN
    v$sysstat dbblock
    ON dbblock.name = 'db block gets'
JOIN
    v$sysstat consistent
    ON consistent.name = 'consistent gets'
WHERE
    physical.name = 'physical reads';

PROMPT
PROMPT === BUFFER CACHE READ STATISTICS ===

SELECT
    name,
    value
FROM
    v$sysstat
WHERE
    name IN (
        'db block gets',
        'consistent gets',
        'physical reads',
        'physical reads direct',
        'physical reads cache'
    )
ORDER BY
    name;

PROMPT
PROMPT === BUFFER CACHE ADVISORY ===

SELECT
    size_for_estimate,
    size_factor,
    buffers_for_estimate,
    estd_physical_read_factor,
    estd_physical_reads
FROM
    v$db_cache_advice
WHERE
    name = 'DEFAULT'
    AND block_size = (
        SELECT value
        FROM v$parameter
        WHERE name = 'db_block_size'
    )
ORDER BY
    size_for_estimate;

PROMPT
PROMPT === BUFFER CACHE CONFIGURATION PARAMETERS ===

SELECT
    name,
    display_value
FROM
    v$parameter
WHERE
    name IN (
        'db_cache_size',
        'db_keep_cache_size',
        'db_recycle_cache_size',
        'db_block_size',
        'sga_target'
    )
ORDER BY
    name;

-- ============================================================
-- End of Script
-- ============================================================
