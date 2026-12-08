
-- ============================================================
-- Repository : oracle-performance-tuning
-- File       : 04-wait-events/top_wait_classes.sql
-- Database   : Oracle Database 19c (On-Premises)
-- Purpose    : Summarize database wait time by wait class
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET VERIFY OFF
SET FEEDBACK ON

COLUMN wait_class FORMAT A25
COLUMN total_waits FORMAT 999999999999999999
COLUMN wait_seconds FORMAT 999999999999.99
COLUMN avg_wait_ms FORMAT 999999999.99

PROMPT
PROMPT ===== ORACLE DATABASE WAIT CLASS SUMMARY =====

SELECT
    wait_class,
    SUM(total_waits) AS total_waits,
    ROUND(SUM(time_waited_micro) / 1000000, 2) AS wait_seconds,
    ROUND(
        SUM(time_waited_micro) /
        NULLIF(SUM(total_waits), 0) / 1000,
        3
    ) AS avg_wait_ms
FROM
    v$system_event
WHERE
    wait_class <> 'Idle'
GROUP BY
    wait_class
ORDER BY
    wait_seconds DESC;
