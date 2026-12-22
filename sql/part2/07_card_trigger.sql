-- ============================================================
-- Part 2 - Task 3: trigger for any card transaction
-- Fires BEFORE INSERT on TRANSACTION when CARD_ID is not NULL.
-- Checks: card exists, card is ACTIVE, card is not expired,
--         card belongs to the sender account, type is WITHDRAWAL.
-- Run as homeworku.
-- ============================================================
CREATE OR REPLACE TRIGGER trg_transaction_card_bi
BEFORE INSERT ON transaction
FOR EACH ROW
WHEN (NEW.card_id IS NOT NULL)
DECLARE
  v_card_account  card.account_id%TYPE;
  v_card_status   card.card_status%TYPE;
  v_expiry        card.expiration_date%TYPE;
BEGIN
  BEGIN
    SELECT account_id, card_status, expiration_date
      INTO v_card_account, v_card_status, v_expiry
      FROM card
     WHERE card_id = :new.card_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20010, 'Card ' || :new.card_id || ' does not exist.');
  END;

  IF v_card_status <> 'ACTIVE' THEN
    RAISE_APPLICATION_ERROR(-20011,
      'Card ' || :new.card_id || ' is not active (status = ' || v_card_status || ').');
  END IF;

  IF v_expiry < SYSDATE THEN
    RAISE_APPLICATION_ERROR(-20012, 'Card ' || :new.card_id || ' is expired.');
  END IF;

  IF :new.transaction_type <> 'WITHDRAWAL' THEN
    RAISE_APPLICATION_ERROR(-20014, 'A card transaction must have type WITHDRAWAL.');
  END IF;

  IF :new.sender_account_id IS NULL OR :new.sender_account_id <> v_card_account THEN
    RAISE_APPLICATION_ERROR(-20013,
      'Card ' || :new.card_id || ' belongs to account ' || v_card_account ||
      ', not to sender account ' || NVL(TO_CHAR(:new.sender_account_id), 'NULL') || '.');
  END IF;
END trg_transaction_card_bi;
/
