-- ============================================================
-- Part 2 - Task 3: card payment procedure
-- A card payment is a WITHDRAWAL on the account linked to the card.
-- It checks the card (exists, ACTIVE, not expired), locks the
-- account, checks the balance, debits it, and inserts a
-- TRANSACTION row with CARD_ID. The trigger trg_transaction_card_bi
-- (07_card_trigger.sql) does the same checks for any direct INSERT.
-- Run as homeworku.
-- ============================================================
CREATE OR REPLACE PROCEDURE process_card_payment (
  p_card_id     IN NUMBER,
  p_amount      IN NUMBER,
  p_description IN VARCHAR2 DEFAULT 'Card payment'
)
IS
  v_account_id  card.account_id%TYPE;
  v_status      card.card_status%TYPE;
  v_expiry      card.expiration_date%TYPE;
  v_balance     account.balance%TYPE;
BEGIN
  IF p_amount IS NULL OR p_amount <= 0 THEN
    RAISE_APPLICATION_ERROR(-20020, 'Payment amount must be greater than zero.');
  END IF;

  BEGIN
    SELECT account_id, card_status, expiration_date
      INTO v_account_id, v_status, v_expiry
      FROM card
     WHERE card_id = p_card_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20024, 'Card ' || p_card_id || ' does not exist.');
  END;

  IF v_status <> 'ACTIVE' THEN
    RAISE_APPLICATION_ERROR(-20021, 'Card ' || p_card_id || ' is not active (status = ' || v_status || ').');
  END IF;

  IF v_expiry < SYSDATE THEN
    RAISE_APPLICATION_ERROR(-20022, 'Card ' || p_card_id || ' is expired.');
  END IF;

  SELECT balance INTO v_balance
    FROM account
   WHERE account_id = v_account_id
     FOR UPDATE;

  IF v_balance < p_amount THEN
    RAISE_APPLICATION_ERROR(-20023,
      'Insufficient balance in card account ' || v_account_id || '.');
  END IF;

  UPDATE account
     SET balance = balance - p_amount
   WHERE account_id = v_account_id;

  INSERT INTO transaction (transaction_id, transaction_date, transaction_type,
                           amount, description, sender_account_id, receiver_account_id,
                           ecustomer_id, card_id, employee_id)
  VALUES (seq_transaction.NEXTVAL, SYSDATE, 'WITHDRAWAL', p_amount,
          p_description, v_account_id, NULL, NULL, p_card_id, NULL);

  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    RAISE;
END process_card_payment;
/
