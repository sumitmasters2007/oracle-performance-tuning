
-- ============================================================
-- File Name   : tablespace_free_space.sql
-- Description : Analyze free space and free extents
-- Database    : Oracle Database 19c
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET VERIFY OFF

COLUMN tablespace_name FORMAT A25

PROMPT
PROMPT === TOTAL FREE SPACE BY TABLESPACE ===

SELECT
    tablespace_name,
    COUNT(*) AS free_extent_count,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS total_free_mb,
    ROUND(MAX(bytes) / 1024 / 1024, 2) AS largest_free_extent_mb,
    ROUND(MIN(bytes) / 1024 / 1024, 2) AS smallest_free_extent_mb
FROM
    dba_free_space
GROUP BY
    tablespace_name
ORDER BY
    SUM(bytes) DESC;

PROMPT
PROMPT === TABLESPACE ALLOCATED VS FREE SPACE ===

WITH allocated AS (
    SELECT
        tablespace_name,
        SUM(bytes) AS allocated_bytes
    FROM
        dba_data_files
    GROUP BY
        tablespace_name
),
free_space AS (
    SELECT
        tablespace_name,
        SUM(bytes) AS free_bytes
    FROM
        dba_free_space
    GROUP BY
        tablespace_name
)
SELECT
    a.tablespace_name,
    ROUND(a.allocated_bytes / 1024 / 1024, 2) AS allocated_mb,
    ROUND(NVL(f.free_bytes, 0) / 1024 / 1024, 2) AS free_mb,
    ROUND(
        (a.allocated_bytes - NVL(f.free_bytes, 0))
        / 1024 / 1024,
        2
    ) AS used_mb,
    ROUND(
        NVL(f.free_bytes, 0) / NULLIF(a.allocated_bytes, 0) * 100,
        2
    ) AS free_pct
FROM
    allocated a
LEFT JOIN
    free_space f
    ON f.tablespace_name = a.tablespace_name
ORDER BY
    free_pct;

PROMPT
PROMPT === LARGEST FREE EXTENTS ===

SELECT *
FROM (
    SELECT
        tablespace_name,
        file_id,
        block_id,
        blocks,
        ROUND(bytes / 1024 / 1024, 2) AS free_extent_mb
    FROM
        dba_free_space
    ORDER BY
        bytes DESC
)
WHERE ROWNUM <= 50;

PROMPT
PROMPT === TABLESPACE DATAFILE AUTOEXTEND CAPACITY ===

SELECT
    tablespace_name,
    COUNT(*) AS datafile_count,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS allocated_mb,
    ROUND(
        SUM(
            CASE
                WHEN autoextensible = 'YES'
                THEN GREATEST(maxbytes - bytes, 0)
                ELSE 0
            END
        ) / 1024 / 1024,
        2
    ) AS additional_growth_capacity_mb
FROM
    dba_data_files
GROUP BY
    tablespace_name
ORDER BY
    additional_growth_capacity_mb;

-- ============================================================
-- End of Script
-- ============================================================
