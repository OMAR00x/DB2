-- ============================================================
-- Part 2 - Task 9: repeated daily query for loan payments of one loan
--   SELECT ... FROM loan_payment WHERE loan_id = :id ORDER BY payment_date DESC
-- Shows EXPLAIN PLAN BEFORE and AFTER a B-tree index on
-- (loan_id, payment_date DESC).
-- Run as homeworku. Safe to run again (it drops the index first).
-- ============================================================
SET LINESIZE 200 PAGESIZE 200
COLUMN plan_table_output FORMAT A150

-- make the script repeatable
BEGIN
  EXECUTE IMMEDIATE 'DROP INDEX idx_lp_loan_date';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

-- statistics for the optimizer
BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'LOAN_PAYMENT', CASCADE => TRUE);
END;
/

PROMPT ============================================================
PROMPT TASK 9 - EXPLAIN PLAN BEFORE THE INDEX
PROMPT ============================================================
EXPLAIN PLAN SET STATEMENT_ID = 'T9_BEFORE' FOR
SELECT payment_id, loan_id, payment_date, payment_amount, remaining_balance, payment_status
FROM   loan_payment
WHERE  loan_id = 5
ORDER  BY payment_date DESC;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'T9_BEFORE', 'TYPICAL'));

-- Create the index used by the daily query
CREATE INDEX idx_lp_loan_date ON loan_payment (loan_id, payment_date DESC);

BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'LOAN_PAYMENT', CASCADE => TRUE);
END;
/

PROMPT ============================================================
PROMPT TASK 9 - EXPLAIN PLAN AFTER THE INDEX
PROMPT ============================================================
EXPLAIN PLAN SET STATEMENT_ID = 'T9_AFTER' FOR
SELECT payment_id, loan_id, payment_date, payment_amount, remaining_balance, payment_status
FROM   loan_payment
WHERE  loan_id = 5
ORDER  BY payment_date DESC;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'T9_AFTER', 'TYPICAL'));

-- The query itself
SELECT payment_id, loan_id, payment_date, payment_amount, remaining_balance
FROM   loan_payment
WHERE  loan_id = 5
ORDER  BY payment_date DESC;
