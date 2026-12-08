
-- ============================================================
-- File Name    : memory_pool_fragmentation.sql
-- Purpose      : Analyze Oracle shared pool memory fragmentation
-- Database     : Oracle 19c
-- Description  : Reports shared pool free memory, free chunk
--                distribution, and memory allocation statistics.
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET VERIFY OFF

COLUMN pool FORMAT A18
COLUMN name FORMAT A35
COLUMN free_mb FORMAT 999,999,990.00
COLUMN allocated_mb FORMAT 999,999,990.00
COLUMN total_mb FORMAT 999,999,990.00
COLUMN free_chunk_mb FORMAT 999,999,990.00
COLUMN component FORMAT A35

PROMPT
PROMPT ============================================================
PROMPT SHARED POOL MEMORY SUMMARY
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
WHERE pool = 'shared pool'
GROUP BY pool;

PROMPT
PROMPT ============================================================
PROMPT SHARED POOL FREE MEMORY CHUNK DISTRIBUTION
PROMPT ============================================================

SELECT
    COUNT(*) AS free_chunk_count,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS total_free_mb,
    ROUND(MAX(bytes) / 1024 / 1024, 2) AS largest_free_chunk_mb,
    ROUND(AVG(bytes) / 1024, 2) AS average_free_chunk_kb,
    ROUND(MIN(bytes) / 1024, 2) AS smallest_free_chunk_kb
FROM v$sgastat
WHERE pool = 'shared pool'
  AND name = 'free memory';

PROMPT
PROMPT ============================================================
PROMPT TOP SHARED POOL MEMORY COMPONENTS
PROMPT ============================================================

SELECT
    name AS component,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS allocated_mb
FROM v$sgastat
WHERE pool = 'shared pool'
  AND name <> 'free memory'
GROUP BY name
ORDER BY SUM(bytes) DESC;

PROMPT
PROMPT ============================================================
PROMPT SHARED POOL LIBRARY CACHE STATISTICS
PROMPT ============================================================

SELECT
    namespace,
    gets,
    gethits,
    ROUND(
        CASE
            WHEN gets > 0 THEN gethits * 100 / gets
            ELSE 0
        END, 2
    ) AS hit_ratio_pct,
    pins,
    pinhits,
    reloads,
    invalidations
FROM v$librarycache
ORDER BY reloads DESC;

PROMPT
PROMPT ============================================================
PROMPT END OF MEMORY FRAGMENTATION REPORT
PROMPT ============================================================

SET VERIFY ON
