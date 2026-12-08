
-- ============================================================
-- File       : stale_statistics.sql
-- Purpose    : Identify stale and missing optimizer statistics
-- Database   : Oracle 19c
-- ============================================================

SET LINESIZE 240
SET PAGESIZE 100
SET TRIMSPOOL ON
SET VERIFY OFF

COLUMN owner FORMAT A20
COLUMN table_name FORMAT A40
COLUMN partition_name FORMAT A30
COLUMN subpartition_name FORMAT A30
COLUMN stale_stats FORMAT A12
COLUMN last_analyzed FORMAT A22
COLUMN stattype_locked FORMAT A15

PROMPT
PROMPT ============================================================
PROMPT TABLES WITH STALE OR MISSING STATISTICS
PROMPT ============================================================

SELECT
    owner,
    table_name,
    num_rows,
    blocks,
    stale_stats,
    last_analyzed,
    stattype_locked
FROM dba_tab_statistics
WHERE object_type = 'TABLE'
  AND (
      stale_stats = 'YES'
      OR last_analyzed IS NULL
  )
ORDER BY
    CASE WHEN stale_stats = 'YES' THEN 1 ELSE 2 END,
    owner,
    table_name;

PROMPT
PROMPT ============================================================
PROMPT PARTITIONS WITH STALE OR MISSING STATISTICS
PROMPT ============================================================

SELECT
    owner,
    table_name,
    partition_name,
    num_rows,
    blocks,
    stale_stats,
    last_analyzed,
    stattype_locked
FROM dba_tab_statistics
WHERE object_type = 'PARTITION'
  AND (
      stale_stats = 'YES'
      OR last_analyzed IS NULL
  )
ORDER BY owner, table_name, partition_name;

PROMPT
PROMPT ============================================================
PROMPT SUBPARTITIONS WITH STALE OR MISSING STATISTICS
PROMPT ============================================================

SELECT
    owner,
    table_name,
    partition_name,
    subpartition_name,
    num_rows,
    blocks,
    stale_stats,
    last_analyzed,
    stattype_locked
FROM dba_tab_statistics
WHERE object_type = 'SUBPARTITION'
  AND (
      stale_stats = 'YES'
      OR last_analyzed IS NULL
  )
ORDER BY owner, table_name, partition_name, subpartition_name;

PROMPT
PROMPT ============================================================
PROMPT STALE STATISTICS SUMMARY BY OWNER
PROMPT ============================================================

SELECT
    owner,
    COUNT(*) AS total_objects,
    SUM(CASE WHEN stale_stats = 'YES' THEN 1 ELSE 0 END)
        AS stale_objects,
    SUM(CASE WHEN last_analyzed IS NULL THEN 1 ELSE 0 END)
        AS missing_statistics
FROM dba_tab_statistics
WHERE object_type = 'TABLE'
GROUP BY owner
HAVING SUM(CASE WHEN stale_stats = 'YES' THEN 1 ELSE 0 END) > 0
    OR SUM(CASE WHEN last_analyzed IS NULL THEN 1 ELSE 0 END) > 0
ORDER BY stale_objects DESC, owner;

PROMPT
PROMPT ============================================================
PROMPT STALE STATISTICS REPORT COMPLETED
PROMPT ============================================================
