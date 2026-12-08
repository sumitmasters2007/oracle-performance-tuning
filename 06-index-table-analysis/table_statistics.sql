
-- ============================================================
-- File       : table_statistics.sql
-- Purpose    : Detailed Oracle table optimizer statistics
-- Database   : Oracle 19c
-- ============================================================

SET LINESIZE 260
SET PAGESIZE 100
SET TRIMSPOOL ON
SET VERIFY OFF

COLUMN owner FORMAT A20
COLUMN table_name FORMAT A40
COLUMN partition_name FORMAT A30
COLUMN object_type FORMAT A15
COLUMN stale_stats FORMAT A12
COLUMN stattype_locked FORMAT A15
COLUMN last_analyzed FORMAT A22

PROMPT
PROMPT ============================================================
PROMPT TABLE STATISTICS REPORT
PROMPT ============================================================

SELECT
    owner,
    table_name,
    num_rows,
    blocks,
    empty_blocks,
    avg_row_len,
    sample_size,
    last_analyzed,
    stale_stats,
    stattype_locked
FROM dba_tab_statistics
WHERE object_type = 'TABLE'
ORDER BY owner, table_name;

PROMPT
PROMPT ============================================================
PROMPT TABLE PARTITION STATISTICS
PROMPT ============================================================

SELECT
    owner,
    table_name,
    partition_name,
    num_rows,
    blocks,
    avg_row_len,
    sample_size,
    last_analyzed,
    stale_stats
FROM dba_tab_statistics
WHERE object_type = 'PARTITION'
ORDER BY owner, table_name, partition_name;

PROMPT
PROMPT ============================================================
PROMPT TABLE STATISTICS MODIFICATION INFORMATION
PROMPT ============================================================

SELECT
    m.table_owner AS owner,
    m.table_name,
    m.inserts,
    m.updates,
    m.deletes,
    m.timestamp,
    m.truncated,
    m.drop_segments
FROM dba_tab_modifications m
ORDER BY
    m.inserts + m.updates + m.deletes DESC,
    m.table_owner,
    m.table_name;

PROMPT
PROMPT ============================================================
PROMPT TABLE STATISTICS SUMMARY BY OWNER
PROMPT ============================================================

SELECT
    owner,
    COUNT(*) AS table_count,
    SUM(NVL(num_rows, 0)) AS total_estimated_rows,
    SUM(NVL(blocks, 0)) AS total_statistics_blocks,
    SUM(CASE WHEN stale_stats = 'YES' THEN 1 ELSE 0 END)
        AS stale_table_count,
    SUM(CASE WHEN last_analyzed IS NULL THEN 1 ELSE 0 END)
        AS missing_statistics_count
FROM dba_tab_statistics
WHERE object_type = 'TABLE'
GROUP BY owner
ORDER BY table_count DESC, owner;

PROMPT
PROMPT ============================================================
PROMPT TABLE STATISTICS REPORT COMPLETED
PROMPT ============================================================
