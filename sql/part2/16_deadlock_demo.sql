-- ============================================================
-- Part 2 - Task 11: concurrency demo (DEADLOCK reproduction)
-- TEST ONLY. This procedure is intentionally WRONG:
-- it locks the sender first, waits, then locks the receiver.
-- Two opposite transfers at the same time then deadlock.
-- The correct procedure is transfer_funds (05_procedure_transfer.sql).
-- Run as homeworku.
-- ============================================================
CREATE OR REPLACE PROCEDURE transfer_funds_unsafe_demo (
  p_from_account_id IN NUMBER,
  p_to_account_id   IN NUMBER,
  p_amount          IN NUMBER
)
IS
  v_balance  account.balance%TYPE;
BEGIN
  -- 1) lock the sender only
  SELECT balance INTO v_balance
    FROM account
   WHERE account_id = p_from_account_id
     FOR UPDATE;

  -- 2) give the other session time to lock the opposite account
  DBMS_LOCK.SLEEP(6);

  -- 3) lock the receiver (here the deadlock happens)
  SELECT balance INTO v_balance
    FROM account
   WHERE account_id = p_to_account_id
     FOR UPDATE;

  SELECT balance INTO v_balance
    FROM account
   WHERE account_id = p_from_account_id;

  IF v_balance < p_amount THEN
    RAISE_APPLICATION_ERROR(-20050, 'Insufficient balance.');
  END IF;

  UPDATE account SET balance = balance - p_amount WHERE account_id = p_from_account_id;
  UPDATE account SET balance = balance + p_amount WHERE account_id = p_to_account_id;

  INSERT INTO transaction (transaction_id, transaction_date, transaction_type, amount,
                           description, sender_account_id, receiver_account_id)
  VALUES (seq_transaction.NEXTVAL, SYSDATE, 'TRANSFER', p_amount,
          'Unsafe concurrency demo', p_from_account_id, p_to_account_id);

  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    RAISE;
END transfer_funds_unsafe_demo;
/
