
-- ============================================================
-- File Name    : ora_04031_diagnostics.sql
-- Purpose      : Diagnose Oracle ORA-04031 memory allocation
-- Database     : Oracle 19c
-- Description  : Reviews shared pool memory, library cache
--                statistics, memory configuration, and alert
--                log entries related to ORA-04031 errors.
-- ============================================================

SET LINESIZE 240
SET PAGESIZE 100
SET VERIFY OFF

COLUMN name FORMAT A40
COLUMN display_value FORMAT A25
COLUMN pool FORMAT A18
COLUMN component FORMAT A35
COLUMN allocated_mb FORMAT 999,999,990.00
COLUMN free_mb FORMAT 999,999,990.00
COLUMN event_timestamp FORMAT A25
COLUMN message_text FORMAT A100 WORD_WRAPPED

PROMPT
PROMPT ============================================================
PROMPT 1. MEMORY CONFIGURATION
PROMPT ============================================================

SELECT
    name,
    display_value
FROM v$parameter
WHERE name IN (
    'sga_target',
    'sga_max_size',
    'shared_pool_size',
    'memory_target',
    'memory_max_target',
    'statistics_level'
)
ORDER BY name;

PROMPT
PROMPT ============================================================
PROMPT 2. SHARED POOL MEMORY SUMMARY
PROMPT ============================================================

SELECT
    pool,
    ROUND(
        SUM(CASE WHEN name = 'free memory' THEN bytes ELSE 0 END)
        / 1024 / 1024, 2
    ) AS free_mb,
    ROUND(
        SUM(CASE WHEN name <> 'free memory' THEN bytes ELSE 0 END)
        / 1024 / 1024, 2
    ) AS allocated_mb,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS total_mb
FROM v$sgastat
WHERE pool = 'shared pool'
GROUP BY pool;

PROMPT
PROMPT ============================================================
PROMPT 3. LARGEST SHARED POOL COMPONENTS
PROMPT ============================================================

SELECT
    name AS component,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS allocated_mb
FROM v$sgastat
WHERE pool = 'shared pool'
GROUP BY name
ORDER BY SUM(bytes) DESC
FETCH FIRST 20 ROWS ONLY;

PROMPT
PROMPT ============================================================
PROMPT 4. LIBRARY CACHE ACTIVITY
PROMPT ============================================================

SELECT
    namespace,
    gets,
    gethits,
    pins,
    pinhits,
    reloads,
    invalidations,
    ROUND(
        CASE WHEN gets > 0
             THEN gethits * 100 / gets
             ELSE 0
        END, 2
    ) AS get_hit_ratio_pct
FROM v$librarycache
ORDER BY reloads DESC;

PROMPT
PROMPT ============================================================
PROMPT 5. RECENT ORA-04031 ALERT LOG ENTRIES
PROMPT ============================================================

SELECT
    TO_CHAR(originating_timestamp,
            'YYYY-MM-DD HH24:MI:SS') AS event_timestamp,
    message_text
FROM v$diag_alert_ext
WHERE originating_timestamp >= SYSTIMESTAMP - INTERVAL '7' DAY
  AND message_text LIKE '%ORA-04031%'
ORDER BY originating_timestamp DESC
FETCH FIRST 50 ROWS ONLY;

PROMPT
PROMPT ============================================================
PROMPT 6. END OF ORA-04031 DIAGNOSTICS
PROMPT ============================================================

SET VERIFY ON
