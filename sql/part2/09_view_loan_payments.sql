-- ============================================================
-- Part 2 - Task 5: composite view over Customer, Loan, Loan_Payment
-- + INSTEAD OF INSERT trigger.
-- A multi-table view is not directly insertable, so the INSTEAD OF
-- trigger redirects an INSERT on the view to LOAN_PAYMENT.
-- The BEFORE INSERT trigger trg_loan_payment_bi (task 4) then
-- calculates REMAINING_BALANCE and deducts the payment from the
-- customer's account. (One place for the business rule.)
-- Run as homeworku.
-- ============================================================
CREATE OR REPLACE VIEW vw_loan_payments AS
SELECT c.customer_id,
       c.first_name || ' ' || c.last_name AS customer_name,
       l.loan_id,
       l.loan_amount,
       l.approval_status,
       lp.payment_id,
       lp.account_id,
       lp.payment_date,
       lp.payment_amount,
       lp.remaining_balance,
       lp.payment_status,
       lp.late_fee,
       lp.account_cut_off_date
FROM   customer c
JOIN   loan l          ON l.customer_id = c.customer_id
LEFT JOIN loan_payment lp ON lp.loan_id = l.loan_id;

CREATE OR REPLACE TRIGGER trg_vw_loan_payments_ins
INSTEAD OF INSERT ON vw_loan_payments
FOR EACH ROW
DECLARE
  v_customer_id loan.customer_id%TYPE;
  v_account_id  loan_payment.account_id%TYPE;
BEGIN
  IF :new.loan_id IS NULL THEN
    RAISE_APPLICATION_ERROR(-20040, 'LOAN_ID is required to insert a payment through the view.');
  END IF;

  IF :new.payment_amount IS NULL OR :new.payment_amount <= 0 THEN
    RAISE_APPLICATION_ERROR(-20041, 'PAYMENT_AMOUNT must be greater than zero.');
  END IF;

  -- The owner of the loan
  BEGIN
    SELECT customer_id INTO v_customer_id
      FROM loan
     WHERE loan_id = :new.loan_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20042, 'Loan ' || :new.loan_id || ' does not exist.');
  END;

  -- Use the given account, or the customer's first account
  v_account_id := :new.account_id;
  IF v_account_id IS NULL THEN
    BEGIN
      SELECT account_id
        INTO v_account_id
        FROM (SELECT account_id
                FROM customer_account
               WHERE customer_id = v_customer_id
               ORDER BY account_id)
       WHERE ROWNUM = 1;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20043, 'No account found for customer ' || v_customer_id || '.');
    END;
  END IF;

  -- Redirect the insert to the base table.
  -- REMAINING_BALANCE is set by trg_loan_payment_bi.
  INSERT INTO loan_payment (payment_id, loan_id, customer_id, account_id,
                            payment_date, payment_amount, remaining_balance,
                            payment_status, late_fee, account_cut_off_date)
  VALUES (seq_loan_payment.NEXTVAL, :new.loan_id, v_customer_id, v_account_id,
          NVL(:new.payment_date, SYSDATE), :new.payment_amount, 0,
          NVL(:new.payment_status, 'COMPLETED'), :new.late_fee,
          NVL(:new.account_cut_off_date, SYSDATE + 30));
END trg_vw_loan_payments_ins;
/
