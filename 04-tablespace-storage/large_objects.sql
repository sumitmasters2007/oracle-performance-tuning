
-- ============================================================
-- File Name   : large_objects.sql
-- Description : Identify large database objects and LOB segments
-- Database    : Oracle Database 19c
-- ============================================================

SET LINESIZE 240
SET PAGESIZE 100
SET VERIFY OFF

COLUMN owner FORMAT A20
COLUMN table_name FORMAT A35
COLUMN column_name FORMAT A30
COLUMN segment_name FORMAT A35
COLUMN tablespace_name FORMAT A25
COLUMN segment_type FORMAT A20

PROMPT
PROMPT === TOP 50 LARGEST DATABASE OBJECTS ===

SELECT *
FROM (
    SELECT
        owner,
        segment_name,
        partition_name,
        segment_type,
        tablespace_name,
        ROUND(bytes / 1024 / 1024, 2) AS size_mb,
        ROUND(bytes / 1024 / 1024 / 1024, 2) AS size_gb
    FROM
        dba_segments
    ORDER BY
        bytes DESC
)
WHERE ROWNUM <= 50;

PROMPT
PROMPT === LARGEST LOB SEGMENTS ===

SELECT *
FROM (
    SELECT
        owner,
        segment_name,
        partition_name,
        tablespace_name,
        ROUND(bytes / 1024 / 1024, 2) AS size_mb,
        ROUND(bytes / 1024 / 1024 / 1024, 2) AS size_gb
    FROM
        dba_segments
    WHERE
        segment_type IN (
            'LOBSEGMENT',
            'LOB PARTITION',
            'LOB SUBPARTITION'
        )
    ORDER BY
        bytes DESC
)
WHERE ROWNUM <= 50;

PROMPT
PROMPT === LOB COLUMN MAPPING ===

SELECT
    l.owner,
    l.table_name,
    l.column_name,
    l.segment_name,
    l.index_name,
    l.tablespace_name,
    l.securefile,
    l.in_row,
    l.compression,
    l.deduplication
FROM
    dba_lobs l
ORDER BY
    l.owner,
    l.table_name,
    l.column_name;

PROMPT
PROMPT === LOB STORAGE SUMMARY BY OWNER ===

SELECT
    owner,
    COUNT(*) AS lob_segment_count,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS total_size_mb,
    ROUND(SUM(bytes) / 1024 / 1024 / 1024, 2) AS total_size_gb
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

PROMPT
PROMPT === LOB INDEX SEGMENTS ===

SELECT *
FROM (
    SELECT
        owner,
        segment_name,
        tablespace_name,
        ROUND(bytes / 1024 / 1024, 2) AS size_mb
    FROM
        dba_segments
    WHERE
        segment_type = 'LOBINDEX'
    ORDER BY
        bytes DESC
)
WHERE ROWNUM <= 50;

-- ============================================================
-- End of Script
-- ============================================================
