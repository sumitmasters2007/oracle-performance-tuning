
-- ============================================================
-- Repository : oracle-performance-tuning
-- File       : 03-sql-performance/sql_execution_plan.sql
-- Database   : Oracle Database 19c (On-Premises)
-- Purpose    : Display execution plan using SQL ID
-- ============================================================

SET LINESIZE 250
SET PAGESIZE 100
SET LONG 1000000
SET LONGCHUNKSIZE 1000000
SET VERIFY OFF
SET FEEDBACK ON

-- Enter the SQL_ID when prompted.
ACCEPT sql_id CHAR PROMPT 'Enter SQL_ID: '

PROMPT
PROMPT ===== SQL EXECUTION PLAN =====

SELECT *
FROM TABLE(
    DBMS_XPLAN.DISPLAY_CURSOR(
        '&sql_id',
        NULL,
        'ALLSTATS LAST +PEEKED_BINDS +PREDICATE'
    )
);

UNDEFINE sql_id
