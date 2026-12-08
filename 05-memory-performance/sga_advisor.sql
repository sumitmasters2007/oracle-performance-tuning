
-- ============================================================
-- File Name    : sga_advisor.sql
-- Purpose      : Review Oracle SGA Target Advisor estimates
-- Database     : Oracle 19c
-- Description  : Displays estimated database time and physical
--                reads at different SGA target sizes.
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET VERIFY OFF

COLUMN sga_size_mb FORMAT 999,999,990.00
COLUMN sga_size_factor FORMAT 990.00
COLUMN estd_db_time FORMAT 999,999,999,990
COLUMN estd_db_time_factor FORMAT 990.000
COLUMN estd_physical_reads FORMAT 999,999,999,990
COLUMN estd_physical_read_factor FORMAT 990.000

PROMPT
PROMPT ============================================================
PROMPT SGA TARGET CONFIGURATION
PROMPT ============================================================

SELECT
    name,
    display_value
FROM v$parameter
WHERE name IN (
    'sga_target',
    'sga_max_size',
    'statistics_level'
)
ORDER BY name;

PROMPT
PROMPT ============================================================
PROMPT SGA TARGET ADVISOR RECOMMENDATIONS
PROMPT ============================================================

SELECT
    sga_size,
    ROUND(sga_size / 1024, 2) AS sga_size_mb,
    sga_size_factor,
    estd_db_time,
    estd_db_time_factor,
    estd_physical_reads,
    estd_physical_read_factor
FROM v$sga_target_advice
ORDER BY sga_size;

PROMPT
PROMPT ============================================================
PROMPT CURRENT SGA TARGET ADVISOR ROW
PROMPT ============================================================

SELECT
    sga_size,
    ROUND(sga_size / 1024, 2) AS sga_size_mb,
    sga_size_factor,
    estd_db_time,
    estd_db_time_factor,
    estd_physical_reads,
    estd_physical_read_factor
FROM v$sga_target_advice
WHERE sga_size_factor = 1;

PROMPT
PROMPT ============================================================
PROMPT END OF SGA ADVISOR REPORT
PROMPT ============================================================

SET VERIFY ON
