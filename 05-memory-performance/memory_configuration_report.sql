
-- ============================================================
-- File: memory_configuration_report.sql
-- Purpose: Report Oracle memory configuration and key settings
-- Database: Oracle 19c
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET TRIMSPOOL ON
SET TAB OFF
SET VERIFY OFF

COLUMN parameter_name FORMAT A35
COLUMN parameter_value FORMAT A35
COLUMN description FORMAT A65
COLUMN component FORMAT A35
COLUMN current_size_mb FORMAT 999,999,990.00

PROMPT
PROMPT ============================================================
PROMPT ORACLE MEMORY MANAGEMENT CONFIGURATION
PROMPT ============================================================

-- 1. Memory management mode and important parameters

SELECT
    name AS parameter_name,
    display_value AS parameter_value
FROM v$parameter
WHERE name IN (
    'memory_target',
    'memory_max_target',
    'sga_target',
    'sga_max_size',
    'pga_aggregate_target',
    'pga_aggregate_limit',
    'workarea_size_policy',
    'statistics_level',
    'db_cache_size',
    'shared_pool_size',
    'large_pool_size',
    'java_pool_size',
    'streams_pool_size',
    'log_buffer'
)
ORDER BY name;

-- 2. Current SGA component allocation

PROMPT
PROMPT ============================================================
PROMPT SGA COMPONENT ALLOCATION
PROMPT ============================================================

SELECT
    component,
    ROUND(current_size / 1024 / 1024, 2) AS current_size_mb,
    ROUND(min_size / 1024 / 1024, 2) AS minimum_size_mb,
    ROUND(max_size / 1024 / 1024, 2) AS maximum_size_mb,
    user_specified_size,
    oper_count,
    last_oper_type,
    last_oper_mode
FROM v$sga_dynamic_components
ORDER BY current_size DESC;

-- 3. SGA summary

PROMPT
PROMPT ============================================================
PROMPT SGA SUMMARY
PROMPT ============================================================

SELECT
    name AS component,
    ROUND(value / 1024 / 1024, 2) AS current_size_mb
FROM v$sga
ORDER BY value DESC;

-- 4. PGA statistics

PROMPT
PROMPT ============================================================
PROMPT PGA CONFIGURATION AND STATISTICS
PROMPT ============================================================

SELECT
    name,
    CASE
        WHEN name IN (
            'aggregate PGA target parameter',
            'aggregate PGA auto target',
            'total PGA allocated',
            'total PGA inuse',
            'maximum PGA allocated',
            'maximum PGA used for auto workareas',
            'maximum PGA used for manual workareas',
            'over allocation count'
        )
        THEN ROUND(value / 1024 / 1024, 2)
        ELSE value
    END AS value_mb_or_count,
    unit
FROM v$pgastat
WHERE name IN (
    'aggregate PGA target parameter',
    'aggregate PGA auto target',
    'total PGA allocated',
    'total PGA inuse',
    'maximum PGA allocated',
    'maximum PGA used for auto workareas',
    'maximum PGA used for manual workareas',
    'over allocation count',
    'cache hit percentage'
)
ORDER BY name;

-- 5. Memory configuration overview

PROMPT
PROMPT ============================================================
PROMPT MEMORY CONFIGURATION OVERVIEW
PROMPT ============================================================

SELECT
    CASE
        WHEN TO_NUMBER(value) > 0 THEN 'ENABLED'
        ELSE 'DISABLED'
    END AS automatic_memory_management,
    name,
    display_value
FROM v$parameter
WHERE name IN (
    'memory_target',
    'sga_target',
    'pga_aggregate_target',
    'workarea_size_policy'
)
ORDER BY name;

PROMPT
PROMPT ============================================================
PROMPT MEMORY CONFIGURATION REPORT COMPLETED
PROMPT ============================================================
