
-- ============================================================
-- File       : performance_report.sql
-- Purpose    : Consolidated Oracle database performance report
-- Database   : Oracle 19c
-- Platform   : On-premises Oracle Database
-- ============================================================

SET LINESIZE 240
SET PAGESIZE 100
SET TRIMSPOOL ON
SET VERIFY OFF
SET FEEDBACK ON

COLUMN username FORMAT A20
COLUMN sql_id FORMAT A15
COLUMN event FORMAT A40
COLUMN wait_class FORMAT A20
COLUMN machine FORMAT A30
COLUMN program FORMAT A35
COLUMN tablespace_name FORMAT A25
COLUMN component FORMAT A30
COLUMN metric_name FORMAT A35

PROMPT
PROMPT ============================================================
PROMPT 1. DATABASE INSTANCE SUMMARY
PROMPT ============================================================

SELECT
    d.name AS database_name,
    d.db_unique_name,
    d.open_mode,
    d.database_role,
    i.instance_name,
    i.host_name,
    i.status AS instance_status,
    i.startup_time,
    ROUND((SYSDATE - i.startup_time) * 24, 2) AS uptime_hours
FROM v$database d
CROSS JOIN v$instance i;

PROMPT
PROMPT ============================================================
PROMPT 2. SESSION LOAD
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
PROMPT 3. ACTIVE USER SESSIONS
PROMPT ============================================================

SELECT
    sid,
    serial#,
    username,
    sql_id,
    event,
    wait_class,
    seconds_in_wait,
    machine,
    program
FROM v$session
WHERE type = 'USER'
  AND status = 'ACTIVE'
ORDER BY seconds_in_wait DESC;

PROMPT
PROMPT ============================================================
PROMPT 4. TOP SQL BY ELAPSED TIME
PROMPT ============================================================

SELECT *
FROM (
    SELECT
        sql_id,
        executions,
        ROUND(elapsed_time / 1000000, 2) AS elapsed_seconds,
        ROUND(cpu_time / 1000000, 2) AS cpu_seconds,
        buffer_gets,
        disk_reads,
        rows_processed
    FROM v$sqlstats
    WHERE executions > 0
    ORDER BY elapsed_time DESC
)
WHERE ROWNUM <= 20;

PROMPT
PROMPT ============================================================
PROMPT 5. TOP SQL BY CPU TIME
PROMPT ============================================================

SELECT *
FROM (
    SELECT
        sql_id,
        executions,
        ROUND(cpu_time / 1000000, 2) AS cpu_seconds,
        ROUND(elapsed_time / 1000000, 2) AS elapsed_seconds,
        buffer_gets,
        disk_reads
    FROM v$sqlstats
    WHERE executions > 0
    ORDER BY cpu_time DESC
)
WHERE ROWNUM <= 20;

PROMPT
PROMPT ============================================================
PROMPT 6. TOP SQL BY LOGICAL READS
PROMPT ============================================================

SELECT *
FROM (
    SELECT
        sql_id,
        executions,
        buffer_gets,
        ROUND(buffer_gets / NULLIF(executions, 0), 2)
            AS avg_buffer_gets,
        disk_reads,
        ROUND(elapsed_time / 1000000, 2) AS elapsed_seconds
    FROM v$sqlstats
    WHERE executions > 0
    ORDER BY buffer_gets DESC
)
WHERE ROWNUM <= 20;

PROMPT
PROMPT ============================================================
PROMPT 7. TOP SQL BY PHYSICAL READS
PROMPT ============================================================

SELECT *
FROM (
    SELECT
        sql_id,
        executions,
        disk_reads,
        ROUND(disk_reads / NULLIF(executions, 0), 2)
            AS avg_disk_reads,
        buffer_gets,
        ROUND(elapsed_time / 1000000, 2) AS elapsed_seconds
    FROM v$sqlstats
    WHERE executions > 0
    ORDER BY disk_reads DESC
)
WHERE ROWNUM <= 20;

