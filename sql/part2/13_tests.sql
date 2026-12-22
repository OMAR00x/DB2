-- ============================================================
-- Part 2 - functional tests for tasks 1..7
-- Run as homeworku in SQL Developer (F5 = Run Script).
-- The values below match the sample data in 03_seed_data.sql.
-- ============================================================
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 200 PAGESIZE 200
COLUMN customer_name FORMAT A30
COLUMN description FORMAT A35

PROMPT ============================================================
PROMPT TASK 1: net balance function
PROMPT ============================================================
SELECT c.customer_id,
       c.first_name || ' ' || c.last_name AS customer_name,
       fn_customer_net_balance(c.customer_id) AS net_balance
FROM   customer c
WHERE  c.customer_id <= 10
ORDER  BY c.customer_id;

PROMPT ============================================================
PROMPT TASK 2: transfer_funds
PROMPT ============================================================
SELECT account_id, balance FROM account WHERE account_id IN (101,102) ORDER BY account_id;

-- 1000 from 101 to 102 (must succeed)
EXEC transfer_funds(101, 102, 1000, 'Test transfer 101 to 102');

SELECT account_id, balance FROM account WHERE account_id IN (101,102) ORDER BY account_id;

-- Error tests: each line must print the expected message
DECLARE
  PROCEDURE try_transfer(p_label VARCHAR2, p_from NUMBER, p_to NUMBER, p_amount NUMBER) IS
  BEGIN
    transfer_funds(p_from, p_to, p_amount, p_label);
    DBMS_OUTPUT.PUT_LINE(p_label || ' -> OK');
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE(p_label || ' -> ' || SQLERRM);
  END;
BEGIN
  try_transfer('Zero amount',        101, 102, 0);
  try_transfer('Same account',       101, 101, 100);
  try_transfer('Insufficient',       101, 102, 999999);
  try_transfer('Missing sender',     999, 102, 100);
  try_transfer('Missing receiver',   101, 999, 100);
END;
/

PROMPT ============================================================
PROMPT TASK 3: card payment
PROMPT ============================================================
SELECT account_id, balance FROM account WHERE account_id IN (101,102) ORDER BY account_id;

-- Active card 1 (account 101): must succeed
EXEC process_card_payment(1, 500, 'Test card payment');

SELECT account_id, balance FROM account WHERE account_id = 101;

-- Wrong card cases
DECLARE
  PROCEDURE try_card(p_label VARCHAR2, p_card NUMBER, p_amount NUMBER) IS
  BEGIN
    process_card_payment(p_card, p_amount, p_label);
    DBMS_OUTPUT.PUT_LINE(p_label || ' -> OK');
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE(p_label || ' -> ' || SQLERRM);
  END;
BEGIN
  try_card('Blocked card 9',   9, 100);
  try_card('Expired card 10', 10, 100);
  try_card('Missing card 999',999, 100);
END;
/

-- Direct INSERT with a card that does not belong to the sender (trigger test)
DECLARE
BEGIN
  INSERT INTO transaction (transaction_id, transaction_date, transaction_type, amount,
                           description, sender_account_id, card_id)
  VALUES (seq_transaction.NEXTVAL, SYSDATE, 'WITHDRAWAL', 100,
          'Wrong account for card', 102, 1);
  DBMS_OUTPUT.PUT_LINE('Direct insert wrong account -> OK (unexpected)');
  ROLLBACK;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Direct insert wrong account -> ' || SQLERRM);
    ROLLBACK;
END;
/

PROMPT ============================================================
PROMPT TASK 4: loan payment trigger (direct INSERT)
PROMPT ============================================================
-- Loan 1 belongs to customer 1, account 101
SELECT MAX(payment_date) AS last_payment_date,
       MAX(payment_id)   AS max_payment_id
FROM   loan_payment WHERE loan_id = 1;

SELECT account_id, balance FROM account WHERE account_id = 101;

