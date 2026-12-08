
-- ============================================================
-- File       : health_check.sql
-- Purpose    : Consolidated Oracle database health check
-- Database   : Oracle 19c
-- Platform   : On-premises Oracle Database
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET TRIMSPOOL ON
SET VERIFY OFF
SET FEEDBACK ON

COLUMN database_name FORMAT A15
COLUMN instance_name FORMAT A15
COLUMN host_name FORMAT A30
COLUMN status FORMAT A12
COLUMN open_mode FORMAT A20
COLUMN name FORMAT A35
COLUMN tablespace_name FORMAT A25
COLUMN owner FORMAT A20
COLUMN object_name FORMAT A35
COLUMN event FORMAT A40
COLUMN message_text FORMAT A100

PROMPT
PROMPT ============================================================
PROMPT 1. DATABASE AND INSTANCE STATUS
PROMPT ============================================================

SELECT
    d.name AS database_name,
    d.open_mode,
    d.database_role,
    d.log_mode,
    i.instance_name,
    i.host_name,
    i.status AS instance_status,
    i.startup_time,
    ROUND((SYSDATE - i.startup_time) * 24, 2) AS uptime_hours
FROM v$database d
CROSS JOIN v$instance i;

PROMPT
PROMPT ============================================================
PROMPT 2. DATABASE CONFIGURATION
PROMPT ============================================================

SELECT
    name,
    db_unique_name,
    cdb,
    force_logging,
    flashback_on
FROM v$database;

PROMPT
PROMPT ============================================================
PROMPT 3. SESSION SUMMARY
PROMPT ============================================================

SELECT
    status,
    COUNT(*) AS session_count
FROM v$session
WHERE type = 'USER'
GROUP BY status
ORDER BY status;

PROMPT
PROMPT ============================================================
PROMPT 4. ACTIVE USER SESSIONS
PROMPT ============================================================

SELECT
    sid,
    serial#,
    username,
    status,
    machine,
    program,
    sql_id,
    event,
    wait_class,
    logon_time
FROM v$session
WHERE type = 'USER'
  AND status = 'ACTIVE'
ORDER BY logon_time;

PROMPT
PROMPT ============================================================
PROMPT 5. BLOCKING SESSIONS
PROMPT ============================================================

SELECT
    sid,
    serial#,
    username,
    blocking_session,
    blocking_instance,
    event,
    seconds_in_wait,
    sql_id,
    machine
FROM v$session
WHERE blocking_session IS NOT NULL
ORDER BY seconds_in_wait DESC;

PROMPT
PROMPT ============================================================
PROMPT 6. TABLESPACE CAPACITY
PROMPT ============================================================

SELECT
    m.tablespace_name,
    ROUND(m.used_space * t.block_size / 1024 / 1024, 2)
        AS used_mb,
    ROUND(m.tablespace_size * t.block_size / 1024 / 1024, 2)
        AS max_size_mb,
    ROUND(
        m.used_percent, 2
    ) AS used_percent
FROM dba_tablespace_usage_metrics m
JOIN dba_tablespaces t
    ON t.tablespace_name = m.tablespace_name
ORDER BY m.used_percent DESC;

PROMPT
PROMPT ============================================================
PROMPT 7. DATAFILE AUTOEXTEND STATUS
PROMPT ============================================================

SELECT
    tablespace_name,
    COUNT(*) AS total_datafiles,
    SUM(CASE WHEN autoextensible = 'YES' THEN 1 ELSE 0 END)
        AS autoextend_files,
    SUM(CASE WHEN autoextensible = 'NO' THEN 1 ELSE 0 END)
        AS fixed_size_files,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS allocated_mb
FROM dba_data_files
GROUP BY tablespace_name
ORDER BY tablespace_name;

PROMPT
PROMPT ============================================================
PROMPT 8. INVALID DATABASE OBJECTS
PROMPT ============================================================

SELECT
    owner,
    object_type,
    COUNT(*) AS invalid_count
FROM dba_objects
WHERE status = 'INVALID'
GROUP BY owner, object_type
ORDER BY invalid_count DESC;

PROMPT
PROMPT ============================================================
PROMPT 9. UNUSABLE INDEXES
PROMPT ============================================================

SELECT
    owner,
    index_name,
    table_name,
    status
FROM dba_indexes
WHERE status = 'UNUSABLE'
ORDER BY owner, index_name;

PROMPT
PROMPT ============================================================
PROMPT 10. TEMPORARY TABLESPACE USAGE
PROMPT ============================================================

SELECT
    tablespace_name,
    ROUND(tablespace_size * block_size / 1024 / 1024, 2)
        AS total_mb,
    ROUND(allocated_space * block_size / 1024 / 1024, 2)
        AS allocated_mb,
    ROUND(free_space * block_size / 1024 / 1024, 2)
        AS free_mb
FROM dba_temp_free_space
ORDER BY tablespace_name;

PROMPT
PROMPT ============================================================
PROMPT 11. UNDO TABLESPACE STATUS
PROMPT ============================================================

SELECT
    tablespace_name,
    status,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS datafile_size_mb
FROM dba_data_files
WHERE tablespace_name IN (
    SELECT value
    FROM v$parameter
    WHERE name = 'undo_tablespace'
)
GROUP BY tablespace_name, status;

PROMPT
PROMPT ============================================================
PROMPT 12. DATABASE WAIT EVENTS
PROMPT ============================================================

SELECT *
FROM (
    SELECT
        event,
        wait_class,
        total_waits,
        ROUND(time_waited_micro / 1000000, 2)
            AS wait_time_seconds
    FROM v$system_event
    WHERE wait_class <> 'Idle'
    ORDER BY time_waited_micro DESC
)
WHERE ROWNUM <= 15;

PROMPT
PROMPT ============================================================
PROMPT 13. RECENT ALERT LOG ERRORS
PROMPT ============================================================

SELECT
    originating_timestamp,
    message_text
FROM v$diag_alert_ext
WHERE originating_timestamp >= SYSTIMESTAMP - INTERVAL '24' HOUR
  AND (
      message_text LIKE '%ORA-%'
      OR message_text LIKE '%Error%'
      OR message_text LIKE '%WARNING%'
  )
ORDER BY originating_timestamp DESC
FETCH FIRST 30 ROWS ONLY;

PROMPT
PROMPT ============================================================
PROMPT 14. DATABASE RECOVERY AREA USAGE
PROMPT ============================================================

SELECT
    name,
    ROUND(space_limit / 1024 / 1024, 2) AS space_limit_mb,
    ROUND(space_used / 1024 / 1024, 2) AS space_used_mb,
    ROUND(space_reclaimable / 1024 / 1024, 2)
        AS reclaimable_mb,
    ROUND(
        CASE
            WHEN space_limit > 0
            THEN space_used / space_limit * 100
            ELSE 0
        END, 2
    ) AS used_percent
FROM v$recovery_file_dest;

PROMPT
PROMPT ============================================================
PROMPT DATABASE HEALTH CHECK COMPLETED
PROMPT ============================================================

SET VERIFY ON