PROMPT
PROMPT ============================================================
PROMPT 8. TOP NON-IDLE SYSTEM WAIT EVENTS
PROMPT ============================================================

SELECT *
FROM (
    SELECT
        event,
        wait_class,
        total_waits,
        ROUND(time_waited_micro / 1000000, 2)
            AS wait_seconds,
        ROUND(
            time_waited_micro /
            NULLIF(total_waits, 0) / 1000, 2
        ) AS avg_wait_ms
    FROM v$system_event
    WHERE wait_class <> 'Idle'
    ORDER BY time_waited_micro DESC
)
WHERE ROWNUM <= 20;

PROMPT
PROMPT ============================================================
PROMPT 9. SYSTEM STATISTICS
PROMPT ============================================================

SELECT
    name,
    value
FROM v$sysstat
WHERE name IN (
    'user commits',
    'user rollbacks',
    'execute count',
    'parse count (total)',
    'parse count (hard)',
    'physical reads',
    'physical writes',
    'session logical reads',
    'consistent gets',
    'db block gets',
    'redo size'
)
ORDER BY name;

PROMPT
PROMPT ============================================================
PROMPT 10. SGA MEMORY SUMMARY
PROMPT ============================================================

SELECT
    name,
    ROUND(value / 1024 / 1024, 2) AS size_mb
FROM v$sga
ORDER BY name;

PROMPT
PROMPT ============================================================
PROMPT 11. PGA MEMORY SUMMARY
PROMPT ============================================================

SELECT
    name,
    CASE
        WHEN name IN (
            'total PGA allocated',
            'maximum PGA allocated',
            'total PGA inuse',
            'total freeable PGA memory'
        )
        THEN ROUND(value / 1024 / 1024, 2)
        ELSE value
    END AS value_or_mb
FROM v$pgastat
WHERE name IN (
    'total PGA allocated',
    'maximum PGA allocated',
    'total PGA inuse',
    'total freeable PGA memory',
    'over allocation count',
    'cache hit percentage'
)
ORDER BY name;

PROMPT
PROMPT ============================================================
PROMPT 12. SGA COMPONENT ALLOCATION
PROMPT ============================================================

SELECT
    component,
    ROUND(current_size / 1024 / 1024, 2) AS current_mb,
    ROUND(min_size / 1024 / 1024, 2) AS min_mb,
    ROUND(max_size / 1024 / 1024, 2) AS max_mb,
    oper_count,
    last_oper_type,
    last_oper_time
FROM v$sga_dynamic_components
ORDER BY current_size DESC;

PROMPT
PROMPT ============================================================
PROMPT 13. TABLESPACE CAPACITY
PROMPT ============================================================

SELECT
    tablespace_name,
    ROUND(used_space * block_size / 1024 / 1024, 2)
        AS used_mb,
    ROUND(tablespace_size * block_size / 1024 / 1024, 2)
        AS max_size_mb,
    ROUND(used_percent, 2) AS used_percent
FROM dba_tablespace_usage_metrics
ORDER BY used_percent DESC;

PROMPT
PROMPT ============================================================
PROMPT 14. TEMPORARY TABLESPACE CAPACITY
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
PROMPT 15. RECOVERY AREA USAGE
PROMPT ============================================================

SELECT
    name,
    ROUND(space_limit / 1024 / 1024, 2) AS limit_mb,
    ROUND(space_used / 1024 / 1024, 2) AS used_mb,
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
PROMPT 16. INVALID DATABASE OBJECTS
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
PROMPT 17. BLOCKING SESSIONS
PROMPT ============================================================

SELECT
    sid,
    serial#,
    username,
    blocking_session,
    blocking_instance,
    event,
    seconds_in_wait,
    sql_id
FROM v$session
WHERE blocking_session IS NOT NULL
ORDER BY seconds_in_wait DESC;

PROMPT
PROMPT ============================================================
PROMPT PERFORMANCE REPORT COMPLETED
PROMPT ============================================================

SET VERIFY ON
