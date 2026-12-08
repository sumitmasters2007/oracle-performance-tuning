
-- ============================================================
-- File       : statspack_top_sql.sql
-- Purpose    : Identify top resource-consuming SQL from Statspack
-- Database   : Oracle 19c
-- Repository : PERFSTAT
-- ============================================================

SET LINESIZE 260
SET PAGESIZE 100
SET TRIMSPOOL ON
SET VERIFY OFF

COLUMN sql_id FORMAT A15
COLUMN executions FORMAT 999,999,999
COLUMN elapsed_seconds FORMAT 999,999,990.00
COLUMN cpu_seconds FORMAT 999,999,990.00
COLUMN buffer_gets FORMAT 999,999,999,999
COLUMN disk_reads FORMAT 999,999,999,999
COLUMN sql_text FORMAT A100

ACCEPT begin_snap PROMPT 'Enter beginning snapshot ID: '
ACCEPT end_snap PROMPT 'Enter ending snapshot ID: '

PROMPT
PROMPT ============================================================
PROMPT 1. TOP SQL BY ELAPSED TIME
PROMPT ============================================================

SELECT *
FROM (
    SELECT
        ss.sql_id,
        ss.executions,
        ROUND(ss.elapsed_time / 1000000, 2) AS elapsed_seconds,
        ROUND(ss.cpu_time / 1000000, 2) AS cpu_seconds,
        ss.buffer_gets,
        ss.disk_reads,
        SUBSTR(st.sql_text, 1, 100) AS sql_text
    FROM perfstat.stats$sql_summary ss
    LEFT JOIN perfstat.stats$sqltext st
        ON st.hash_value = ss.hash_value
       AND st.dbid = ss.dbid
       AND st.instance_number = ss.instance_number
       AND st.snap_id = ss.snap_id
       AND st.piece = 0
    WHERE ss.snap_id BETWEEN &begin_snap AND &end_snap
    ORDER BY ss.elapsed_time DESC
)
WHERE ROWNUM <= 20;

PROMPT
PROMPT ============================================================
PROMPT 2. TOP SQL BY CPU TIME
PROMPT ============================================================

SELECT *
FROM (
    SELECT
        sql_id,
        executions,
        ROUND(cpu_time / 1000000, 2) AS cpu_seconds,
        ROUND(elapsed_time / 1000000, 2) AS elapsed_seconds,
        buffer_gets,
        disk_reads
    FROM perfstat.stats$sql_summary
    WHERE snap_id BETWEEN &begin_snap AND &end_snap
    ORDER BY cpu_time DESC
)
WHERE ROWNUM <= 20;

PROMPT
PROMPT ============================================================
PROMPT 3. TOP SQL BY BUFFER GETS
PROMPT ============================================================

SELECT *
FROM (
    SELECT
        sql_id,
        executions,
        buffer_gets,
        disk_reads,
        ROUND(elapsed_time / 1000000, 2) AS elapsed_seconds,
        ROUND(cpu_time / 1000000, 2) AS cpu_seconds
    FROM perfstat.stats$sql_summary
    WHERE snap_id BETWEEN &begin_snap AND &end_snap
    ORDER BY buffer_gets DESC
)
WHERE ROWNUM <= 20;

PROMPT
PROMPT ============================================================
PROMPT 4. TOP SQL BY PHYSICAL DISK READS
PROMPT ============================================================

SELECT *
FROM (
    SELECT
        sql_id,
        executions,
        disk_reads,
        buffer_gets,
        ROUND(elapsed_time / 1000000, 2) AS elapsed_seconds,
        ROUND(cpu_time / 1000000, 2) AS cpu_seconds
    FROM perfstat.stats$sql_summary
    WHERE snap_id BETWEEN &begin_snap AND &end_snap
    ORDER BY disk_reads DESC
)
WHERE ROWNUM <= 20;

PROMPT
PROMPT ============================================================
PROMPT 5. SQL EXECUTION EFFICIENCY
PROMPT ============================================================

SELECT *
FROM (
    SELECT
        sql_id,
        executions,
        ROUND(elapsed_time / 1000000, 2) AS total_elapsed_seconds,
        ROUND(
            (elapsed_time / 1000000) /
            NULLIF(executions, 0), 4
        ) AS avg_elapsed_seconds,
        ROUND(
            (cpu_time / 1000000) /
            NULLIF(executions, 0), 4
        ) AS avg_cpu_seconds,
        ROUND(buffer_gets / NULLIF(executions, 0), 2)
            AS avg_buffer_gets,
        ROUND(disk_reads / NULLIF(executions, 0), 2)
            AS avg_disk_reads
    FROM perfstat.stats$sql_summary
    WHERE snap_id BETWEEN &begin_snap AND &end_snap
      AND executions > 0
    ORDER BY elapsed_time / executions DESC
)
WHERE ROWNUM <= 20;

PROMPT
PROMPT ============================================================
PROMPT STATSPACK TOP SQL REPORT COMPLETED
PROMPT ============================================================

UNDEFINE begin_snap
UNDEFINE end_snap
