
-- ============================================================
-- File Name   : segment_space_by_schema.sql
-- Description : Analyze database segment storage by schema
-- Database    : Oracle Database 19c
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET VERIFY OFF

COLUMN owner FORMAT A25
COLUMN segment_type FORMAT A25

PROMPT
PROMPT === TOTAL STORAGE CONSUMPTION BY SCHEMA ===

SELECT
    owner,
    COUNT(*) AS segment_count,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS total_size_mb,
    ROUND(SUM(bytes) / 1024 / 1024 / 1024, 2) AS total_size_gb
FROM
    dba_segments
GROUP BY
    owner
ORDER BY
    SUM(bytes) DESC;

PROMPT
PROMPT === STORAGE CONSUMPTION BY SCHEMA AND SEGMENT TYPE ===

SELECT
    owner,
    segment_type,
    COUNT(*) AS segment_count,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS total_size_mb
FROM
    dba_segments
GROUP BY
    owner,
    segment_type
ORDER BY
    owner,
    SUM(bytes) DESC;

PROMPT
PROMPT === TOP 25 SCHEMAS BY STORAGE CONSUMPTION ===

SELECT *
FROM (
    SELECT
        owner,
        ROUND(SUM(bytes) / 1024 / 1024, 2) AS total_size_mb,
        ROUND(SUM(bytes) / 1024 / 1024 / 1024, 2) AS total_size_gb
    FROM
        dba_segments
    GROUP BY
        owner
    ORDER BY
        SUM(bytes) DESC
)
WHERE ROWNUM <= 25;

PROMPT
PROMPT === TABLE STORAGE BY SCHEMA ===

SELECT
    owner,
    COUNT(*) AS table_segment_count,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS table_size_mb
FROM
    dba_segments
WHERE
    segment_type IN (
        'TABLE',
        'TABLE PARTITION',
        'TABLE SUBPARTITION'
    )
GROUP BY
    owner
ORDER BY
    SUM(bytes) DESC;

PROMPT
PROMPT === INDEX STORAGE BY SCHEMA ===

SELECT
    owner,
    COUNT(*) AS index_segment_count,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS index_size_mb
FROM
    dba_segments
WHERE
    segment_type IN (
        'INDEX',
        'INDEX PARTITION',
        'INDEX SUBPARTITION'
    )
GROUP BY
    owner
ORDER BY
    SUM(bytes) DESC;

PROMPT
PROMPT === LOB STORAGE BY SCHEMA ===

SELECT
    owner,
    COUNT(*) AS lob_segment_count,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS lob_size_mb,
    ROUND(SUM(bytes) / 1024 / 1024 / 1024, 2) AS lob_size_gb
FROM
    dba_segments
WHERE
    segment_type IN (
        'LOBSEGMENT',
        'LOB PARTITION',
        'LOB SUBPARTITION'
    )
GROUP BY
    owner
ORDER BY
    SUM(bytes) DESC;

-- ============================================================
-- End of Script
-- ============================================================
