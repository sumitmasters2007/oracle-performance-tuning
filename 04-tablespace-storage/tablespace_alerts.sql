
-- ============================================================
-- File Name   : tablespace_alerts.sql
-- Description : Identify tablespaces exceeding usage thresholds
-- Database    : Oracle Database 19c
-- Thresholds  : WARNING 80%, CRITICAL 90%, SEVERE 95%
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET VERIFY OFF

COLUMN tablespace_name FORMAT A25
COLUMN alert_status FORMAT A15

-- Configure thresholds
DEFINE warning_threshold  = 80
DEFINE critical_threshold = 90
DEFINE severe_threshold   = 95

PROMPT
PROMPT === TABLESPACE UTILIZATION ALERTS ===

WITH datafile_space AS (
    SELECT
        tablespace_name,
        SUM(bytes) AS allocated_bytes,
        SUM(
            CASE
                WHEN autoextensible = 'YES'
                THEN GREATEST(maxbytes, bytes)
                ELSE bytes
            END
        ) AS effective_max_bytes
    FROM
        dba_data_files
    GROUP BY
        tablespace_name
),
free_space AS (
    SELECT
        tablespace_name,
        SUM(bytes) AS free_bytes
    FROM
        dba_free_space
    GROUP BY
        tablespace_name
),
usage AS (
    SELECT
        d.tablespace_name,
        d.allocated_bytes,
        d.effective_max_bytes,
        NVL(f.free_bytes, 0) AS free_bytes,
        d.allocated_bytes - NVL(f.free_bytes, 0) AS used_bytes
    FROM
        datafile_space d
    LEFT JOIN
        free_space f
        ON f.tablespace_name = d.tablespace_name
)
SELECT
    tablespace_name,
    ROUND(allocated_bytes / 1024 / 1024, 2) AS allocated_mb,
    ROUND(used_bytes / 1024 / 1024, 2) AS used_mb,
    ROUND(free_bytes / 1024 / 1024, 2) AS free_mb,
    ROUND(
        used_bytes / NULLIF(effective_max_bytes, 0) * 100,
        2
    ) AS used_pct_of_max,
    CASE
        WHEN used_bytes / NULLIF(effective_max_bytes, 0) * 100
             >= &severe_threshold
            THEN 'SEVERE'
        WHEN used_bytes / NULLIF(effective_max_bytes, 0) * 100
             >= &critical_threshold
            THEN 'CRITICAL'
        WHEN used_bytes / NULLIF(effective_max_bytes, 0) * 100
             >= &warning_threshold
            THEN 'WARNING'
        ELSE 'NORMAL'
    END AS alert_status
FROM
    usage
ORDER BY
    used_pct_of_max DESC;

PROMPT
PROMPT === TABLESPACES REQUIRING IMMEDIATE ATTENTION ===

WITH datafile_space AS (
    SELECT
        tablespace_name,
        SUM(bytes) AS allocated_bytes,
        SUM(
            CASE
                WHEN autoextensible = 'YES'
                THEN GREATEST(maxbytes, bytes)
                ELSE bytes
            END
        ) AS effective_max_bytes
    FROM
        dba_data_files
    GROUP BY
        tablespace_name
),
free_space AS (
    SELECT
        tablespace_name,
        SUM(bytes) AS free_bytes
    FROM
        dba_free_space
    GROUP BY
        tablespace_name
)
SELECT
    d.tablespace_name,
    ROUND(
        (d.allocated_bytes - NVL(f.free_bytes, 0))
        / NULLIF(d.effective_max_bytes, 0) * 100,
        2
    ) AS used_pct_of_max,
    ROUND(
        d.effective_max_bytes / 1024 / 1024,
        2
    ) AS effective_max_mb
FROM
    datafile_space d
LEFT JOIN
    free_space f
    ON f.tablespace_name = d.tablespace_name
WHERE
    (d.allocated_bytes - NVL(f.free_bytes, 0))
    / NULLIF(d.effective_max_bytes, 0) * 100 >= &warning_threshold
ORDER BY
    used_pct_of_max DESC;

UNDEFINE warning_threshold
UNDEFINE critical_threshold
UNDEFINE severe_threshold

-- ============================================================
-- End of Script
-- ============================================================
