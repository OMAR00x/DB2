-- ============================================================
-- Part 2 - sample data for the Bank Management System
-- Run as homeworku, AFTER 02_schema.sql and BEFORE triggers.
-- Data is generated with PL/SQL loops so it is easy to repeat.
--   accounts 101 and 102 are used in task 11 (concurrency).
--   loans 1..50 are APPROVED and have about 9,500 payments.
-- ============================================================
SET DEFINE OFF;

-- ---------- Branches ----------
INSERT INTO branch VALUES (1, 'BR-DAM', 'Damascus - Mazzeh', '011-1111111');
INSERT INTO branch VALUES (2, 'BR-ALP', 'Aleppo - Jamiliyeh', '021-2222222');
INSERT INTO branch VALUES (3, 'BR-HMS', 'Homs - Old City', '031-3333333');
INSERT INTO branch VALUES (4, 'BR-LTK', 'Latakia - Corniche', '041-4444444');
INSERT INTO branch VALUES (5, 'BR-HMA', 'Hama - Assi Square', '033-5555555');

-- ---------- Employees (15) ----------
BEGIN
  FOR i IN 1..15 LOOP
    INSERT INTO employee (employee_id, first_name, last_name, position, branch_id)
    VALUES (i,
      CASE MOD(i-1,6) WHEN 0 THEN 'Khaled' WHEN 1 THEN 'Rania' WHEN 2 THEN 'Youssef'
                      WHEN 3 THEN 'Hala'   WHEN 4 THEN 'Tarek' ELSE 'Maya' END,
      CASE MOD(i-1,4) WHEN 0 THEN 'Nasser' WHEN 1 THEN 'Khatib'
                      WHEN 2 THEN 'Sleiman' ELSE 'Darwish' END,
      CASE MOD(i-1,3) WHEN 0 THEN 'TELLER' WHEN 1 THEN 'LOAN_OFFICER' ELSE 'MANAGER' END,
      MOD(i-1,5)+1);
  END LOOP;
END;
/

-- ---------- Customers (40) ----------
BEGIN
  FOR i IN 1..40 LOOP
    INSERT INTO customer (customer_id, first_name, last_name, date_of_birth, address, phone, email)
    VALUES (i,
      CASE MOD(i-1,10) WHEN 0 THEN 'Ahmad' WHEN 1 THEN 'Omar' WHEN 2 THEN 'Sara'
                       WHEN 3 THEN 'Lina'  WHEN 4 THEN 'Nour' WHEN 5 THEN 'Khaled'
                       WHEN 6 THEN 'Hala'  WHEN 7 THEN 'Youssef' WHEN 8 THEN 'Rania'
                       ELSE 'Maya' END,
      CASE MOD(i-1,5) WHEN 0 THEN 'Alhassan' WHEN 1 THEN 'Khatib'
                      WHEN 2 THEN 'Haddad'   WHEN 3 THEN 'Sleiman' ELSE 'Nasser' END,
      DATE '1980-01-01' + MOD(i*37, 8000),
      'Address ' || i || ', Syria',
      '09' || LPAD(10000000 + i*137, 8, '0'),
      LOWER(CASE MOD(i-1,10) WHEN 0 THEN 'Ahmad' WHEN 1 THEN 'Omar' WHEN 2 THEN 'Sara'
                             WHEN 3 THEN 'Lina'  WHEN 4 THEN 'Nour' WHEN 5 THEN 'Khaled'
                             WHEN 6 THEN 'Hala'  WHEN 7 THEN 'Youssef' WHEN 8 THEN 'Rania'
                             ELSE 'Maya' END)
        || '.' || LOWER(CASE MOD(i-1,5) WHEN 0 THEN 'Alhassan' WHEN 1 THEN 'Khatib'
                                        WHEN 2 THEN 'Haddad'   WHEN 3 THEN 'Sleiman' ELSE 'Nasser' END)
        || i || '@bank.com');
  END LOOP;
END;
/

-- ---------- Accounts (60: account_id 101 .. 160) ----------
BEGIN
  FOR i IN 1..60 LOOP
    INSERT INTO account (account_id, account_number, account_type, balance, opening_date, branch_id)
    VALUES (100 + i,
      'ACC' || LPAD(100 + i, 8, '0'),
      CASE MOD(i,3) WHEN 0 THEN 'SAVINGS' WHEN 1 THEN 'CURRENT' ELSE 'BUSINESS' END,
      CASE 100 + i
        WHEN 101 THEN 6000
        WHEN 102 THEN 4000
        WHEN 103 THEN 50000
        WHEN 104 THEN 20000
        WHEN 105 THEN 8000
        WHEN 106 THEN 12000
        WHEN 107 THEN 3000
        WHEN 108 THEN 25000
        WHEN 109 THEN 9000
        WHEN 110 THEN 15000
        ELSE 2000 + MOD(i*317, 18000)
      END,
      TRUNC(SYSDATE) - i*25,
      MOD(i-1,5)+1);
  END LOOP;
