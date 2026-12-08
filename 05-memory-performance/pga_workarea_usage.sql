
-- ============================================================
-- File Name    : pga_workarea_usage.sql
-- Purpose      : Monitor Oracle PGA workarea memory usage
-- Database     : Oracle 19c
-- Description  : Identifies active workareas, memory usage,
--                execution modes, and temporary space usage.
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET VERIFY OFF

COLUMN operation_type FORMAT A18
COLUMN policy FORMAT A10
COLUMN sid FORMAT 999999
COLUMN sql_id FORMAT A15
COLUMN username FORMAT A20
COLUMN tablespace FORMAT A20
COLUMN actual_mem_mb FORMAT 999,999,990.00
COLUMN max_mem_mb FORMAT 999,999,990.00
COLUMN tempseg_mb FORMAT 999,999,990.00

PROMPT
PROMPT ============================================================
PROMPT ACTIVE PGA WORKAREA OPERATIONS
PROMPT ============================================================

SELECT
    w.sid,
    s.serial#,
    s.username,
    s.sql_id,
    w.operation_type,
    w.policy,
    ROUND(w.actual_mem_used / 1024 / 1024, 2) AS actual_mem_mb,
    ROUND(w.max_mem_used / 1024 / 1024, 2) AS max_mem_mb,
    ROUND(w.tempseg_size / 1024 / 1024, 2) AS tempseg_mb,
    w.number_passes,
    w.tablespace
FROM v$sql_workarea_active w
LEFT JOIN v$session s
    ON s.sid = w.sid
ORDER BY w.tempseg_size DESC NULLS LAST,
         w.actual_mem_used DESC;

PROMPT
PROMPT ============================================================
PROMPT WORKAREA EXECUTION STATISTICS
PROMPT ============================================================

SELECT
    operation_type,
    policy,
    COUNT(*) AS workarea_count,
    SUM(optimal_executions) AS optimal_executions,
    SUM(onepass_executions) AS onepass_executions,
    SUM(multipasses_executions) AS multipasses_executions,
    ROUND(SUM(max_tempseg_size) / 1024 / 1024, 2)
        AS max_tempseg_mb
FROM v$sql_workarea
GROUP BY operation_type, policy
ORDER BY operation_type, policy;

PROMPT
PROMPT ============================================================
PROMPT PGA WORKAREA GLOBAL STATISTICS
PROMPT ============================================================

SELECT
    name,
    value
FROM v$sysstat
WHERE name IN (
    'workarea executions - optimal',
    'workarea executions - onepass',
    'workarea executions - multipass'
)
ORDER BY name;

PROMPT
PROMPT ============================================================
PROMPT END OF PGA WORKAREA REPORT
PROMPT ============================================================

SET VERIFY ON
