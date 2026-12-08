
-- ============================================================
-- File Name   : undo_tablespace_usage.sql
-- Description : Monitor Oracle UNDO tablespace utilization
-- Database    : Oracle Database 19c
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET VERIFY OFF

COLUMN tablespace_name FORMAT A25
COLUMN status FORMAT A15

PROMPT
PROMPT === UNDO TABLESPACE CONFIGURATION ===

SELECT
    tablespace_name,
    status,
    contents,
    retention,
    bigfile,
    block_size
FROM
    dba_tablespaces
WHERE
    contents = 'UNDO';

PROMPT
PROMPT === UNDO TABLESPACE SPACE UTILIZATION ===

SELECT
    tablespace_name,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS allocated_mb,
    ROUND(SUM(maxbytes) / 1024 / 1024, 2) AS max_size_mb,
    ROUND(
        SUM(
            CASE
                WHEN autoextensible = 'YES'
                THEN GREATEST(maxbytes - bytes, 0)
                ELSE 0
            END
        ) / 1024 / 1024,
        2
    ) AS growth_capacity_mb
FROM
    dba_data_files
WHERE
    tablespace_name = (
        SELECT value
        FROM v$parameter
        WHERE name = 'undo_tablespace'
    )
GROUP BY
    tablespace_name;

PROMPT
PROMPT === UNDO EXTENT STATUS ===

SELECT
    tablespace_name,
    status,
    ROUND(SUM(bytes) / 1024 / 1024, 2) AS extent_size_mb,
    COUNT(*) AS extent_count
FROM
    dba_undo_extents
WHERE
    tablespace_name = (
        SELECT value
        FROM v$parameter
        WHERE name = 'undo_tablespace'
    )
GROUP BY
    tablespace_name,
    status
ORDER BY
    status;

PROMPT
PROMPT === ACTIVE UNDO TRANSACTIONS ===

SELECT
    s.sid,
    s.serial#,
    s.username,
    s.status,
    t.used_ublk AS undo_blocks_used,
    t.used_urec AS undo_records_used,
    t.start_time,
    s.sql_id
FROM
    v$transaction t
JOIN
    v$session s
    ON s.taddr = t.addr
ORDER BY
    t.used_ublk DESC;

PROMPT
PROMPT === UNDO RETENTION CONFIGURATION ===

SELECT
    name,
    value
FROM
    v$parameter
WHERE
    name IN (
        'undo_management',
        'undo_tablespace',
        'undo_retention'
    )
ORDER BY
    name;

-- ============================================================
-- End of Script
-- ============================================================
