

-- ============================================================
-- Repository : oracle-performance-tuning
-- File       : 01-instance-health/database_version.sql
-- Database   : Oracle Database 19c (On-Premises)
-- Purpose    : Display database version and component details
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100
SET VERIFY OFF
SET FEEDBACK ON

COLUMN banner FORMAT A120

PROMPT
PROMPT ===== ORACLE DATABASE VERSION =====

SELECT banner
FROM v$version
ORDER BY banner;

PROMPT
PROMPT ===== DATABASE COMPONENT VERSIONS =====

COLUMN product FORMAT A45
COLUMN version FORMAT A20
COLUMN status FORMAT A15

SELECT
    product,
    version,
    status
FROM product_component_version
ORDER BY product;
