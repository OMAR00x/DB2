-- ============================================================
-- Part 2 - Task 8 fallback for Oracle 11g XE
-- XE refuses CREATE BITMAP INDEX with ORA-00439.
-- These are normal B-tree indexes on the SAME low-cardinality
-- columns. They work on XE. The design reasons are the same:
-- filter/report columns with few distinct values.
-- Run as homeworku.
-- ============================================================
CREATE INDEX ix_transaction_type     ON transaction (transaction_type);
CREATE INDEX ix_loan_status          ON loan (approval_status);
CREATE INDEX ix_card_status          ON card (card_status);
CREATE INDEX ix_loan_payment_status  ON loan_payment (payment_status);
CREATE INDEX ix_account_type         ON account (account_type);

SELECT index_name, table_name, index_type, status
FROM   user_indexes
WHERE  index_name LIKE 'IX_%'
ORDER  BY table_name, index_name;
