
-- ============================================================
-- File       : awr_snapshot_info.sql
-- Purpose    : Report Oracle AWR snapshot history and settings
-- Database   : Oracle 19c
-- ============================================================

SET LINESIZE 240
SET PAGESIZE 100
SET TRIMSPOOL ON
SET VERIFY OFF

COLUMN db_name FORMAT A15
COLUMN instance_name FORMAT A18
COLUMN host_name FORMAT A30
COLUMN startup_time FORMAT A22
COLUMN snap_time FORMAT A22
COLUMN end_snap_time FORMAT A22
COLUMN retention FORMAT A20
COLUMN interval FORMAT A20

PROMPT
PROMPT ============================================================
PROMPT 1. DATABASE AND INSTANCE INFORMATION
PROMPT ============================================================

SELECT
    d.dbid,
    d.name AS db_name,
    i.instance_number,
    i.instance_name,
    i.host_name,
    i.startup_time,
    i.version
FROM v$database d
CROSS JOIN v$instance i;

PROMPT
PROMPT ============================================================
PROMPT 2. AWR SNAPSHOT CONFIGURATION
PROMPT ============================================================

SELECT
    snap_interval,
    retention,
    topnsql
FROM dba_hist_wr_control;

PROMPT
PROMPT ============================================================
PROMPT 3. RECENT AWR SNAPSHOTS
PROMPT ============================================================

SELECT
    snap_id,
    dbid,
    instance_number,
    startup_time,
    begin_interval_time AS snap_time,
    end_interval_time AS end_snap_time,
    flush_elapsed,
    snap_level
FROM dba_hist_snapshot
WHERE begin_interval_time >= SYSDATE - 7
ORDER BY snap_id DESC, instance_number;

PROMPT
PROMPT ============================================================
PROMPT 4. SNAPSHOT COUNT BY INSTANCE
PROMPT ============================================================

SELECT
    instance_number,
    COUNT(*) AS snapshot_count,
    MIN(snap_id) AS first_snap_id,
    MAX(snap_id) AS latest_snap_id,
    MIN(begin_interval_time) AS oldest_snapshot,
    MAX(end_interval_time) AS newest_snapshot
FROM dba_hist_snapshot
WHERE begin_interval_time >= SYSDATE - 7
GROUP BY instance_number
ORDER BY instance_number;

PROMPT
PROMPT ============================================================
PROMPT 5. SNAPSHOT INTERVAL ANALYSIS
PROMPT ============================================================

SELECT
    instance_number,
    snap_id,
    begin_interval_time,
    end_interval_time,
    ROUND(
        (CAST(end_interval_time AS DATE) -
         CAST(begin_interval_time AS DATE)) * 1440,
        2
    ) AS interval_minutes
FROM dba_hist_snapshot
WHERE begin_interval_time >= SYSDATE - 7
ORDER BY instance_number, snap_id DESC;

PROMPT
PROMPT ============================================================
PROMPT AWR SNAPSHOT REPORT COMPLETED
PROMPT ============================================================
