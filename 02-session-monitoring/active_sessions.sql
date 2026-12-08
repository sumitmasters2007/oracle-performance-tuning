
-- ============================================================
-- Repository : oracle-performance-tuning
-- File       : 02-session-monitoring/active_sessions.sql
-- Database   : Oracle Database 19c (On-Premises)
-- Purpose    : Monitor active Oracle user sessions
-- Author     : Database Performance Tuning Toolkit
-- ============================================================

SET LINESIZE 250
SET PAGESIZE 100
SET VERIFY OFF
SET FEEDBACK ON

COLUMN username FORMAT A20
COLUMN machine FORMAT A25
COLUMN program FORMAT A35
COLUMN event FORMAT A35
COLUMN wait_class FORMAT A15
COLUMN sql_id FORMAT A15
COLUMN status FORMAT A10

PROMPT
PROMPT ===== ACTIVE ORACLE USER SESSIONS =====

SELECT
    s.sid,
    s.serial#,
    s.username,
    s.status,
    s.machine,
    s.program,
    s.sql_id,
    s.event,
    s.wait_class,
    s.seconds_in_wait,
    TO_CHAR(s.logon_time, 'YYYY-MM-DD HH24:MI:SS') AS logon_time,
    ROUND(s.last_call_et / 60, 2) AS last_call_minutes
FROM
    v$session s
WHERE
    s.type = 'USER'
    AND s.status = 'ACTIVE'
ORDER BY
    s.last_call_et DESC;
