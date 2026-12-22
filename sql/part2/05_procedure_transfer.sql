-- ============================================================
-- Part 2 - Task 2: transfer money between two accounts
-- Checks:
--   - positive amount
--   - sender account is different from receiver account
--   - sender account exists
--   - receiver account exists
--   - enough balance in the sender account
-- Locks both account rows with SELECT ... FOR UPDATE.
-- To prevent deadlock (task 11) the rows are locked in ascending
-- ACCOUNT_ID order, which is always the same order for every call.
-- Then it updates both balances and inserts one TRANSFER row.
-- Run as homeworku.
-- ============================================================
CREATE OR REPLACE PROCEDURE transfer_funds (
  p_from_account_id IN NUMBER,
  p_to_account_id   IN NUMBER,
  p_amount          IN NUMBER,
  p_description     IN VARCHAR2 DEFAULT NULL
)
IS
  v_count        NUMBER;
  v_first_id     NUMBER;
  v_second_id    NUMBER;
  v_sender_bal   account.balance%TYPE;
BEGIN
  -- 1) Amount check
  IF p_amount IS NULL OR p_amount <= 0 THEN
    RAISE_APPLICATION_ERROR(-20001, 'Transfer amount must be greater than zero.');
  END IF;

  -- 2) Same account check
  IF p_from_account_id = p_to_account_id THEN
    RAISE_APPLICATION_ERROR(-20002, 'Sender and receiver accounts must be different.');
  END IF;

  -- 3) Existence checks (for clear error messages)
  SELECT COUNT(*) INTO v_count FROM account WHERE account_id = p_from_account_id;
  IF v_count = 0 THEN
    RAISE_APPLICATION_ERROR(-20003, 'Sender account ' || p_from_account_id || ' does not exist.');
  END IF;

  SELECT COUNT(*) INTO v_count FROM account WHERE account_id = p_to_account_id;
  IF v_count = 0 THEN
    RAISE_APPLICATION_ERROR(-20005, 'Receiver account ' || p_to_account_id || ' does not exist.');
  END IF;

  -- 4) Lock both accounts in ascending ACCOUNT_ID order (deadlock safe)
  IF p_from_account_id < p_to_account_id THEN
    v_first_id  := p_from_account_id;
    v_second_id := p_to_account_id;
  ELSE
    v_first_id  := p_to_account_id;
    v_second_id := p_from_account_id;
  END IF;

  SELECT balance INTO v_sender_bal
    FROM account
   WHERE account_id = v_first_id
     FOR UPDATE;

  SELECT balance INTO v_sender_bal
    FROM account
   WHERE account_id = v_second_id
     FOR UPDATE;

  -- 5) Sender balance check (after locking)
  SELECT balance INTO v_sender_bal
    FROM account
   WHERE account_id = p_from_account_id;

  IF v_sender_bal < p_amount THEN
    RAISE_APPLICATION_ERROR(-20004,
      'Insufficient balance in account ' || p_from_account_id ||
      '. Balance = ' || v_sender_bal || ', requested = ' || p_amount);
  END IF;

  -- 6) Debit sender, credit receiver
  UPDATE account
     SET balance = balance - p_amount
   WHERE account_id = p_from_account_id;

  UPDATE account
     SET balance = balance + p_amount
   WHERE account_id = p_to_account_id;

  -- 7) Record the movement
  INSERT INTO transaction (transaction_id, transaction_date, transaction_type,
                           amount, description, sender_account_id, receiver_account_id)
  VALUES (seq_transaction.NEXTVAL, SYSDATE, 'TRANSFER', p_amount,
          NVL(p_description, 'Internal transfer'),
          p_from_account_id, p_to_account_id);

  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;      -- release locks and undo the partial work
    RAISE;
END transfer_funds;
/
