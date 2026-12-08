
-- ============================================================
-- Repository : oracle-performance-tuning
-- File       : 05-tablespace-storage/datafile_usage.sql
-- Database   : Oracle Database 19c (On-Premises)
-- Purpose    : Monitor datafile size and autoextend capacity
-- ============================================================

SET LINESIZE 280
SET PAGESIZE 100
SET VERIFY OFF
SET FEEDBACK ON

COLUMN tablespace_name FORMAT A22
COLUMN file_name FORMAT A65
COLUMN autoextensible FORMAT A12
COLUMN allocated_mb FORMAT 999999999.99
COLUMN max_size_mb FORMAT 999999999.99
COLUMN growth_capacity_mb FORMAT 999999999.99
COLUMN increment_mb FORMAT 999999.99

PROMPT
PROMPT ===== ORACLE DATAFILE USAGE AND AUTOEXTEND =====

SELECT
    tablespace_name,
    file_id,
    file_name,
    autoextensible,
    ROUND(bytes / 1024 / 1024, 2) AS allocated_mb,
    ROUND(maxbytes / 1024 / 1024, 2) AS max_size_mb,
    ROUND(
        GREATEST(maxbytes - bytes, 0) / 1024 / 1024,
        2
    ) AS growth_capacity_mb,
    ROUND(increment_by * block_size / 1024 / 1024, 2)
        AS increment_mb
FROM
    dba_data_files
ORDER BY
    tablespace_name,
    file_id;
