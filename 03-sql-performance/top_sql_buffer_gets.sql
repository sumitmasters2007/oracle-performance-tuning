
-- ============================================================
-- Repository : oracle-performance-tuning
-- File       : 03-sql-performance/top_sql_buffer_gets.sql
-- Database   : Oracle Database 19c (On-Premises)
-- Purpose    : Identify SQL with highest logical I/O
-- ============================================================

SET LINESIZE 250
SET PAGESIZE 100
SET VERIFY OFF
SET FEEDBACK ON

COLUMN sql_id FORMAT A15
COLUMN plan_hash_value FORMAT 999999999999
COLUMN executions FORMAT 999999999999
COLUMN buffer_gets FORMAT 999999999999999999
COLUMN gets_per_exec FORMAT 999999999999999.99
COLUMN elapsed_seconds FORMAT 999999999.99

PROMPT
PROMPT ===== TOP 20 SQL BY BUFFER GETS =====

SELECT *
FROM (
    SELECT
        sql_id,
        plan_hash_value,
        executions,
        buffer_gets,
        ROUND(
            buffer_gets / NULLIF(executions, 0),
            2
        ) AS gets_per_exec,
        ROUND(elapsed_time / 1000000, 2) AS elapsed_seconds,
        disk_reads,
        rows_processed
    FROM
        v$sqlstats
    WHERE
        executions > 0
    ORDER BY
        buffer_gets DESC
)
WHERE
    ROWNUM <= 20;
