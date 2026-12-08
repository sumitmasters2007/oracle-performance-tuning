
-- ============================================================
-- Repository : oracle-performance-tuning
-- File       : 02-session-monitoring/session_wait_events.sql
-- Database   : Oracle Database 19c (On-Premises)
-- Purpose    : Monitor current session wait events
-- ============================================================

SET LINESIZE 250
SET PAGESIZE 100
SET VERIFY OFF
SET FEEDBACK ON

COLUMN username FORMAT A20
COLUMN event FORMAT A40
COLUMN wait_class FORMAT A20
COLUMN state FORMAT A15
COLUMN machine FORMAT A25
COLUMN sql_id FORMAT A15

PROMPT
PROMPT ===== ORACLE SESSION WAIT EVENTS =====

SELECT
    s.sid,
    s.serial#,
    s.username,
    s.status,
    s.event,
    s.wait_class,
    s.state,
    s.seconds_in_wait,
    s.sql_id,
    s.machine
FROM
    v$session s
WHERE
    s.type = 'USER'
    AND s.wait_class <> 'Idle'
ORDER BY
    s.seconds_in_wait DESC;
