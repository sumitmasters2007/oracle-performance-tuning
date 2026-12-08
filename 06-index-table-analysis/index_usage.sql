
-- ============================================================
-- File       : index_usage.sql
-- Purpose    : Report Oracle index usage monitoring statistics
-- Database   : Oracle 19c
-- ============================================================

SET LINESIZE 240
SET PAGESIZE 100
SET TRIMSPOOL ON
SET VERIFY OFF

COLUMN owner FORMAT A20
COLUMN index_name FORMAT A40
COLUMN table_name FORMAT A35
COLUMN monitoring FORMAT A12
COLUMN used FORMAT A10
COLUMN start_monitoring FORMAT A22
COLUMN last_used FORMAT A22

PROMPT
PROMPT ============================================================
PROMPT ORACLE INDEX USAGE REPORT
PROMPT ============================================================

SELECT
    i.owner,
    i.index_name,
    i.table_name,
    i.monitoring,
    NVL(u.used, 'NO DATA') AS used,
    u.start_monitoring,
    u.last_used
FROM dba_indexes i
LEFT JOIN dba_object_usage u
    ON u.owner = i.owner
   AND u.index_name = i.index_name
WHERE i.index_type IN (
    'NORMAL',
    'NORMAL/REV',
    'FUNCTION-BASED NORMAL',
    'BITMAP'
)
ORDER BY
    CASE
        WHEN u.used = 'NO' THEN 1
        WHEN u.used IS NULL THEN 2
        ELSE 3
    END,
    i.owner,
    i.table_name,
    i.index_name;

PROMPT
PROMPT ============================================================
PROMPT INDEX USAGE SUMMARY
PROMPT ============================================================

SELECT
    monitoring,
    used,
    COUNT(*) AS index_count
FROM (
    SELECT
        i.owner,
        i.index_name,
        i.monitoring,
        u.used
    FROM dba_indexes i
    LEFT JOIN dba_object_usage u
        ON u.owner = i.owner
       AND u.index_name = i.index_name
    WHERE i.index_type IN (
        'NORMAL',
        'NORMAL/REV',
        'FUNCTION-BASED NORMAL',
        'BITMAP'
    )
)
GROUP BY monitoring, used
ORDER BY monitoring, used;

PROMPT
PROMPT ============================================================
PROMPT INDEX USAGE REPORT COMPLETED
PROMPT ============================================================
