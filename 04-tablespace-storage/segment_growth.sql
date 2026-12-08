
-- ============================================================
-- File Name   : segment_growth.sql
-- Description : Identify largest database segments
-- Database    : Oracle Database 19c
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET VERIFY OFF

COLUMN owner FORMAT A20
COLUMN segment_name FORMAT A35
COLUMN partition_name FORMAT A25
COLUMN segment_type FORMAT A20
COLUMN tablespace_name FORMAT A25

PROMPT
PROMPT === TOP 50 LARGEST DATABASE SEGMENTS ===

SELECT *
FROM (
    SELECT
        owner,
        segment_name,
        partition_name,
        segment_type,
        tablespace_name,
        ROUND(bytes / 1024 / 1024, 2) AS size_mb,
        ROUND(bytes / 1024 / 1024 / 1024, 2) AS size_gb,
        extents
    FROM
        dba_segments
    ORDER BY
        bytes DESC
)
WHERE ROWNUM <= 50;

PROMPT
PROMPT === SEGMENT SPACE BY OWNER ===

SELECT
    owner,
    segment_type,
    COUNT(*) AS segment_count,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS total_size_mb,
    ROUND(SUM(bytes) / 1024 / 1024 / 1024, 2) AS total_size_gb
FROM
    dba_segments
GROUP BY
    owner,
    segment_type
ORDER BY
    SUM(bytes) DESC;

PROMPT
PROMPT === SEGMENT SPACE BY TABLESPACE ===

SELECT
    tablespace_name,
    segment_type,
    COUNT(*) AS segment_count,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS total_size_mb
FROM
    dba_segments
GROUP BY
    tablespace_name,
    segment_type
ORDER BY
    SUM(bytes) DESC;

PROMPT
PROMPT === LARGEST TABLE SEGMENTS ===

SELECT *
FROM (
    SELECT
        owner,
        segment_name AS table_name,
        tablespace_name,
        ROUND(bytes / 1024 / 1024, 2) AS size_mb
    FROM
        dba_segments
    WHERE
        segment_type IN ('TABLE', 'TABLE PARTITION', 'TABLE SUBPARTITION')
    ORDER BY
        bytes DESC
)
WHERE ROWNUM <= 25;

PROMPT
PROMPT === LARGEST INDEX SEGMENTS ===

SELECT *
FROM (
    SELECT
        owner,
        segment_name AS index_name,
        tablespace_name,
        ROUND(bytes / 1024 / 1024, 2) AS size_mb
    FROM
        dba_segments
    WHERE
        segment_type IN ('INDEX', 'INDEX PARTITION', 'INDEX SUBPARTITION')
    ORDER BY
        bytes DESC
)
WHERE ROWNUM <= 25;

-- ============================================================
-- End of Script
-- ============================================================