INSERT INTO loan_payment (payment_id, loan_id, customer_id, account_id,
                          payment_date, payment_amount, remaining_balance, payment_status)
VALUES (seq_loan_payment.NEXTVAL, 1, 1, 101, SYSDATE, 150, 0, 'COMPLETED');
COMMIT;

SELECT * FROM (
  SELECT payment_id, payment_amount, remaining_balance, payment_status
  FROM   loan_payment
  WHERE  loan_id = 1
  ORDER  BY payment_date DESC, payment_id DESC
) WHERE ROWNUM = 1;

SELECT account_id, balance FROM account WHERE account_id = 101;

PROMPT ============================================================
PROMPT TASK 5: insert through the view (INSTEAD OF trigger)
PROMPT ============================================================
-- Loan 2 belongs to customer 2, account 102
SELECT account_id, balance FROM account WHERE account_id = 102;

INSERT INTO vw_loan_payments (loan_id, account_id, payment_amount, payment_date)
VALUES (2, 102, 250, SYSDATE);
COMMIT;

SELECT payment_id, loan_id, customer_id, payment_amount, remaining_balance
FROM   vw_loan_payments
WHERE  payment_id = (SELECT MAX(payment_id) FROM loan_payment);

SELECT account_id, balance FROM account WHERE account_id = 102;

PROMPT ============================================================
PROMPT TASK 6: audit log
PROMPT ============================================================
SELECT * FROM (
  SELECT audit_id,
         TO_CHAR(operation_date, 'YYYY-MM-DD HH24:MI:SS') AS changed_at,
         table_name, operation_type, db_user, record_key
  FROM   audit_log
  ORDER  BY audit_id DESC
) WHERE ROWNUM <= 12;

COLUMN old_values FORMAT A90
COLUMN new_values FORMAT A90
SELECT * FROM (
  SELECT audit_id, old_values, new_values
  FROM   audit_log
  WHERE  table_name = 'ACCOUNT' AND operation_type = 'UPDATE'
  ORDER  BY audit_id DESC
) WHERE ROWNUM <= 3;

PROMPT ============================================================
PROMPT TASK 7: balance changes greater than 10,000 (from audit JSON)
PROMPT ============================================================
-- Create a big balance change: 15,000 from account 103 to account 104
EXEC transfer_funds(103, 104, 15000, 'Large transfer 103 to 104');

COLUMN changed_at FORMAT A19
COLUMN account_id FORMAT A10
COLUMN old_balance FORMAT 9999990.99
COLUMN new_balance FORMAT 9999990.99
COLUMN balance_change FORMAT 9999990.99
SELECT audit_id,
       TO_CHAR(operation_date, 'YYYY-MM-DD HH24:MI:SS') AS changed_at,
       record_key AS account_id,
       TO_NUMBER(REGEXP_SUBSTR(old_values, '"BALANCE":(-?[0-9.]+)', 1, 1, NULL, 1)) AS old_balance,
       TO_NUMBER(REGEXP_SUBSTR(new_values, '"BALANCE":(-?[0-9.]+)', 1, 1, NULL, 1)) AS new_balance,
       TO_NUMBER(REGEXP_SUBSTR(new_values, '"BALANCE":(-?[0-9.]+)', 1, 1, NULL, 1))
         - TO_NUMBER(REGEXP_SUBSTR(old_values, '"BALANCE":(-?[0-9.]+)', 1, 1, NULL, 1)) AS balance_change
FROM   audit_log
WHERE  table_name = 'ACCOUNT'
  AND  operation_type = 'UPDATE'
  AND  ABS(
        TO_NUMBER(REGEXP_SUBSTR(new_values, '"BALANCE":(-?[0-9.]+)', 1, 1, NULL, 1))
        - TO_NUMBER(REGEXP_SUBSTR(old_values, '"BALANCE":(-?[0-9.]+)', 1, 1, NULL, 1))
       ) > 10000
ORDER  BY audit_id;
