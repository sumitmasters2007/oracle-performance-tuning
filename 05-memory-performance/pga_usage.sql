
-- ============================================================
-- File Name   : pga_usage.sql
-- Description : Analyze Oracle PGA memory utilization
-- Database    : Oracle Database 19c
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET VERIFY OFF

COLUMN name FORMAT A40
COLUMN value FORMAT A25
COLUMN unit FORMAT A25
COLUMN operation_type FORMAT A25
COLUMN policy FORMAT A15

PROMPT
PROMPT === PGA MEMORY PARAMETERS ===

SELECT
    name,
    display_value
FROM
    v$parameter
WHERE
    name IN (
        'pga_aggregate_target',
        'pga_aggregate_limit',
        'workarea_size_policy'
    )
ORDER BY
    name;

PROMPT
PROMPT === PGA MEMORY STATISTICS ===

SELECT
    name,
    ROUND(value / 1024 / 1024, 2) AS value_mb,
    unit
FROM
    v$pgastat
WHERE
    name IN (
        'aggregate PGA target parameter',
        'aggregate PGA auto target',
        'total PGA allocated',
        'total PGA inuse',
        'total freeable PGA memory',
        'maximum PGA allocated',
        'over allocation count',
        'cache hit percentage'
    )
ORDER BY
    name;

PROMPT
PROMPT === PGA WORKAREA EXECUTION STATISTICS ===

SELECT
    name,
    value
FROM
    v$sysstat
WHERE
    name IN (
        'workarea executions - optimal',
        'workarea executions - onepass',
        'workarea executions - multipass'
    )
ORDER BY
    name;

PROMPT
PROMPT === PGA WORKAREA MEMORY USAGE ===

SELECT
    operation_type,
    policy,
    ROUND(actual_mem_used / 1024 / 1024, 2) AS actual_mem_mb,
    ROUND(max_mem_used / 1024 / 1024, 2) AS max_mem_mb,
    ROUND(number_passes, 0) AS number_of_passes,
    ROUND(tempseg_size / 1024 / 1024, 2) AS temp_used_mb
FROM
    v$sql_workarea
WHERE
    actual_mem_used > 0
ORDER BY
    actual_mem_used DESC
FETCH FIRST 30 ROWS ONLY;

PROMPT
PROMPT === SESSIONS USING PGA MEMORY ===

SELECT *
FROM (
    SELECT
        s.sid,
        s.serial#,
        s.username,
        s.program,
        s.sql_id,
        ROUND(p.pga_used_mem / 1024 / 1024, 2) AS pga_used_mb,
        ROUND(p.pga_alloc_mem / 1024 / 1024, 2) AS pga_allocated_mb,
        ROUND(p.pga_freeable_mem / 1024 / 1024, 2) AS pga_freeable_mb,
        ROUND(p.pga_max_mem / 1024 / 1024, 2) AS pga_max_mb
    FROM
        v$process p
    JOIN
        v$session s
        ON s.paddr = p.addr
    WHERE
        s.type = 'USER'
    ORDER BY
        p.pga_alloc_mem DESC
)
WHERE ROWNUM <= 30;

-- ============================================================
-- End of Script
-- ============================================================
