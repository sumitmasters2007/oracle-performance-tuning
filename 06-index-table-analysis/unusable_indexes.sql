
-- ============================================================
-- File       : unusable_indexes.sql
-- Purpose    : Identify unusable indexes and index partitions
-- Database   : Oracle 19c
-- ============================================================

SET LINESIZE 240
SET PAGESIZE 100
SET TRIMSPOOL ON
SET VERIFY OFF

COLUMN owner FORMAT A20
COLUMN index_name FORMAT A40
COLUMN table_name FORMAT A35
COLUMN index_type FORMAT A25
COLUMN status FORMAT A15
COLUMN partition_name FORMAT A35
COLUMN tablespace_name FORMAT A25

PROMPT
PROMPT ============================================================
PROMPT UNUSABLE NON-PARTITIONED INDEXES
PROMPT ============================================================

SELECT
    owner,
    index_name,
    table_name,
    index_type,
    status,
    tablespace_name
FROM dba_indexes
WHERE status = 'UNUSABLE'
ORDER BY owner, table_name, index_name;

PROMPT
PROMPT ============================================================
PROMPT UNUSABLE INDEX PARTITIONS
PROMPT ============================================================

SELECT
    index_owner AS owner,
    index_name,
    partition_name,
    status,
    tablespace_name
FROM dba_ind_partitions
WHERE status = 'UNUSABLE'
ORDER BY index_owner, index_name, partition_position;

PROMPT
PROMPT ============================================================
PROMPT UNUSABLE INDEX SUBPARTITIONS
PROMPT ============================================================

SELECT
    index_owner AS owner,
    index_name,
    partition_name,
    subpartition_name,
    status,
    tablespace_name
FROM dba_ind_subpartitions
WHERE status = 'UNUSABLE'
ORDER BY index_owner, index_name, partition_name, subpartition_name;

PROMPT
PROMPT ============================================================
PROMPT UNUSABLE INDEX SUMMARY
PROMPT ============================================================

SELECT
    'NON-PARTITIONED INDEX' AS object_type,
    COUNT(*) AS unusable_count
FROM dba_indexes
WHERE status = 'UNUSABLE'

UNION ALL

SELECT
    'INDEX PARTITION',
    COUNT(*)
FROM dba_ind_partitions
WHERE status = 'UNUSABLE'

UNION ALL

SELECT
    'INDEX SUBPARTITION',
    COUNT(*)
FROM dba_ind_subpartitions
WHERE status = 'UNUSABLE';

PROMPT
PROMPT ============================================================
PROMPT UNUSABLE INDEX REPORT COMPLETED
PROMPT ============================================================
