-- ============================================================
-- Part 2 - Task 1: customer net balance function
-- net balance = (customer share of all account balances)
--             - (total remaining unpaid balance of his APPROVED loans)
-- "share" uses CUSTOMER_ACCOUNT.OWNERSHIP_SHARE (percent).
-- For a loan, the remaining balance is the value in the latest
-- LOAN_PAYMENT row. If the loan has no payment, it is LOAN_AMOUNT.
-- Run as homeworku.
-- ============================================================
CREATE OR REPLACE FUNCTION fn_customer_net_balance (p_customer_id IN NUMBER)
  RETURN NUMBER
IS
  v_total_balance    NUMBER := 0;
  v_total_remaining  NUMBER := 0;
  v_remaining        NUMBER;
BEGIN
  -- 1) Sum of the customer's share of all account balances
  SELECT NVL(SUM(a.balance * ca.ownership_share / 100), 0)
    INTO v_total_balance
    FROM customer_account ca
    JOIN account a ON a.account_id = ca.account_id
   WHERE ca.customer_id = p_customer_id;

  -- 2) Sum of the remaining balance of all approved loans
  FOR r IN (SELECT loan_id, loan_amount
              FROM loan
             WHERE customer_id = p_customer_id
               AND approval_status = 'APPROVED') LOOP
    BEGIN
      SELECT remaining_balance
        INTO v_remaining
        FROM (SELECT remaining_balance
                FROM loan_payment
               WHERE loan_id = r.loan_id
               ORDER BY payment_date DESC, payment_id DESC)
       WHERE ROWNUM = 1;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        v_remaining := r.loan_amount;   -- no payment yet
    END;
    v_total_remaining := v_total_remaining + NVL(v_remaining, r.loan_amount);
  END LOOP;

  RETURN ROUND(v_total_balance - v_total_remaining, 2);
END fn_customer_net_balance;
/

-- Test: customer id, full name, and net balance
SELECT c.customer_id,
       c.first_name || ' ' || c.last_name AS full_name,
       fn_customer_net_balance(c.customer_id) AS net_balance
FROM   customer c
ORDER  BY c.customer_id;
