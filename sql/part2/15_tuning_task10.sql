-- ============================================================
-- Part 2 - Task 10: overdue loans report (late_fee > 0)
-- Daily/repeated report for the risk and collection department.
-- Shows: customer id and full name, loan id and total amount,
-- number of late payments, total late fees, last late payment date.
-- Sorted by total late fees (highest first).
--
-- Shows EXPLAIN PLAN BEFORE indexes, creates COVERING indexes,
-- then shows EXPLAIN PLAN AFTER indexes.
-- Run as homeworku. Safe to run again.
-- ============================================================
SET LINESIZE 220 PAGESIZE 200
COLUMN plan_table_output FORMAT A160
COLUMN customer_name FORMAT A30
COLUMN last_late_payment_date FORMAT A12

-- make the script repeatable
BEGIN
  EXECUTE IMMEDIATE 'DROP INDEX idx_lp_overdue_cover';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
  EXECUTE IMMEDIATE 'DROP INDEX idx_loan_overdue_cover';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
  EXECUTE IMMEDIATE 'DROP INDEX idx_cust_overdue_cover';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

-- statistics for the optimizer
BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'LOAN_PAYMENT', CASCADE => TRUE);
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'LOAN', CASCADE => TRUE);
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'CUSTOMER', CASCADE => TRUE);
END;
/

PROMPT ============================================================
PROMPT TASK 10 - EXPLAIN PLAN BEFORE THE COVERING INDEXES
PROMPT ============================================================
EXPLAIN PLAN SET STATEMENT_ID = 'T10_BEFORE' FOR
SELECT c.customer_id,
       c.first_name || ' ' || c.last_name AS customer_name,
       l.loan_id,
       l.loan_amount,
       COUNT(*)          AS late_payment_count,
       SUM(lp.late_fee)  AS total_late_fees,
       MAX(lp.payment_date) AS last_late_payment_date
FROM   customer c
JOIN   loan l          ON l.customer_id = c.customer_id
JOIN   loan_payment lp ON lp.loan_id = l.loan_id
WHERE  lp.late_fee > 0
GROUP  BY c.customer_id, c.first_name, c.last_name, l.loan_id, l.loan_amount
ORDER  BY total_late_fees DESC;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'T10_BEFORE', 'TYPICAL'));

-- Covering indexes: every column needed from each table is in its index
CREATE INDEX idx_lp_overdue_cover   ON loan_payment (late_fee, loan_id, payment_date);
CREATE INDEX idx_loan_overdue_cover ON loan (customer_id, loan_id, loan_amount);
CREATE INDEX idx_cust_overdue_cover ON customer (customer_id, first_name, last_name);

BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'LOAN_PAYMENT', CASCADE => TRUE);
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'LOAN', CASCADE => TRUE);
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'CUSTOMER', CASCADE => TRUE);
END;
/

PROMPT ============================================================
PROMPT TASK 10 - EXPLAIN PLAN AFTER THE COVERING INDEXES
PROMPT ============================================================
EXPLAIN PLAN SET STATEMENT_ID = 'T10_AFTER' FOR
SELECT c.customer_id,
       c.first_name || ' ' || c.last_name AS customer_name,
       l.loan_id,
       l.loan_amount,
       COUNT(*)          AS late_payment_count,
       SUM(lp.late_fee)  AS total_late_fees,
       MAX(lp.payment_date) AS last_late_payment_date
FROM   customer c
JOIN   loan l          ON l.customer_id = c.customer_id
JOIN   loan_payment lp ON lp.loan_id = l.loan_id
WHERE  lp.late_fee > 0
GROUP  BY c.customer_id, c.first_name, c.last_name, l.loan_id, l.loan_amount
ORDER  BY total_late_fees DESC;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'T10_AFTER', 'TYPICAL'));

PROMPT ============================================================
PROMPT TASK 10 - REPORT RESULT
PROMPT ============================================================
SELECT c.customer_id,
       c.first_name || ' ' || c.last_name AS customer_name,
       l.loan_id,
       l.loan_amount,
       COUNT(*)          AS late_payment_count,
       SUM(lp.late_fee)  AS total_late_fees,
       TO_CHAR(MAX(lp.payment_date), 'YYYY-MM-DD') AS last_late_payment_date
FROM   customer c
JOIN   loan l          ON l.customer_id = c.customer_id
JOIN   loan_payment lp ON lp.loan_id = l.loan_id
WHERE  lp.late_fee > 0
GROUP  BY c.customer_id, c.first_name, c.last_name, l.loan_id, l.loan_amount
ORDER  BY total_late_fees DESC;
