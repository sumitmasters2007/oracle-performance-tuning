
-- ============================================================
-- Repository : oracle-performance-tuning
-- File       : 03-sql-performance/top_sql_disk_reads.sql
-- Database   : Oracle Database 19c (On-Premises)
-- Purpose    : Identify SQL with highest physical disk reads
-- ============================================================

SET LINESIZE 250
SET PAGESIZE 100
SET VERIFY OFF
SET FEEDBACK ON

COLUMN sql_id FORMAT A15
COLUMN plan_hash_value FORMAT 999999999999
COLUMN executions FORMAT 999999999999
COLUMN disk_reads FORMAT 999999999999999999
COLUMN reads_per_exec FORMAT 999999999999999.99
COLUMN elapsed_seconds FORMAT 999999999.99

PROMPT
PROMPT ===== TOP 20 SQL BY PHYSICAL DISK READS =====

SELECT *
FROM (
    SELECT
        sql_id,
        plan_hash_value,
        executions,
        disk_reads,
        ROUND(
            disk_reads / NULLIF(executions, 0),
            2
        ) AS reads_per_exec,
        ROUND(elapsed_time / 1000000, 2) AS elapsed_seconds,
        buffer_gets,
        rows_processed
    FROM
        v$sqlstats
    WHERE
        executions > 0
    ORDER BY
        disk_reads DESC
)
WHERE
    ROWNUM <= 20;
