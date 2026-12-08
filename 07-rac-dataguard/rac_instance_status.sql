
-- ============================================================
-- File       : rac_instance_status.sql
-- Purpose    : Oracle RAC instance health and status report
-- Database   : Oracle 19c RAC
-- ============================================================

SET LINESIZE 240
SET PAGESIZE 100
SET TRIMSPOOL ON
SET VERIFY OFF

COLUMN instance_name FORMAT A18
COLUMN host_name FORMAT A35
COLUMN status FORMAT A12
COLUMN database_status FORMAT A18
COLUMN version FORMAT A15
COLUMN startup_time FORMAT A22
COLUMN thread_no FORMAT 999

PROMPT
PROMPT ============================================================
PROMPT ORACLE RAC INSTANCE STATUS
PROMPT ============================================================

SELECT
    inst_id,
    instance_name,
    host_name,
    status,
    database_status,
    version,
    thread# AS thread_no,
    startup_time,
    parallel
FROM gv$instance
ORDER BY inst_id;

PROMPT
PROMPT ============================================================
PROMPT ORACLE RAC DATABASE CONFIGURATION
PROMPT ============================================================

SELECT
    dbid,
    name AS database_name,
    db_unique_name,
    database_role,
    open_mode,
    log_mode,
    cdb
FROM v$database;

PROMPT
PROMPT ============================================================
PROMPT RAC INSTANCE COUNT
PROMPT ============================================================

SELECT
    COUNT(*) AS registered_instance_count,
    SUM(CASE WHEN status = 'OPEN' THEN 1 ELSE 0 END)
        AS open_instance_count,
    SUM(CASE WHEN status <> 'OPEN' THEN 1 ELSE 0 END)
        AS non_open_instance_count
FROM gv$instance;

PROMPT
PROMPT ============================================================
PROMPT RAC INSTANCE THREAD STATUS
PROMPT ============================================================

SELECT
    inst_id,
    instance_name,
    thread# AS thread_no,
    status,
    enabled,
    current_group#
FROM gv$thread
ORDER BY inst_id, thread#;

PROMPT
PROMPT ============================================================
PROMPT RAC INSTANCE REPORT COMPLETED
PROMPT ============================================================
