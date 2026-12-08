
-- ============================================================
-- Repository : oracle-performance-tuning
-- File       : 04-wait-events/system_wait_events.sql
-- Database   : Oracle Database 19c (On-Premises)
-- Purpose    : Identify top database-wide wait events
-- ============================================================

SET LINESIZE 250
SET PAGESIZE 100
SET VERIFY OFF
SET FEEDBACK ON

COLUMN event FORMAT A45
COLUMN wait_class FORMAT A20
COLUMN total_waits FORMAT 999999999999999999
COLUMN wait_seconds FORMAT 999999999999.99
COLUMN avg_wait_ms FORMAT 999999999.99

PROMPT
PROMPT ===== TOP 20 ORACLE SYSTEM WAIT EVENTS =====

SELECT *
FROM (
    SELECT
        event,
        wait_class,
        total_waits,
        ROUND(time_waited_micro / 1000000, 2) AS wait_seconds,
        ROUND(
            time_waited_micro / NULLIF(total_waits, 0) / 1000,
            3
        ) AS avg_wait_ms
    FROM
        v$system_event
    WHERE
        wait_class <> 'Idle'
        AND total_waits > 0
    ORDER BY
        time_waited_micro DESC
)
WHERE
    ROWNUM <= 20;
