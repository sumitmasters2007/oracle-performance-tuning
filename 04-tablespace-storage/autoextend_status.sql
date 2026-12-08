
-- ============================================================
-- File Name   : autoextend_status.sql
-- Description : Monitor Oracle datafile autoextend settings
-- Database    : Oracle Database 19c
-- ============================================================

SET LINESIZE 240
SET PAGESIZE 100
SET VERIFY OFF

COLUMN tablespace_name FORMAT A25
COLUMN file_name FORMAT A65
COLUMN autoextensible FORMAT A15
COLUMN status FORMAT A15

PROMPT
PROMPT === DATAFILE AUTOEXTEND CONFIGURATION ===

SELECT
    tablespace_name,
    file_id,
    file_name,
    autoextensible,
    ROUND(bytes / 1024 / 1024, 2) AS allocated_mb,
    ROUND(
        CASE
            WHEN autoextensible = 'YES' THEN maxbytes
            ELSE bytes
        END / 1024 / 1024,
        2
    ) AS configured_max_mb,
    ROUND(
        CASE
            WHEN autoextensible = 'YES'
            THEN GREATEST(maxbytes - bytes, 0)
            ELSE 0
        END / 1024 / 1024,
        2
    ) AS growth_capacity_mb,
    ROUND(
        increment_by * (
            SELECT block_size
            FROM dba_tablespaces t
            WHERE t.tablespace_name = d.tablespace_name
        ) / 1024 / 1024,
        2
    ) AS increment_mb
FROM
    dba_data_files d
ORDER BY
    tablespace_name,
    file_id;

PROMPT
PROMPT === DATAFILES WITH AUTOEXTEND DISABLED ===

SELECT
    tablespace_name,
    file_id,
    file_name,
    ROUND(bytes / 1024 / 1024, 2) AS allocated_mb,
    'REVIEW REQUIRED' AS status
FROM
    dba_data_files
WHERE
    autoextensible = 'NO'
ORDER BY
    tablespace_name,
    file_id;

PROMPT
PROMPT === DATAFILES WITH LIMITED GROWTH CAPACITY ===

SELECT
    tablespace_name,
    file_id,
    file_name,
    ROUND(bytes / 1024 / 1024, 2) AS allocated_mb,
    ROUND(maxbytes / 1024 / 1024, 2) AS max_size_mb,
    ROUND(
        GREATEST(maxbytes - bytes, 0) / 1024 / 1024,
        2
    ) AS remaining_growth_mb
FROM
    dba_data_files
WHERE
    autoextensible = 'YES'
    AND maxbytes > 0
    AND maxbytes - bytes <= 1024 * 1024 * 1024
ORDER BY
    maxbytes - bytes;

PROMPT
PROMPT === AUTOEXTEND CONFIGURATION SUMMARY ===

SELECT
    tablespace_name,
    COUNT(*) AS total_datafiles,
    SUM(CASE WHEN autoextensible = 'YES' THEN 1 ELSE 0 END)
        AS autoextend_enabled,
    SUM(CASE WHEN autoextensible = 'NO' THEN 1 ELSE 0 END)
        AS autoextend_disabled,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS allocated_mb
FROM
    dba_data_files
GROUP BY
    tablespace_name
ORDER BY
    tablespace_name;

-- ============================================================
-- End of Script
-- ============================================================
