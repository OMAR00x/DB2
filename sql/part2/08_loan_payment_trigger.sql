-- ============================================================
-- Part 2 - Task 4: loan payment trigger
-- BEFORE INSERT on LOAN_PAYMENT:
--   - finds the previous remaining balance of the loan
--     (latest payment, or LOAN_AMOUNT if this is the first payment)
--   - sets NEW.remaining_balance = previous - payment_amount
--   - locks the customer's account and deducts payment_amount
--   - checks that the account belongs to the loan's customer
-- Run as homeworku.
-- ============================================================
CREATE OR REPLACE TRIGGER trg_loan_payment_bi
BEFORE INSERT ON loan_payment
FOR EACH ROW
DECLARE
  v_previous      NUMBER;
  v_loan_amount   loan.loan_amount%TYPE;
  v_loan_customer loan.customer_id%TYPE;
  v_balance       account.balance%TYPE;
  v_link_count    NUMBER;
BEGIN
  IF :new.payment_amount IS NULL OR :new.payment_amount <= 0 THEN
    RAISE_APPLICATION_ERROR(-20030, 'Payment amount must be greater than zero.');
  END IF;

  -- Loan must exist
  BEGIN
    SELECT loan_amount, customer_id
      INTO v_loan_amount, v_loan_customer
      FROM loan
     WHERE loan_id = :new.loan_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20036, 'Loan ' || :new.loan_id || ' does not exist.');
  END;

  -- Customer must be the loan owner
  IF :new.customer_id IS NULL THEN
    :new.customer_id := v_loan_customer;
  ELSIF :new.customer_id <> v_loan_customer THEN
    RAISE_APPLICATION_ERROR(-20035, 'Customer does not match the owner of the loan.');
  END IF;

  -- Account must belong to the customer
  SELECT COUNT(*)
    INTO v_link_count
    FROM customer_account
   WHERE customer_id = :new.customer_id
     AND account_id  = :new.account_id;
  IF v_link_count = 0 THEN
    RAISE_APPLICATION_ERROR(-20034,
      'Account ' || :new.account_id || ' does not belong to customer ' || :new.customer_id || '.');
  END IF;

  IF :new.payment_date IS NULL THEN
    :new.payment_date := SYSDATE;
  END IF;

  -- Previous remaining balance
  BEGIN
    SELECT remaining_balance
      INTO v_previous
      FROM (SELECT remaining_balance
              FROM loan_payment
             WHERE loan_id = :new.loan_id
             ORDER BY payment_date DESC, payment_id DESC)
     WHERE ROWNUM = 1;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      v_previous := v_loan_amount;
  END;

  IF :new.payment_amount > v_previous THEN
    RAISE_APPLICATION_ERROR(-20031,
      'Payment amount ' || :new.payment_amount || ' exceeds remaining loan balance ' || v_previous || '.');
  END IF;

  -- Automatic remaining balance
  :new.remaining_balance := v_previous - :new.payment_amount;

  IF :new.payment_status IS NULL THEN
    :new.payment_status := 'COMPLETED';
  END IF;

  -- Deduct the payment from the customer's account
  BEGIN
    SELECT balance
      INTO v_balance
      FROM account
     WHERE account_id = :new.account_id
       FOR UPDATE;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20032, 'Account ' || :new.account_id || ' does not exist.');
  END;

  IF v_balance < :new.payment_amount THEN
    RAISE_APPLICATION_ERROR(-20033,
      'Insufficient balance in account ' || :new.account_id ||
      '. Balance = ' || v_balance || ', payment = ' || :new.payment_amount);
  END IF;

  UPDATE account
     SET balance = balance - :new.payment_amount
   WHERE account_id = :new.account_id;
END trg_loan_payment_bi;
/
