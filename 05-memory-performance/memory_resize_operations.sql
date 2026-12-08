
-- ============================================================
-- File Name    : memory_resize_operations.sql
-- Purpose      : Monitor Oracle dynamic memory resize activity
-- Database     : Oracle 19c
-- Description  : Reports recent SGA component resize operations
--                and current memory component configuration.
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET VERIFY OFF

COLUMN component FORMAT A30
COLUMN oper_type FORMAT A12
COLUMN oper_mode FORMAT A12
COLUMN parameter FORMAT A25
COLUMN status FORMAT A12
COLUMN start_time FORMAT A20
COLUMN end_time FORMAT A20

PROMPT
PROMPT ============================================================
PROMPT RECENT SGA RESIZE OPERATIONS
PROMPT ============================================================

SELECT
    component,
    oper_type,
    oper_mode,
    parameter,
    ROUND(initial_size / 1024 / 1024, 2) AS initial_mb,
    ROUND(target_size / 1024 / 1024, 2) AS target_mb,
    ROUND(final_size / 1024 / 1024, 2) AS final_mb,
    status,
    start_time,
    end_time
FROM v$memory_resize_ops
ORDER BY start_time DESC;

PROMPT
PROMPT ============================================================
PROMPT CURRENT SGA MEMORY COMPONENTS
PROMPT ============================================================

SELECT
    component,
    ROUND(current_size / 1024 / 1024, 2) AS current_mb,
    ROUND(min_size / 1024 / 1024, 2) AS minimum_mb,
    ROUND(max_size / 1024 / 1024, 2) AS maximum_mb,
    user_specified_size / 1024 / 1024 AS user_specified_mb,
    oper_count,
    last_oper_type,
    last_oper_mode,
    last_oper_time
FROM v$sga_dynamic_components
ORDER BY current_size DESC;

PROMPT
PROMPT ============================================================
PROMPT MEMORY RESIZE STATISTICS
PROMPT ============================================================

SELECT
    component,
    oper_type,
    COUNT(*) AS operation_count,
    ROUND(SUM(final_size - initial_size) / 1024 / 1024, 2)
        AS net_size_change_mb
FROM v$memory_resize_ops
GROUP BY component, oper_type
ORDER BY component, oper_type;

PROMPT
PROMPT ============================================================
PROMPT END OF MEMORY RESIZE REPORT
PROMPT ============================================================

SET VERIFY ON
