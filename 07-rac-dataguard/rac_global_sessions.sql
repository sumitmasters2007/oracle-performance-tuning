
-- ============================================================
-- File       : rac_global_sessions.sql
-- Purpose    : Monitor sessions across all Oracle RAC instances
-- Database   : Oracle 19c RAC
-- ============================================================

SET LINESIZE 260
SET PAGESIZE 100
SET TRIMSPOOL ON
SET VERIFY OFF

COLUMN username FORMAT A20
COLUMN machine FORMAT A30
COLUMN program FORMAT A35
COLUMN status FORMAT A10
COLUMN event FORMAT A35
COLUMN sql_id FORMAT A15
COLUMN service_name FORMAT A25
COLUMN logon_time FORMAT A22

PROMPT
PROMPT ============================================================
PROMPT RAC GLOBAL SESSION DETAILS
PROMPT ============================================================

SELECT
    s.inst_id,
    s.sid,
    s.serial#,
    s.username,
    s.status,
    s.service_name,
    s.machine,
    s.program,
    s.sql_id,
    s.event,
    s.wait_class,
    s.seconds_in_wait,
    s.logon_time
FROM gv$session s
WHERE s.type = 'USER'
ORDER BY s.inst_id, s.status, s.username, s.sid;

PROMPT
PROMPT ============================================================
PROMPT RAC SESSION DISTRIBUTION BY INSTANCE
PROMPT ============================================================

SELECT
    inst_id,
    status,
    COUNT(*) AS session_count,
    COUNT(DISTINCT username) AS distinct_users
FROM gv$session
WHERE type = 'USER'
GROUP BY inst_id, status
ORDER BY inst_id, status;

PROMPT
PROMPT ============================================================
PROMPT RAC ACTIVE SESSIONS
PROMPT ============================================================

SELECT
    inst_id,
    sid,
    serial#,
    username,
    sql_id,
    event,
    wait_class,
    seconds_in_wait,
    machine,
    program
FROM gv$session
WHERE type = 'USER'
  AND status = 'ACTIVE'
ORDER BY inst_id, seconds_in_wait DESC;

PROMPT
PROMPT ============================================================
PROMPT RAC SESSIONS BY USER
PROMPT ============================================================

SELECT
    inst_id,
    username,
    COUNT(*) AS total_sessions,
    SUM(CASE WHEN status = 'ACTIVE' THEN 1 ELSE 0 END)
        AS active_sessions,
    SUM(CASE WHEN status = 'INACTIVE' THEN 1 ELSE 0 END)
        AS inactive_sessions
FROM gv$session
WHERE type = 'USER'
GROUP BY inst_id, username
ORDER BY total_sessions DESC, inst_id;

PROMPT
PROMPT ============================================================
PROMPT RAC LONG WAITING SESSIONS
PROMPT ============================================================

SELECT
    inst_id,
    sid,
    serial#,
    username,
    sql_id,
    event,
    wait_class,
    seconds_in_wait,
    machine,
    program
FROM gv$session
WHERE type = 'USER'
  AND status = 'ACTIVE'
  AND wait_class <> 'Idle'
  AND seconds_in_wait >= 60
ORDER BY seconds_in_wait DESC;

PROMPT
PROMPT ============================================================
PROMPT RAC GLOBAL SESSION REPORT COMPLETED
PROMPT ============================================================
