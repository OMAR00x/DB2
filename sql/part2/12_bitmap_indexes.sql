-- ============================================================
-- Part 2 - Task 8: Bitmap indexes (design + statements)
--
-- >>> IMPORTANT: Oracle 11g EXPRESS EDITION (XE) does NOT support
-- >>> bitmap indexes. It returns:
-- >>>     ORA-00439: feature not enabled: Bit-mapped indexes
-- >>> These statements work on Standard / Enterprise Edition.
-- >>> On XE run 12b_xe_indexes.sql instead (same columns, B-tree).
--
-- Bitmap indexes are good for columns with FEW different values
-- (low cardinality) that are used with =, IN, AND, OR in reports.
-- They are NOT good for columns that are updated very often,
-- because a bitmap index locks many rows per change.
-- ============================================================

-- TRANSACTION: only 3 values (WITHDRAWAL, TRANSFER, DEPOSIT)
CREATE BITMAP INDEX bix_transaction_type ON transaction (transaction_type);

-- LOAN: only 4 values (PENDING, APPROVED, REJECTED, CLOSED)
CREATE BITMAP INDEX bix_loan_status ON loan (approval_status);

-- CARD: only 3 values (ACTIVE, BLOCKED, EXPIRED)
CREATE BITMAP INDEX bix_card_status ON card (card_status);

-- LOAN_PAYMENT: few values (COMPLETED, PENDING, LATE, FAILED)
CREATE BITMAP INDEX bix_loan_payment_status ON loan_payment (payment_status);

-- ACCOUNT: only 3 values (CURRENT, SAVINGS, BUSINESS)
CREATE BITMAP INDEX bix_account_type ON account (account_type);
