
-- ============================================================
-- Repository : oracle-performance-tuning
-- File       : 02-session-monitoring/long_running_sessions.sql
-- Database   : Oracle Database 19c (On-Premises)
-- Purpose    : Monitor long-running database operations
-- ============================================================

SET LINESIZE 250
SET PAGESIZE 100
SET VERIFY OFF
SET FEEDBACK ON

COLUMN username FORMAT A20
COLUMN opname FORMAT A35
COLUMN target FORMAT A25
COLUMN units FORMAT A15
COLUMN elapsed_minutes FORMAT 999999.99
COLUMN remaining_minutes FORMAT 999999.99

PROMPT
PROMPT ===== LONG RUNNING ORACLE OPERATIONS =====

SELECT
    s.sid,
    s.serial#,
    s.username,
    l.opname,
    l.target,
    l.sofar,
    l.totalwork,
    l.units,
    ROUND(l.elapsed_seconds / 60, 2) AS elapsed_minutes,
    ROUND(l.time_remaining / 60, 2) AS remaining_minutes,
    ROUND(
        CASE
            WHEN l.totalwork > 0
            THEN (l.sofar / l.totalwork) * 100
            ELSE 0
        END,
        2
    ) AS percent_complete,
    l.start_time,
    s.sql_id
FROM
    v$session_longops l
    JOIN v$session s
        ON s.sid = l.sid
       AND s.serial# = l.serial#
WHERE
    l.totalwork > 0
    AND l.sofar < l.totalwork
ORDER BY
    l.elapsed_seconds DESC;
