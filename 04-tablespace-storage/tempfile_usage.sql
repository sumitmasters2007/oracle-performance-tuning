
-- ============================================================
-- File Name   : tempfile_usage.sql
-- Description : Monitor Oracle temporary tablespace usage
-- Database    : Oracle Database 19c
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET VERIFY OFF

COLUMN tablespace_name FORMAT A25
COLUMN tempfile_name FORMAT A65
COLUMN autoextensible FORMAT A15

SELECT
    d.tablespace_name,
    d.file_id,
    d.file_name AS tempfile_name,
    d.autoextensible,
    ROUND(d.bytes / 1024 / 1024, 2) AS allocated_mb,
    ROUND(NVL(h.bytes_used, 0) / 1024 / 1024, 2) AS used_mb,
    ROUND(NVL(h.bytes_free, 0) / 1024 / 1024, 2) AS free_mb,
    ROUND(
        NVL(h.bytes_used, 0) /
        NULLIF(NVL(h.bytes_used, 0) + NVL(h.bytes_free, 0), 0) * 100,
        2
    ) AS used_pct,
    ROUND(
        CASE
            WHEN d.autoextensible = 'YES'
            THEN GREATEST(d.maxbytes - d.bytes, 0)
            ELSE 0
        END / 1024 / 1024,
        2
    ) AS growth_capacity_mb
FROM
    dba_temp_files d
LEFT JOIN
    v$temp_space_header h
    ON h.tablespace_name = d.tablespace_name
   AND h.file_id = d.file_id
ORDER BY
    d.tablespace_name,
    d.file_id;

-- ============================================================
-- End of Script
-- ============================================================