END;
/

-- ---------- Customer_Account (each account has an owner; some are shared) ----------
BEGIN
  FOR i IN 1..60 LOOP
    IF i BETWEEN 41 AND 50 THEN
      -- shared account: two customers, 60% and 40%
      INSERT INTO customer_account (customer_id, account_id, ownership_share)
      VALUES (MOD(i-1,40)+1, 100+i, 60);
      INSERT INTO customer_account (customer_id, account_id, ownership_share)
      VALUES (MOD(MOD(i-1,40)+1, 40)+1, 100+i, 40);
    ELSE
      INSERT INTO customer_account (customer_id, account_id, ownership_share)
      VALUES (MOD(i-1,40)+1, 100+i, 100);
    END IF;
  END LOOP;
END;
/

-- ---------- Cards (40) ----------
BEGIN
  FOR i IN 1..40 LOOP
    INSERT INTO card (card_id, card_number, card_type, expiration_date, cvv_code,
                      issue_date, card_status, account_id, customer_id)
    VALUES (i,
      '4000' || LPAD(i, 12, '0'),
      CASE WHEN MOD(i,2)=0 THEN 'CREDIT' ELSE 'DEBIT' END,
      CASE WHEN MOD(i,10)=0 THEN TRUNC(SYSDATE)-30 ELSE TRUNC(SYSDATE)+700 END,
      LPAD(MOD(i*37, 1000), 3, '0'),
      TRUNC(SYSDATE) - 800,
      CASE WHEN MOD(i,10)=0 THEN 'EXPIRED'
           WHEN MOD(i,9)=0  THEN 'BLOCKED'
           ELSE 'ACTIVE' END,
      100+i,
      MOD(i-1,40)+1);
  END LOOP;
END;
/

-- ---------- Loans (60; 1..50 APPROVED, 51..55 PENDING, 56..60 REJECTED) ----------
BEGIN
  FOR i IN 1..60 LOOP
    INSERT INTO loan (loan_id, loan_amount, interest_rate, term, application_date,
                      approval_status, customer_id)
    VALUES (i,
      CASE WHEN i <= 50 THEN 50000 ELSE 20000 + i*1000 END,
      4.5 + MOD(i,6)*0.75,
      CASE MOD(i,3) WHEN 0 THEN 36 WHEN 1 THEN 48 ELSE 60 END,
      TRUNC(SYSDATE) - (300 + i*5),
      CASE WHEN i <= 50 THEN 'APPROVED' WHEN i <= 55 THEN 'PENDING' ELSE 'REJECTED' END,
      MOD(i-1,40)+1);
  END LOOP;
END;
/

-- ---------- Loan_Payment (about 9,500 rows for loans 1..50) ----------
-- payment amount = 200, remaining = 50000 - k*200
-- every 20th payment starting at 15 is LATE with a positive late_fee
DECLARE
  v_pay_id  NUMBER := 0;
  v_count   NUMBER;
  v_fee     NUMBER;
  v_status  VARCHAR2(20);
  v_pdate   DATE;
  v_cust    NUMBER;
BEGIN
  FOR l IN 1..50 LOOP
    v_count := 180 + MOD(l, 21);
    v_cust  := MOD(l-1, 40) + 1;
    FOR k IN 1..v_count LOOP
      v_pay_id := v_pay_id + 1;
      v_pdate  := TRUNC(SYSDATE) - (v_count - k) * 7;
      IF MOD(k, 20) = 15 THEN
        v_fee    := 50 + MOD(l*7 + k, 8) * 25;
        v_status := 'LATE';
      ELSE
        v_fee    := NULL;
        v_status := 'COMPLETED';
      END IF;
      INSERT INTO loan_payment (payment_id, loan_id, customer_id, account_id,
                                payment_date, payment_amount, remaining_balance,
                                payment_status, late_fee, account_cut_off_date)
      VALUES (v_pay_id, l, v_cust, 100 + v_cust, v_pdate, 200,
              50000 - k*200, v_status, v_fee, v_pdate + 30);
    END LOOP;
  END LOOP;
