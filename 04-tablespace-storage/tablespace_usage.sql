
-- ============================================================
-- Repository : oracle-performance-tuning
-- File       : 05-tablespace-storage/tablespace_usage.sql
-- Database   : Oracle Database 19c (On-Premises)
-- Purpose    : Monitor permanent tablespace utilization
-- ============================================================

SET LINESIZE 250
SET PAGESIZE 100
SET VERIFY OFF
SET FEEDBACK ON

COLUMN tablespace_name FORMAT A25
COLUMN used_mb FORMAT 999999999.99
COLUMN free_mb FORMAT 999999999.99
COLUMN total_mb FORMAT 999999999.99
COLUMN used_pct FORMAT 999.99

PROMPT
PROMPT ===== ORACLE TABLESPACE UTILIZATION =====

WITH tablespace_size AS (
    SELECT
        tablespace_name,
        SUM(bytes) AS total_bytes
    FROM
        dba_data_files
    GROUP BY
        tablespace_name
),
tablespace_free AS (
    SELECT
        tablespace_name,
        SUM(bytes) AS free_bytes
    FROM
        dba_free_space
    GROUP BY
        tablespace_name
)
SELECT
    t.tablespace_name,
    ROUND((t.total_bytes - NVL(f.free_bytes, 0)) / 1024 / 1024, 2) AS used_mb,
    ROUND(NVL(f.free_bytes, 0) / 1024 / 1024, 2) AS free_mb,
    ROUND(t.total_bytes / 1024 / 1024, 2) AS total_mb,
    ROUND(
        (t.total_bytes - NVL(f.free_bytes, 0))
        / NULLIF(t.total_bytes, 0) * 100,
        2
    ) AS used_pct
FROM
    tablespace_size t
    LEFT JOIN tablespace_free f
        ON f.tablespace_name = t.tablespace_name
ORDER BY
    used_pct DESC;
