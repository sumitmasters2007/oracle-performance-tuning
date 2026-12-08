
-- ============================================================
-- Repository : oracle-performance-tuning
-- File       : 03-sql-performance/sql_execution_statistics.sql
-- Database   : Oracle Database 19c (On-Premises)
-- Purpose    : Analyze SQL execution performance statistics
-- ============================================================

SET LINESIZE 280
SET PAGESIZE 100
SET VERIFY OFF
SET FEEDBACK ON

COLUMN sql_id FORMAT A15
COLUMN executions FORMAT 999999999999
COLUMN elapsed_seconds FORMAT 999999999.99
COLUMN cpu_seconds FORMAT 999999999.99
COLUMN avg_elapsed_sec FORMAT 999999999.99
COLUMN avg_cpu_sec FORMAT 999999999.99

PROMPT
PROMPT ===== SQL EXECUTION PERFORMANCE STATISTICS =====

SELECT *
FROM (
    SELECT
        sql_id,
        plan_hash_value,
        executions,
        ROUND(elapsed_time / 1000000, 2) AS elapsed_seconds,
        ROUND(cpu_time / 1000000, 2) AS cpu_seconds,
        ROUND(
            elapsed_time / 1000000 / NULLIF(executions, 0),
            4
        ) AS avg_elapsed_sec,
        ROUND(
            cpu_time / 1000000 / NULLIF(executions, 0),
            4
        ) AS avg_cpu_sec,
        buffer_gets,
        disk_reads,
        rows_processed,
        ROUND(
            buffer_gets / NULLIF(executions, 0),
            2
        ) AS avg_buffer_gets
    FROM
        v$sqlstats
    WHERE
        executions > 0
    ORDER BY
        elapsed_time DESC
)
WHERE
    ROWNUM <= 50;
