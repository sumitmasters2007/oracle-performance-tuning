
-- ============================================================
-- Repository : oracle-performance-tuning
-- File       : 02-session-monitoring/blocking_sessions.sql
-- Database   : Oracle Database 19c (On-Premises)
-- Purpose    : Identify blocking and waiting sessions
-- ============================================================

SET LINESIZE 250
SET PAGESIZE 100
SET VERIFY OFF
SET FEEDBACK ON

COLUMN username FORMAT A20
COLUMN machine FORMAT A25
COLUMN event FORMAT A35
COLUMN wait_class FORMAT A15
COLUMN sql_id FORMAT A15

PROMPT
PROMPT ===== ORACLE BLOCKING SESSIONS =====

SELECT
    w.sid AS waiting_sid,
    w.serial# AS waiting_serial,
    w.username AS waiting_user,
    w.blocking_session AS blocking_sid,
    b.serial# AS blocking_serial,
    b.username AS blocking_user,
    w.event,
    w.wait_class,
    w.seconds_in_wait,
    w.sql_id AS waiting_sql_id,
    b.sql_id AS blocking_sql_id,
    w.machine AS waiting_machine,
    b.machine AS blocking_machine
FROM
    v$session w
    LEFT JOIN v$session b
        ON b.sid = w.blocking_session
WHERE
    w.blocking_session IS NOT NULL
ORDER BY
    w.seconds_in_wait DESC;
