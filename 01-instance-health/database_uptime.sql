
-- ============================================================
-- Repository : oracle-performance-tuning
-- File       : 01-instance-health/database_uptime.sql
-- Database   : Oracle Database 19c (On-Premises)
-- Purpose    : Calculate Oracle instance uptime
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET FEEDBACK ON

COLUMN instance_name FORMAT A20
COLUMN host_name FORMAT A35
COLUMN startup_time FORMAT A20
COLUMN current_time FORMAT A20
COLUMN uptime_days FORMAT 999999.99

PROMPT
PROMPT ===== ORACLE DATABASE INSTANCE UPTIME =====

SELECT
    instance_name,
    host_name,
    TO_CHAR(startup_time, 'YYYY-MM-DD HH24:MI:SS') AS startup_time,
    TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS current_time,
    ROUND(SYSDATE - startup_time, 2) AS uptime_days,
    FLOOR(SYSDATE - startup_time) AS uptime_days_whole,
    FLOOR(MOD((SYSDATE - startup_time) * 24, 24)) AS uptime_hours,
    FLOOR(MOD((SYSDATE - startup_time) * 1440, 60)) AS uptime_minutes
FROM
    v$instance;
