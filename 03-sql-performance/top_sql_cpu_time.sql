
-- ============================================================
-- Repository : oracle-performance-tuning
-- File       : 03-sql-performance/top_sql_cpu_time.sql
-- Database   : Oracle Database 19c (On-Premises)
-- Purpose    : Identify top SQL by CPU consumption
-- ============================================================

SET LINESIZE 250
SET PAGESIZE 100
SET VERIFY OFF
SET FEEDBACK ON

COLUMN sql_id FORMAT A15
COLUMN plan_hash_value FORMAT 999999999999
COLUMN cpu_seconds FORMAT 999999999.99
COLUMN avg_cpu_seconds FORMAT 999999999.99
COLUMN elapsed_seconds FORMAT 999999999.99

PROMPT
PROMPT ===== TOP 20 SQL BY CPU TIME =====

SELECT *
FROM (
    SELECT
        sql_id,
        plan_hash_value,
        executions,
        ROUND(cpu_time / 1000000, 2) AS cpu_seconds,
        ROUND(
            cpu_time / 1000000 / NULLIF(executions, 0),
            2
        ) AS avg_cpu_seconds,
        ROUND(elapsed_time / 1000000, 2) AS elapsed_seconds,
        buffer_gets,
        disk_reads,
        rows_processed
    FROM
        v$sqlstats
    WHERE
        executions > 0
    ORDER BY
        cpu_time DESC
)
WHERE
    ROWNUM <= 20;
