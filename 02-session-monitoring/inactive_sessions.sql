
-- ============================================================
-- Repository : oracle-performance-tuning
-- File       : 02-session-monitoring/inactive_sessions.sql
-- Database   : Oracle Database 19c (On-Premises)
-- Purpose    : Identify inactive Oracle user sessions
-- ============================================================

SET LINESIZE 250
SET PAGESIZE 100
SET VERIFY OFF
SET FEEDBACK ON

COLUMN username FORMAT A20
COLUMN machine FORMAT A25
COLUMN program FORMAT A35
COLUMN status FORMAT A10
COLUMN logon_time FORMAT A20

PROMPT
PROMPT ===== INACTIVE ORACLE USER SESSIONS =====

SELECT
    s.sid,
    s.serial#,
    s.username,
    s.status,
    s.machine,
    s.program,
    s.module,
    s.last_call_et AS inactive_seconds,
    ROUND(s.last_call_et / 60, 2) AS inactive_minutes,
    ROUND(s.last_call_et / 3600, 2) AS inactive_hours,
    TO_CHAR(s.logon_time, 'YYYY-MM-DD HH24:MI:SS') AS logon_time
FROM
    v$session s
WHERE
    s.type = 'USER'
    AND s.status = 'INACTIVE'
ORDER BY
    s.last_call_et DESC;