END;
/

-- ---------- External_Customer (10) ----------
BEGIN
  FOR i IN 1..10 LOOP
    INSERT INTO external_customer (ecustomer_id, first_name, last_name, bank_name, iban_number, account_number)
    VALUES (i,
      CASE MOD(i,5) WHEN 0 THEN 'Sami' WHEN 1 THEN 'Rami' WHEN 2 THEN 'Dana' WHEN 3 THEN 'Mona' ELSE 'Fadi' END,
      CASE MOD(i,3) WHEN 0 THEN 'Yousef' WHEN 1 THEN 'Karam' ELSE 'Ayoub' END,
      CASE MOD(i,4) WHEN 0 THEN 'Bank of Syria' WHEN 1 THEN 'Commercial Bank of Syria'
                    WHEN 2 THEN 'Arab Bank' ELSE 'Byblos Bank' END,
      'SY' || LPAD(i*123456789, 22, '0'),
      'EXT' || LPAD(i, 10, '0'));
  END LOOP;
END;
/

-- ---------- Transaction (200 historical rows) ----------
BEGIN
  FOR i IN 1..200 LOOP
    IF MOD(i,3) = 0 THEN
      -- WITHDRAWAL (some with a card; cards 1..8 are ACTIVE on accounts 101..108)
      INSERT INTO transaction (transaction_id, transaction_date, transaction_type, amount,
                               description, sender_account_id, receiver_account_id,
                               ecustomer_id, card_id, employee_id)
      VALUES (i, TRUNC(SYSDATE) - (200-i),
              'WITHDRAWAL',
              CASE WHEN MOD(i,10)=0 THEN 15000+i*5 WHEN MOD(i,7)=0 THEN 9000 ELSE 100+i*37 END,
              'Seed withdrawal ' || i,
              CASE WHEN MOD(i,4)=0 THEN 100 + MOD(i-1,8) + 1 ELSE 101 + MOD(i,40) END,
              NULL, NULL,
              CASE WHEN MOD(i,4)=0 THEN MOD(i-1,8) + 1 ELSE NULL END,
              MOD(i,15)+1);
    ELSIF MOD(i,3) = 1 THEN
      -- DEPOSIT
      INSERT INTO transaction (transaction_id, transaction_date, transaction_type, amount,
                               description, sender_account_id, receiver_account_id,
                               ecustomer_id, card_id, employee_id)
      VALUES (i, TRUNC(SYSDATE) - (200-i),
              'DEPOSIT',
              CASE WHEN MOD(i,10)=0 THEN 15000+i*5 WHEN MOD(i,7)=0 THEN 9000 ELSE 100+i*37 END,
              'Seed deposit ' || i,
              NULL, 101 + MOD(i,40), NULL, NULL, MOD(i,15)+1);
    ELSE
      -- TRANSFER
      INSERT INTO transaction (transaction_id, transaction_date, transaction_type, amount,
                               description, sender_account_id, receiver_account_id,
                               ecustomer_id, card_id, employee_id)
      VALUES (i, TRUNC(SYSDATE) - (200-i),
              'TRANSFER',
              CASE WHEN MOD(i,10)=0 THEN 15000+i*5 WHEN MOD(i,7)=0 THEN 9000 ELSE 100+i*37 END,
              'Seed transfer ' || i,
              101 + MOD(i,40), 101 + MOD(i+5,40),
              CASE WHEN MOD(i,4)=0 THEN MOD(i,10)+1 ELSE NULL END,
              NULL, MOD(i,15)+1);
    END IF;
  END LOOP;
END;
/

COMMIT;

-- Check row counts
SELECT 'BRANCH' t, COUNT(*) n FROM branch UNION ALL
SELECT 'EMPLOYEE', COUNT(*) FROM employee UNION ALL
SELECT 'CUSTOMER', COUNT(*) FROM customer UNION ALL
SELECT 'ACCOUNT', COUNT(*) FROM account UNION ALL
SELECT 'CUSTOMER_ACCOUNT', COUNT(*) FROM customer_account UNION ALL
SELECT 'CARD', COUNT(*) FROM card UNION ALL
SELECT 'LOAN', COUNT(*) FROM loan UNION ALL
SELECT 'LOAN_PAYMENT', COUNT(*) FROM loan_payment UNION ALL
SELECT 'EXTERNAL_CUSTOMER', COUNT(*) FROM external_customer UNION ALL
SELECT 'TRANSACTION', COUNT(*) FROM transaction;
