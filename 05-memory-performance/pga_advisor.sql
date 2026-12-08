
-- ============================================================
-- File Name    : pga_advisor.sql
-- Purpose      : Analyze Oracle PGA Target Advisor estimates
-- Database     : Oracle 19c
-- Description  : Displays estimated PGA memory requirements,
--                cache hit percentages, and over-allocation
--                estimates at different PGA target sizes.
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET VERIFY OFF

COLUMN pga_target_mb FORMAT 999,999,990.00
COLUMN pga_target_factor FORMAT 990.00
COLUMN estd_pga_cache_hit_percentage FORMAT 990.00
COLUMN estd_overalloc_count FORMAT 999,999,999,990
COLUMN estd_extra_bytes_rw FORMAT 999,999,999,999,990

PROMPT
PROMPT ============================================================
PROMPT PGA CONFIGURATION
PROMPT ============================================================

SELECT
    name,
    display_value
FROM v$parameter
WHERE name IN (
    'pga_aggregate_target',
    'pga_aggregate_limit',
    'statistics_level',
    'workarea_size_policy'
)
ORDER BY name;

PROMPT
PROMPT ============================================================
PROMPT PGA TARGET ADVISOR RECOMMENDATIONS
PROMPT ============================================================

SELECT
    pga_target_for_estimate,
    ROUND(pga_target_for_estimate / 1024 / 1024, 2)
        AS pga_target_mb,
    pga_target_factor,
    estd_pga_cache_hit_percentage,
    estd_overalloc_count,
    estd_extra_bytes_rw
FROM v$pga_target_advice
ORDER BY pga_target_for_estimate;

PROMPT
PROMPT ============================================================
PROMPT CURRENT PGA TARGET ADVISOR ROW
PROMPT ============================================================

SELECT
    pga_target_for_estimate,
    ROUND(pga_target_for_estimate / 1024 / 1024, 2)
        AS pga_target_mb,
    pga_target_factor,
    estd_pga_cache_hit_percentage,
    estd_overalloc_count,
    estd_extra_bytes_rw
FROM v$pga_target_advice
WHERE pga_target_factor = 1;

PROMPT
PROMPT ============================================================
PROMPT CURRENT PGA STATISTICS
PROMPT ============================================================

SELECT
    name,
    value
FROM v$pgastat
WHERE name IN (
    'aggregate PGA target parameter',
    'aggregate PGA auto target',
    'total PGA allocated',
    'maximum PGA allocated',
    'total PGA inuse',
    'over allocation count',
    'cache hit percentage'
)
ORDER BY name;

PROMPT
PROMPT ============================================================
PROMPT END OF PGA ADVISOR REPORT
PROMPT ============================================================

SET VERIFY ON
