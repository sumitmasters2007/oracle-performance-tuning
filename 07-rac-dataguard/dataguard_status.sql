
-- ============================================================
-- File       : dataguard_status.sql
-- Purpose    : Oracle Data Guard health and status report
-- Database   : Oracle 19c
-- ============================================================

SET LINESIZE 260
SET PAGESIZE 100
SET TRIMSPOOL ON
SET VERIFY OFF

COLUMN name FORMAT A25
COLUMN database_role FORMAT A20
COLUMN protection_mode FORMAT A25
COLUMN open_mode FORMAT A20
COLUMN dest_name FORMAT A30
COLUMN destination FORMAT A55
COLUMN status FORMAT A15
COLUMN error FORMAT A55
COLUMN recovery_mode FORMAT A35
COLUMN process FORMAT A15
COLUMN client_process FORMAT A18
COLUMN thread_no FORMAT 999
COLUMN gap_status FORMAT A20

PROMPT
PROMPT ============================================================
PROMPT 1. DATA GUARD DATABASE ROLE AND CONFIGURATION
PROMPT ============================================================

SELECT
    dbid,
    name,
    db_unique_name,
    database_role,
    protection_mode,
    protection_level,
    open_mode,
    switchover_status,
    force_logging,
    log_mode
FROM v$database;

PROMPT
PROMPT ============================================================
PROMPT 2. ARCHIVE DESTINATION STATUS
PROMPT ============================================================

SELECT
    dest_id,
    dest_name,
    status,
    target,
    destination,
    db_unique_name,
    transmit_mode,
    affirm,
    error
FROM v$archive_dest
WHERE status <> 'INACTIVE'
ORDER BY dest_id;

PROMPT
PROMPT ============================================================
PROMPT 3. ARCHIVE DESTINATION RUNTIME STATUS
PROMPT ============================================================

SELECT
    dest_id,
    status,
    type,
    database_mode,
    recovery_mode,
    protection_mode,
    archived_thread#,
    archived_seq#,
    applied_thread#,
    applied_seq#,
    error
FROM v$archive_dest_status
WHERE status <> 'INACTIVE'
ORDER BY dest_id;

PROMPT
PROMPT ============================================================
PROMPT 4. MANAGED RECOVERY AND REDO TRANSPORT PROCESSES
PROMPT ============================================================

SELECT
    process,
    pid,
    status,
    thread# AS thread_no,
    sequence#,
    block#,
    blocks
FROM v$managed_standby
ORDER BY process, thread#;

PROMPT
PROMPT ============================================================
PROMPT 5. ARCHIVE LOG GAP STATUS
PROMPT ============================================================

SELECT
    thread# AS thread_no,
    low_sequence#,
    high_sequence#
FROM v$archive_gap
ORDER BY thread#;

PROMPT
PROMPT ============================================================
PROMPT 6. RECENT ARCHIVE LOG SHIPPING AND APPLY STATUS
PROMPT ============================================================

SELECT
    thread# AS thread_no,
    sequence#,
    dest_id,
    archived,
    applied,
    completion_time,
    registrar
FROM v$archived_log
WHERE completion_time >= SYSDATE - 1
ORDER BY thread#, sequence# DESC, dest_id;

PROMPT
PROMPT ============================================================
PROMPT DATA GUARD STATUS REPORT COMPLETED
PROMPT ============================================================
