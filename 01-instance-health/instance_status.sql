
-- ============================================================
-- Repository : oracle-performance-tuning
-- File       : 01-instance-health/instance_status.sql
-- Database   : Oracle Database 19c (On-Premises)
-- Purpose    : Monitor Oracle database and instance status
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET FEEDBACK ON

COLUMN instance_name FORMAT A20
COLUMN host_name FORMAT A35
COLUMN status FORMAT A12
COLUMN database_status FORMAT A18
COLUMN database_role FORMAT A20
COLUMN open_mode FORMAT A20

PROMPT
PROMPT ===== ORACLE INSTANCE STATUS =====

SELECT
    instance_name,
    host_name,
    version,
    status,
    database_status,
    TO_CHAR(startup_time, 'YYYY-MM-DD HH24:MI:SS') AS startup_time
FROM
    v$instance;

PROMPT
PROMPT ===== ORACLE DATABASE STATUS =====

SELECT
    name,
    db_unique_name,
    open_mode,
    database_role,
    log_mode,
    platform_name
FROM
    v$database;
