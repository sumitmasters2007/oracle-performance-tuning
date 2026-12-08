
-- ============================================================
-- File Name   : tempfile_autoextend_status.sql
-- Description : Monitor temporary datafile autoextend settings
-- Database    : Oracle Database 19c
-- ============================================================

SET LINESIZE 240
SET PAGESIZE 100
SET VERIFY OFF

COLUMN tablespace_name FORMAT A25
COLUMN file_name FORMAT A65
COLUMN autoextensible FORMAT A15
COLUMN status FORMAT A20

PROMPT
PROMPT === TEMPFILE AUTOEXTEND CONFIGURATION ===

SELECT
    f.tablespace_name,
    f.file_id,
    f.file_name,
    f.autoextensible,
    ROUND(f.bytes / 1024 / 1024, 2) AS allocated_mb,
    ROUND(
        CASE
            WHEN f.autoextensible = 'YES' THEN f.maxbytes
            ELSE f.bytes
        END / 1024 / 1024,
        2
    ) AS configured_max_mb,
    ROUND(
        CASE
            WHEN f.autoextensible = 'YES'
            THEN GREATEST(f.maxbytes - f.bytes, 0)
            ELSE 0
        END / 1024 / 1024,
        2
    ) AS growth_capacity_mb,
    ROUND(
        f.increment_by * t.block_size / 1024 / 1024,
        2
    ) AS increment_mb
FROM
    dba_temp_files f
JOIN
    dba_tablespaces t
    ON t.tablespace_name = f.tablespace_name
ORDER BY
    f.tablespace_name,
    f.file_id;

PROMPT
PROMPT === TEMPFILES WITH AUTOEXTEND DISABLED ===

SELECT
    tablespace_name,
    file_id,
    file_name,
    ROUND(bytes / 1024 / 1024, 2) AS allocated_mb,
    'REVIEW REQUIRED' AS status
FROM
    dba_temp_files
WHERE
    autoextensible = 'NO'
ORDER BY
    tablespace_name,
    file_id;

PROMPT
PROMPT === TEMPFILES WITH LIMITED GROWTH CAPACITY ===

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
    dba_temp_files
WHERE
    autoextensible = 'YES'
    AND maxbytes > 0
    AND maxbytes - bytes <= 1024 * 1024 * 1024
ORDER BY
    maxbytes - bytes;

PROMPT
PROMPT === TEMPFILE AUTOEXTEND SUMMARY ===

SELECT
    tablespace_name,
    COUNT(*) AS total_tempfiles,
    SUM(
        CASE WHEN autoextensible = 'YES' THEN 1 ELSE 0 END
    ) AS autoextend_enabled,
    SUM(
        CASE WHEN autoextensible = 'NO' THEN 1 ELSE 0 END
    ) AS autoextend_disabled,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS allocated_mb
FROM
    dba_temp_files
GROUP BY
    tablespace_name
ORDER BY
    tablespace_name;

-- ============================================================
-- End of Script
-- ============================================================
