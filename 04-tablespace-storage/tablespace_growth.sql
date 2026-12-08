
-- ============================================================
-- File Name  : tablespace_growth.sql
-- Purpose    : Analyze historical tablespace usage and growth
-- Database   : Oracle Database 19c
-- Data Source: AWR historical tablespace statistics
-- License    : Oracle Diagnostics Pack required
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET VERIFY OFF

ACCEPT days_back NUMBER DEFAULT 30 -
PROMPT 'Enter number of days to analyze (default 30): '

WITH tablespace_history AS
(
    SELECT
        ts.tsname AS tablespace_name,
        sn.end_interval_time,
        ROUND(
            h.tablespace_size * ts.block_size / 1024 / 1024,
            2
        ) AS allocated_mb,
        ROUND(
            h.tablespace_usedsize * ts.block_size / 1024 / 1024,
            2
        ) AS used_mb,
        ROUND(
            h.tablespace_maxsize * ts.block_size / 1024 / 1024,
            2
        ) AS max_size_mb
    FROM dba_hist_tbspc_space_usage h
    JOIN dba_hist_snapshot sn
      ON sn.snap_id = h.snap_id
     AND sn.dbid = h.dbid
    JOIN dba_hist_tablespace ts
      ON ts.dbid = h.dbid
     AND ts.ts# = h.tablespace_id
    WHERE sn.end_interval_time >=
          SYSDATE - &days_back
),
growth_analysis AS
(
    SELECT
        tablespace_name,
        end_interval_time,
        allocated_mb,
        used_mb,
        max_size_mb,
        LAG(used_mb) OVER
        (
            PARTITION BY tablespace_name
            ORDER BY end_interval_time
        ) AS previous_used_mb
    FROM tablespace_history
)
SELECT
    tablespace_name,
    end_interval_time,
    allocated_mb,
    used_mb,
    max_size_mb,
    ROUND(
        allocated_mb - used_mb,
        2
    ) AS used_space_gap_mb,
    ROUND(
        used_mb - previous_used_mb,
        2
    ) AS growth_since_previous_mb,
    ROUND(
        used_mb / NULLIF(allocated_mb, 0) * 100,
        2
    ) AS used_pct
FROM growth_analysis
ORDER BY
    tablespace_name,
    end_interval_time;

UNDEFINE days_back
