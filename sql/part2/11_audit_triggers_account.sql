-- ============================================================
-- Part 2 - Task 6: audit triggers for all business tables
-- Each trigger writes OLD and NEW values as JSON text into AUDIT_LOG
-- for INSERT, UPDATE and DELETE. DB_USER = the connected account.
-- Triggers are created AFTER the sample data, so the seed data is
-- not logged.
-- Run as homeworku.
-- ============================================================

-- ---------- ACCOUNT (the main example asked in the project) ----------
CREATE OR REPLACE TRIGGER trg_audit_account
AFTER INSERT OR UPDATE OR DELETE ON account
FOR EACH ROW
DECLARE
  v_old CLOB;
  v_new CLOB;
  v_key VARCHAR2(100);
BEGIN
  IF INSERTING THEN
    v_key := TO_CHAR(:new.account_id);
    v_new := '{"ACCOUNT_ID":'      || audit_pkg.json_num(:new.account_id) ||
             ',"ACCOUNT_NUMBER":'  || audit_pkg.json_str(:new.account_number) ||
             ',"ACCOUNT_TYPE":'    || audit_pkg.json_str(:new.account_type) ||
             ',"BALANCE":'         || audit_pkg.json_num(:new.balance) ||
             ',"OPENING_DATE":'    || audit_pkg.json_date(:new.opening_date) ||
             ',"BRANCH_ID":'       || audit_pkg.json_num(:new.branch_id) || '}';
    audit_pkg.log_change('ACCOUNT', 'INSERT', v_key, NULL, v_new);
  ELSIF UPDATING THEN
    v_key := TO_CHAR(:old.account_id);
    v_old := '{"ACCOUNT_ID":'      || audit_pkg.json_num(:old.account_id) ||
             ',"ACCOUNT_NUMBER":'  || audit_pkg.json_str(:old.account_number) ||
             ',"ACCOUNT_TYPE":'    || audit_pkg.json_str(:old.account_type) ||
             ',"BALANCE":'         || audit_pkg.json_num(:old.balance) ||
             ',"OPENING_DATE":'    || audit_pkg.json_date(:old.opening_date) ||
             ',"BRANCH_ID":'       || audit_pkg.json_num(:old.branch_id) || '}';
    v_new := '{"ACCOUNT_ID":'      || audit_pkg.json_num(:new.account_id) ||
             ',"ACCOUNT_NUMBER":'  || audit_pkg.json_str(:new.account_number) ||
             ',"ACCOUNT_TYPE":'    || audit_pkg.json_str(:new.account_type) ||
             ',"BALANCE":'         || audit_pkg.json_num(:new.balance) ||
             ',"OPENING_DATE":'    || audit_pkg.json_date(:new.opening_date) ||
             ',"BRANCH_ID":'       || audit_pkg.json_num(:new.branch_id) || '}';
    audit_pkg.log_change('ACCOUNT', 'UPDATE', v_key, v_old, v_new);
  ELSE
    v_key := TO_CHAR(:old.account_id);
    v_old := '{"ACCOUNT_ID":'      || audit_pkg.json_num(:old.account_id) ||
             ',"ACCOUNT_NUMBER":'  || audit_pkg.json_str(:old.account_number) ||
             ',"ACCOUNT_TYPE":'    || audit_pkg.json_str(:old.account_type) ||
             ',"BALANCE":'         || audit_pkg.json_num(:old.balance) ||
             ',"OPENING_DATE":'    || audit_pkg.json_date(:old.opening_date) ||
             ',"BRANCH_ID":'       || audit_pkg.json_num(:old.branch_id) || '}';
    audit_pkg.log_change('ACCOUNT', 'DELETE', v_key, v_old, NULL);
  END IF;
END trg_audit_account;
/

-- ---------- BRANCH ----------
CREATE OR REPLACE TRIGGER trg_audit_branch
AFTER INSERT OR UPDATE OR DELETE ON branch
FOR EACH ROW
DECLARE
  v_old CLOB; v_new CLOB; v_key VARCHAR2(100);
BEGIN
  IF INSERTING THEN
    v_key := TO_CHAR(:new.branch_id);
    v_new := '{"BRANCH_ID":'   || audit_pkg.json_num(:new.branch_id) ||
             ',"BRANCH_CODE":' || audit_pkg.json_str(:new.branch_code) ||
             ',"ADDRESS":'     || audit_pkg.json_str(:new.address) ||
             ',"PHONE":'       || audit_pkg.json_str(:new.phone) || '}';
    audit_pkg.log_change('BRANCH', 'INSERT', v_key, NULL, v_new);
  ELSIF UPDATING THEN
    v_key := TO_CHAR(:old.branch_id);
    v_old := '{"BRANCH_ID":'   || audit_pkg.json_num(:old.branch_id) ||
             ',"BRANCH_CODE":' || audit_pkg.json_str(:old.branch_code) ||
             ',"ADDRESS":'     || audit_pkg.json_str(:old.address) ||
             ',"PHONE":'       || audit_pkg.json_str(:old.phone) || '}';
    v_new := '{"BRANCH_ID":'   || audit_pkg.json_num(:new.branch_id) ||
             ',"BRANCH_CODE":' || audit_pkg.json_str(:new.branch_code) ||
             ',"ADDRESS":'     || audit_pkg.json_str(:new.address) ||
             ',"PHONE":'       || audit_pkg.json_str(:new.phone) || '}';
    audit_pkg.log_change('BRANCH', 'UPDATE', v_key, v_old, v_new);
  ELSE
    v_key := TO_CHAR(:old.branch_id);
    v_old := '{"BRANCH_ID":'   || audit_pkg.json_num(:old.branch_id) ||
             ',"BRANCH_CODE":' || audit_pkg.json_str(:old.branch_code) ||
             ',"ADDRESS":'     || audit_pkg.json_str(:old.address) ||
             ',"PHONE":'       || audit_pkg.json_str(:old.phone) || '}';
    audit_pkg.log_change('BRANCH', 'DELETE', v_key, v_old, NULL);
  END IF;
END trg_audit_branch;
/

-- ---------- EMPLOYEE ----------
CREATE OR REPLACE TRIGGER trg_audit_employee
AFTER INSERT OR UPDATE OR DELETE ON employee
FOR EACH ROW
DECLARE
  v_old CLOB; v_new CLOB; v_key VARCHAR2(100);
BEGIN
  IF INSERTING THEN
    v_key := TO_CHAR(:new.employee_id);
    v_new := '{"EMPLOYEE_ID":' || audit_pkg.json_num(:new.employee_id) ||
             ',"FIRST_NAME":'  || audit_pkg.json_str(:new.first_name) ||
             ',"LAST_NAME":'   || audit_pkg.json_str(:new.last_name) ||
             ',"POSITION":'    || audit_pkg.json_str(:new.position) ||
             ',"BRANCH_ID":'   || audit_pkg.json_num(:new.branch_id) || '}';
    audit_pkg.log_change('EMPLOYEE', 'INSERT', v_key, NULL, v_new);
  ELSIF UPDATING THEN
    v_key := TO_CHAR(:old.employee_id);
    v_old := '{"EMPLOYEE_ID":' || audit_pkg.json_num(:old.employee_id) ||
             ',"FIRST_NAME":'  || audit_pkg.json_str(:old.first_name) ||
             ',"LAST_NAME":'   || audit_pkg.json_str(:old.last_name) ||
             ',"POSITION":'    || audit_pkg.json_str(:old.position) ||
             ',"BRANCH_ID":'   || audit_pkg.json_num(:old.branch_id) || '}';
    v_new := '{"EMPLOYEE_ID":' || audit_pkg.json_num(:new.employee_id) ||
             ',"FIRST_NAME":'  || audit_pkg.json_str(:new.first_name) ||
             ',"LAST_NAME":'   || audit_pkg.json_str(:new.last_name) ||
             ',"POSITION":'    || audit_pkg.json_str(:new.position) ||
             ',"BRANCH_ID":'   || audit_pkg.json_num(:new.branch_id) || '}';
    audit_pkg.log_change('EMPLOYEE', 'UPDATE', v_key, v_old, v_new);
  ELSE
    v_key := TO_CHAR(:old.employee_id);
    v_old := '{"EMPLOYEE_ID":' || audit_pkg.json_num(:old.employee_id) ||
             ',"FIRST_NAME":'  || audit_pkg.json_str(:old.first_name) ||
             ',"LAST_NAME":'   || audit_pkg.json_str(:old.last_name) ||
             ',"POSITION":'    || audit_pkg.json_str(:old.position) ||
             ',"BRANCH_ID":'   || audit_pkg.json_num(:old.branch_id) || '}';
    audit_pkg.log_change('EMPLOYEE', 'DELETE', v_key, v_old, NULL);
  END IF;
END trg_audit_employee;
/

-- ---------- CUSTOMER ----------
CREATE OR REPLACE TRIGGER trg_audit_customer
AFTER INSERT OR UPDATE OR DELETE ON customer
FOR EACH ROW
DECLARE
  v_old CLOB; v_new CLOB; v_key VARCHAR2(100);
BEGIN
  IF INSERTING THEN
    v_key := TO_CHAR(:new.customer_id);
    v_new := '{"CUSTOMER_ID":'   || audit_pkg.json_num(:new.customer_id) ||
             ',"FIRST_NAME":'    || audit_pkg.json_str(:new.first_name) ||
             ',"LAST_NAME":'     || audit_pkg.json_str(:new.last_name) ||
             ',"DATE_OF_BIRTH":' || audit_pkg.json_date(:new.date_of_birth) ||
             ',"ADDRESS":'       || audit_pkg.json_str(:new.address) ||
             ',"PHONE":'         || audit_pkg.json_str(:new.phone) ||
             ',"EMAIL":'         || audit_pkg.json_str(:new.email) || '}';
    audit_pkg.log_change('CUSTOMER', 'INSERT', v_key, NULL, v_new);
  ELSIF UPDATING THEN
    v_key := TO_CHAR(:old.customer_id);
    v_old := '{"CUSTOMER_ID":'   || audit_pkg.json_num(:old.customer_id) ||
             ',"FIRST_NAME":'    || audit_pkg.json_str(:old.first_name) ||
             ',"LAST_NAME":'     || audit_pkg.json_str(:old.last_name) ||
             ',"DATE_OF_BIRTH":' || audit_pkg.json_date(:old.date_of_birth) ||
             ',"ADDRESS":'       || audit_pkg.json_str(:old.address) ||
             ',"PHONE":'         || audit_pkg.json_str(:old.phone) ||
             ',"EMAIL":'         || audit_pkg.json_str(:old.email) || '}';
    v_new := '{"CUSTOMER_ID":'   || audit_pkg.json_num(:new.customer_id) ||
             ',"FIRST_NAME":'    || audit_pkg.json_str(:new.first_name) ||
             ',"LAST_NAME":'     || audit_pkg.json_str(:new.last_name) ||
             ',"DATE_OF_BIRTH":' || audit_pkg.json_date(:new.date_of_birth) ||
             ',"ADDRESS":'       || audit_pkg.json_str(:new.address) ||
             ',"PHONE":'         || audit_pkg.json_str(:new.phone) ||
             ',"EMAIL":'         || audit_pkg.json_str(:new.email) || '}';
    audit_pkg.log_change('CUSTOMER', 'UPDATE', v_key, v_old, v_new);
  ELSE
    v_key := TO_CHAR(:old.customer_id);
    v_old := '{"CUSTOMER_ID":'   || audit_pkg.json_num(:old.customer_id) ||
             ',"FIRST_NAME":'    || audit_pkg.json_str(:old.first_name) ||
             ',"LAST_NAME":'     || audit_pkg.json_str(:old.last_name) ||
             ',"DATE_OF_BIRTH":' || audit_pkg.json_date(:old.date_of_birth) ||
             ',"ADDRESS":'       || audit_pkg.json_str(:old.address) ||
             ',"PHONE":'         || audit_pkg.json_str(:old.phone) ||
             ',"EMAIL":'         || audit_pkg.json_str(:old.email) || '}';
    audit_pkg.log_change('CUSTOMER', 'DELETE', v_key, v_old, NULL);
  END IF;
END trg_audit_customer;
/

-- ---------- CUSTOMER_ACCOUNT ----------
CREATE OR REPLACE TRIGGER trg_audit_customer_account
AFTER INSERT OR UPDATE OR DELETE ON customer_account
FOR EACH ROW
DECLARE
  v_old CLOB; v_new CLOB; v_key VARCHAR2(100);
BEGIN
  IF INSERTING THEN
    v_key := :new.customer_id || '-' || :new.account_id;
    v_new := '{"CUSTOMER_ID":'     || audit_pkg.json_num(:new.customer_id) ||
             ',"ACCOUNT_ID":'      || audit_pkg.json_num(:new.account_id) ||
             ',"OWNERSHIP_SHARE":' || audit_pkg.json_num(:new.ownership_share) || '}';
    audit_pkg.log_change('CUSTOMER_ACCOUNT', 'INSERT', v_key, NULL, v_new);
  ELSIF UPDATING THEN
    v_key := :old.customer_id || '-' || :old.account_id;
    v_old := '{"CUSTOMER_ID":'     || audit_pkg.json_num(:old.customer_id) ||
             ',"ACCOUNT_ID":'      || audit_pkg.json_num(:old.account_id) ||
             ',"OWNERSHIP_SHARE":' || audit_pkg.json_num(:old.ownership_share) || '}';
    v_new := '{"CUSTOMER_ID":'     || audit_pkg.json_num(:new.customer_id) ||
             ',"ACCOUNT_ID":'      || audit_pkg.json_num(:new.account_id) ||
             ',"OWNERSHIP_SHARE":' || audit_pkg.json_num(:new.ownership_share) || '}';
    audit_pkg.log_change('CUSTOMER_ACCOUNT', 'UPDATE', v_key, v_old, v_new);
  ELSE
    v_key := :old.customer_id || '-' || :old.account_id;
    v_old := '{"CUSTOMER_ID":'     || audit_pkg.json_num(:old.customer_id) ||
             ',"ACCOUNT_ID":'      || audit_pkg.json_num(:old.account_id) ||
             ',"OWNERSHIP_SHARE":' || audit_pkg.json_num(:old.ownership_share) || '}';
    audit_pkg.log_change('CUSTOMER_ACCOUNT', 'DELETE', v_key, v_old, NULL);
  END IF;
END trg_audit_customer_account;
/

-- ---------- CARD ----------
CREATE OR REPLACE TRIGGER trg_audit_card
AFTER INSERT OR UPDATE OR DELETE ON card
FOR EACH ROW
DECLARE
  v_old CLOB; v_new CLOB; v_key VARCHAR2(100);
BEGIN
  IF INSERTING THEN
    v_key := TO_CHAR(:new.card_id);
    v_new := '{"CARD_ID":'         || audit_pkg.json_num(:new.card_id) ||
             ',"CARD_NUMBER":'     || audit_pkg.json_str(:new.card_number) ||
             ',"CARD_TYPE":'       || audit_pkg.json_str(:new.card_type) ||
             ',"EXPIRATION_DATE":' || audit_pkg.json_date(:new.expiration_date) ||
             ',"CVV_CODE":'        || audit_pkg.json_str(:new.cvv_code) ||
             ',"ISSUE_DATE":'      || audit_pkg.json_date(:new.issue_date) ||
             ',"CARD_STATUS":'     || audit_pkg.json_str(:new.card_status) ||
             ',"ACCOUNT_ID":'      || audit_pkg.json_num(:new.account_id) ||
             ',"CUSTOMER_ID":'     || audit_pkg.json_num(:new.customer_id) || '}';
    audit_pkg.log_change('CARD', 'INSERT', v_key, NULL, v_new);
  ELSIF UPDATING THEN
    v_key := TO_CHAR(:old.card_id);
    v_old := '{"CARD_ID":'         || audit_pkg.json_num(:old.card_id) ||
             ',"CARD_NUMBER":'     || audit_pkg.json_str(:old.card_number) ||
             ',"CARD_TYPE":'       || audit_pkg.json_str(:old.card_type) ||
             ',"EXPIRATION_DATE":' || audit_pkg.json_date(:old.expiration_date) ||
             ',"CVV_CODE":'        || audit_pkg.json_str(:old.cvv_code) ||
             ',"ISSUE_DATE":'      || audit_pkg.json_date(:old.issue_date) ||
             ',"CARD_STATUS":'     || audit_pkg.json_str(:old.card_status) ||
             ',"ACCOUNT_ID":'      || audit_pkg.json_num(:old.account_id) ||
             ',"CUSTOMER_ID":'     || audit_pkg.json_num(:old.customer_id) || '}';
    v_new := '{"CARD_ID":'         || audit_pkg.json_num(:new.card_id) ||
             ',"CARD_NUMBER":'     || audit_pkg.json_str(:new.card_number) ||
             ',"CARD_TYPE":'       || audit_pkg.json_str(:new.card_type) ||
             ',"EXPIRATION_DATE":' || audit_pkg.json_date(:new.expiration_date) ||
             ',"CVV_CODE":'        || audit_pkg.json_str(:new.cvv_code) ||
             ',"ISSUE_DATE":'      || audit_pkg.json_date(:new.issue_date) ||
             ',"CARD_STATUS":'     || audit_pkg.json_str(:new.card_status) ||
             ',"ACCOUNT_ID":'      || audit_pkg.json_num(:new.account_id) ||
             ',"CUSTOMER_ID":'     || audit_pkg.json_num(:new.customer_id) || '}';
    audit_pkg.log_change('CARD', 'UPDATE', v_key, v_old, v_new);
  ELSE
    v_key := TO_CHAR(:old.card_id);
    v_old := '{"CARD_ID":'         || audit_pkg.json_num(:old.card_id) ||
             ',"CARD_NUMBER":'     || audit_pkg.json_str(:old.card_number) ||
             ',"CARD_TYPE":'       || audit_pkg.json_str(:old.card_type) ||
             ',"EXPIRATION_DATE":' || audit_pkg.json_date(:old.expiration_date) ||
             ',"CVV_CODE":'        || audit_pkg.json_str(:old.cvv_code) ||
             ',"ISSUE_DATE":'      || audit_pkg.json_date(:old.issue_date) ||
             ',"CARD_STATUS":'     || audit_pkg.json_str(:old.card_status) ||
             ',"ACCOUNT_ID":'      || audit_pkg.json_num(:old.account_id) ||
             ',"CUSTOMER_ID":'     || audit_pkg.json_num(:old.customer_id) || '}';
    audit_pkg.log_change('CARD', 'DELETE', v_key, v_old, NULL);
  END IF;
END trg_audit_card;
/

-- ---------- LOAN ----------
CREATE OR REPLACE TRIGGER trg_audit_loan
AFTER INSERT OR UPDATE OR DELETE ON loan
FOR EACH ROW
DECLARE
  v_old CLOB; v_new CLOB; v_key VARCHAR2(100);
BEGIN
  IF INSERTING THEN
    v_key := TO_CHAR(:new.loan_id);
    v_new := '{"LOAN_ID":'          || audit_pkg.json_num(:new.loan_id) ||
             ',"LOAN_AMOUNT":'      || audit_pkg.json_num(:new.loan_amount) ||
             ',"INTEREST_RATE":'    || audit_pkg.json_num(:new.interest_rate) ||
             ',"TERM":'             || audit_pkg.json_num(:new.term) ||
             ',"APPLICATION_DATE":' || audit_pkg.json_date(:new.application_date) ||
             ',"APPROVAL_STATUS":'  || audit_pkg.json_str(:new.approval_status) ||
             ',"CUSTOMER_ID":'      || audit_pkg.json_num(:new.customer_id) || '}';
    audit_pkg.log_change('LOAN', 'INSERT', v_key, NULL, v_new);
  ELSIF UPDATING THEN
    v_key := TO_CHAR(:old.loan_id);
    v_old := '{"LOAN_ID":'          || audit_pkg.json_num(:old.loan_id) ||
             ',"LOAN_AMOUNT":'      || audit_pkg.json_num(:old.loan_amount) ||
             ',"INTEREST_RATE":'    || audit_pkg.json_num(:old.interest_rate) ||
             ',"TERM":'             || audit_pkg.json_num(:old.term) ||
             ',"APPLICATION_DATE":' || audit_pkg.json_date(:old.application_date) ||
             ',"APPROVAL_STATUS":'  || audit_pkg.json_str(:old.approval_status) ||
             ',"CUSTOMER_ID":'      || audit_pkg.json_num(:old.customer_id) || '}';
    v_new := '{"LOAN_ID":'          || audit_pkg.json_num(:new.loan_id) ||
             ',"LOAN_AMOUNT":'      || audit_pkg.json_num(:new.loan_amount) ||
             ',"INTEREST_RATE":'    || audit_pkg.json_num(:new.interest_rate) ||
             ',"TERM":'             || audit_pkg.json_num(:new.term) ||
             ',"APPLICATION_DATE":' || audit_pkg.json_date(:new.application_date) ||
             ',"APPROVAL_STATUS":'  || audit_pkg.json_str(:new.approval_status) ||
             ',"CUSTOMER_ID":'      || audit_pkg.json_num(:new.customer_id) || '}';
    audit_pkg.log_change('LOAN', 'UPDATE', v_key, v_old, v_new);
  ELSE
    v_key := TO_CHAR(:old.loan_id);
    v_old := '{"LOAN_ID":'          || audit_pkg.json_num(:old.loan_id) ||
             ',"LOAN_AMOUNT":'      || audit_pkg.json_num(:old.loan_amount) ||
             ',"INTEREST_RATE":'    || audit_pkg.json_num(:old.interest_rate) ||
             ',"TERM":'             || audit_pkg.json_num(:old.term) ||
             ',"APPLICATION_DATE":' || audit_pkg.json_date(:old.application_date) ||
             ',"APPROVAL_STATUS":'  || audit_pkg.json_str(:old.approval_status) ||
             ',"CUSTOMER_ID":'      || audit_pkg.json_num(:old.customer_id) || '}';
    audit_pkg.log_change('LOAN', 'DELETE', v_key, v_old, NULL);
  END IF;
END trg_audit_loan;
/

-- ---------- LOAN_PAYMENT ----------
CREATE OR REPLACE TRIGGER trg_audit_loan_payment
AFTER INSERT OR UPDATE OR DELETE ON loan_payment
FOR EACH ROW
DECLARE
  v_old CLOB; v_new CLOB; v_key VARCHAR2(100);
BEGIN
  IF INSERTING THEN
    v_key := TO_CHAR(:new.payment_id);
    v_new := '{"PAYMENT_ID":'            || audit_pkg.json_num(:new.payment_id) ||
             ',"LOAN_ID":'               || audit_pkg.json_num(:new.loan_id) ||
             ',"CUSTOMER_ID":'           || audit_pkg.json_num(:new.customer_id) ||
             ',"ACCOUNT_ID":'            || audit_pkg.json_num(:new.account_id) ||
             ',"PAYMENT_DATE":'          || audit_pkg.json_date(:new.payment_date) ||
             ',"PAYMENT_AMOUNT":'        || audit_pkg.json_num(:new.payment_amount) ||
             ',"REMAINING_BALANCE":'     || audit_pkg.json_num(:new.remaining_balance) ||
             ',"PAYMENT_STATUS":'        || audit_pkg.json_str(:new.payment_status) ||
             ',"LATE_FEE":'              || audit_pkg.json_num(:new.late_fee) ||
             ',"ACCOUNT_CUT_OFF_DATE":'  || audit_pkg.json_date(:new.account_cut_off_date) || '}';
    audit_pkg.log_change('LOAN_PAYMENT', 'INSERT', v_key, NULL, v_new);
  ELSIF UPDATING THEN
    v_key := TO_CHAR(:old.payment_id);
    v_old := '{"PAYMENT_ID":'            || audit_pkg.json_num(:old.payment_id) ||
             ',"LOAN_ID":'               || audit_pkg.json_num(:old.loan_id) ||
             ',"CUSTOMER_ID":'           || audit_pkg.json_num(:old.customer_id) ||
             ',"ACCOUNT_ID":'            || audit_pkg.json_num(:old.account_id) ||
             ',"PAYMENT_DATE":'          || audit_pkg.json_date(:old.payment_date) ||
             ',"PAYMENT_AMOUNT":'        || audit_pkg.json_num(:old.payment_amount) ||
             ',"REMAINING_BALANCE":'     || audit_pkg.json_num(:old.remaining_balance) ||
             ',"PAYMENT_STATUS":'        || audit_pkg.json_str(:old.payment_status) ||
             ',"LATE_FEE":'              || audit_pkg.json_num(:old.late_fee) ||
             ',"ACCOUNT_CUT_OFF_DATE":'  || audit_pkg.json_date(:old.account_cut_off_date) || '}';
    v_new := '{"PAYMENT_ID":'            || audit_pkg.json_num(:new.payment_id) ||
             ',"LOAN_ID":'               || audit_pkg.json_num(:new.loan_id) ||
             ',"CUSTOMER_ID":'           || audit_pkg.json_num(:new.customer_id) ||
             ',"ACCOUNT_ID":'            || audit_pkg.json_num(:new.account_id) ||
             ',"PAYMENT_DATE":'          || audit_pkg.json_date(:new.payment_date) ||
             ',"PAYMENT_AMOUNT":'        || audit_pkg.json_num(:new.payment_amount) ||
             ',"REMAINING_BALANCE":'     || audit_pkg.json_num(:new.remaining_balance) ||
             ',"PAYMENT_STATUS":'        || audit_pkg.json_str(:new.payment_status) ||
             ',"LATE_FEE":'              || audit_pkg.json_num(:new.late_fee) ||
             ',"ACCOUNT_CUT_OFF_DATE":'  || audit_pkg.json_date(:new.account_cut_off_date) || '}';
    audit_pkg.log_change('LOAN_PAYMENT', 'UPDATE', v_key, v_old, v_new);
  ELSE
    v_key := TO_CHAR(:old.payment_id);
    v_old := '{"PAYMENT_ID":'            || audit_pkg.json_num(:old.payment_id) ||
             ',"LOAN_ID":'               || audit_pkg.json_num(:old.loan_id) ||
             ',"CUSTOMER_ID":'           || audit_pkg.json_num(:old.customer_id) ||
             ',"ACCOUNT_ID":'            || audit_pkg.json_num(:old.account_id) ||
             ',"PAYMENT_DATE":'          || audit_pkg.json_date(:old.payment_date) ||
             ',"PAYMENT_AMOUNT":'        || audit_pkg.json_num(:old.payment_amount) ||
             ',"REMAINING_BALANCE":'     || audit_pkg.json_num(:old.remaining_balance) ||
             ',"PAYMENT_STATUS":'        || audit_pkg.json_str(:old.payment_status) ||
             ',"LATE_FEE":'              || audit_pkg.json_num(:old.late_fee) ||
             ',"ACCOUNT_CUT_OFF_DATE":'  || audit_pkg.json_date(:old.account_cut_off_date) || '}';
    audit_pkg.log_change('LOAN_PAYMENT', 'DELETE', v_key, v_old, NULL);
  END IF;
END trg_audit_loan_payment;
/

-- ---------- EXTERNAL_CUSTOMER ----------
CREATE OR REPLACE TRIGGER trg_audit_external_customer
AFTER INSERT OR UPDATE OR DELETE ON external_customer
FOR EACH ROW
DECLARE
  v_old CLOB; v_new CLOB; v_key VARCHAR2(100);
BEGIN
  IF INSERTING THEN
    v_key := TO_CHAR(:new.ecustomer_id);
    v_new := '{"ECUSTOMER_ID":'  || audit_pkg.json_num(:new.ecustomer_id) ||
             ',"FIRST_NAME":'    || audit_pkg.json_str(:new.first_name) ||
             ',"LAST_NAME":'     || audit_pkg.json_str(:new.last_name) ||
             ',"BANK_NAME":'     || audit_pkg.json_str(:new.bank_name) ||
             ',"IBAN_NUMBER":'   || audit_pkg.json_str(:new.iban_number) ||
             ',"ACCOUNT_NUMBER":'|| audit_pkg.json_str(:new.account_number) || '}';
    audit_pkg.log_change('EXTERNAL_CUSTOMER', 'INSERT', v_key, NULL, v_new);
  ELSIF UPDATING THEN
    v_key := TO_CHAR(:old.ecustomer_id);
    v_old := '{"ECUSTOMER_ID":'  || audit_pkg.json_num(:old.ecustomer_id) ||
             ',"FIRST_NAME":'    || audit_pkg.json_str(:old.first_name) ||
             ',"LAST_NAME":'     || audit_pkg.json_str(:old.last_name) ||
             ',"BANK_NAME":'     || audit_pkg.json_str(:old.bank_name) ||
             ',"IBAN_NUMBER":'   || audit_pkg.json_str(:old.iban_number) ||
             ',"ACCOUNT_NUMBER":'|| audit_pkg.json_str(:old.account_number) || '}';
    v_new := '{"ECUSTOMER_ID":'  || audit_pkg.json_num(:new.ecustomer_id) ||
             ',"FIRST_NAME":'    || audit_pkg.json_str(:new.first_name) ||
             ',"LAST_NAME":'     || audit_pkg.json_str(:new.last_name) ||
             ',"BANK_NAME":'     || audit_pkg.json_str(:new.bank_name) ||
             ',"IBAN_NUMBER":'   || audit_pkg.json_str(:new.iban_number) ||
             ',"ACCOUNT_NUMBER":'|| audit_pkg.json_str(:new.account_number) || '}';
    audit_pkg.log_change('EXTERNAL_CUSTOMER', 'UPDATE', v_key, v_old, v_new);
  ELSE
    v_key := TO_CHAR(:old.ecustomer_id);
    v_old := '{"ECUSTOMER_ID":'  || audit_pkg.json_num(:old.ecustomer_id) ||
             ',"FIRST_NAME":'    || audit_pkg.json_str(:old.first_name) ||
             ',"LAST_NAME":'     || audit_pkg.json_str(:old.last_name) ||
             ',"BANK_NAME":'     || audit_pkg.json_str(:old.bank_name) ||
             ',"IBAN_NUMBER":'   || audit_pkg.json_str(:old.iban_number) ||
             ',"ACCOUNT_NUMBER":'|| audit_pkg.json_str(:old.account_number) || '}';
    audit_pkg.log_change('EXTERNAL_CUSTOMER', 'DELETE', v_key, v_old, NULL);
  END IF;
END trg_audit_external_customer;
/

-- ---------- TRANSACTION ----------
CREATE OR REPLACE TRIGGER trg_audit_transaction
AFTER INSERT OR UPDATE OR DELETE ON transaction
FOR EACH ROW
DECLARE
  v_old CLOB; v_new CLOB; v_key VARCHAR2(100);
BEGIN
  IF INSERTING THEN
    v_key := TO_CHAR(:new.transaction_id);
    v_new := '{"TRANSACTION_ID":'      || audit_pkg.json_num(:new.transaction_id) ||
             ',"TRANSACTION_DATE":'    || audit_pkg.json_date(:new.transaction_date) ||
             ',"TRANSACTION_TYPE":'    || audit_pkg.json_str(:new.transaction_type) ||
             ',"AMOUNT":'              || audit_pkg.json_num(:new.amount) ||
             ',"DESCRIPTION":'         || audit_pkg.json_str(:new.description) ||
             ',"SENDER_ACCOUNT_ID":'   || audit_pkg.json_num(:new.sender_account_id) ||
             ',"RECEIVER_ACCOUNT_ID":' || audit_pkg.json_num(:new.receiver_account_id) ||
             ',"ECUSTOMER_ID":'        || audit_pkg.json_num(:new.ecustomer_id) ||
             ',"CARD_ID":'             || audit_pkg.json_num(:new.card_id) ||
             ',"EMPLOYEE_ID":'         || audit_pkg.json_num(:new.employee_id) || '}';
    audit_pkg.log_change('TRANSACTION', 'INSERT', v_key, NULL, v_new);
  ELSIF UPDATING THEN
    v_key := TO_CHAR(:old.transaction_id);
    v_old := '{"TRANSACTION_ID":'      || audit_pkg.json_num(:old.transaction_id) ||
             ',"TRANSACTION_DATE":'    || audit_pkg.json_date(:old.transaction_date) ||
             ',"TRANSACTION_TYPE":'    || audit_pkg.json_str(:old.transaction_type) ||
             ',"AMOUNT":'              || audit_pkg.json_num(:old.amount) ||
             ',"DESCRIPTION":'         || audit_pkg.json_str(:old.description) ||
             ',"SENDER_ACCOUNT_ID":'   || audit_pkg.json_num(:old.sender_account_id) ||
             ',"RECEIVER_ACCOUNT_ID":' || audit_pkg.json_num(:old.receiver_account_id) ||
             ',"ECUSTOMER_ID":'        || audit_pkg.json_num(:old.ecustomer_id) ||
             ',"CARD_ID":'             || audit_pkg.json_num(:old.card_id) ||
             ',"EMPLOYEE_ID":'         || audit_pkg.json_num(:old.employee_id) || '}';
    v_new := '{"TRANSACTION_ID":'      || audit_pkg.json_num(:new.transaction_id) ||
             ',"TRANSACTION_DATE":'    || audit_pkg.json_date(:new.transaction_date) ||
             ',"TRANSACTION_TYPE":'    || audit_pkg.json_str(:new.transaction_type) ||
             ',"AMOUNT":'              || audit_pkg.json_num(:new.amount) ||
             ',"DESCRIPTION":'         || audit_pkg.json_str(:new.description) ||
             ',"SENDER_ACCOUNT_ID":'   || audit_pkg.json_num(:new.sender_account_id) ||
             ',"RECEIVER_ACCOUNT_ID":' || audit_pkg.json_num(:new.receiver_account_id) ||
             ',"ECUSTOMER_ID":'        || audit_pkg.json_num(:new.ecustomer_id) ||
             ',"CARD_ID":'             || audit_pkg.json_num(:new.card_id) ||
             ',"EMPLOYEE_ID":'         || audit_pkg.json_num(:new.employee_id) || '}';
    audit_pkg.log_change('TRANSACTION', 'UPDATE', v_key, v_old, v_new);
  ELSE
    v_key := TO_CHAR(:old.transaction_id);
    v_old := '{"TRANSACTION_ID":'      || audit_pkg.json_num(:old.transaction_id) ||
             ',"TRANSACTION_DATE":'    || audit_pkg.json_date(:old.transaction_date) ||
             ',"TRANSACTION_TYPE":'    || audit_pkg.json_str(:old.transaction_type) ||
             ',"AMOUNT":'              || audit_pkg.json_num(:old.amount) ||
             ',"DESCRIPTION":'         || audit_pkg.json_str(:old.description) ||
             ',"SENDER_ACCOUNT_ID":'   || audit_pkg.json_num(:old.sender_account_id) ||
             ',"RECEIVER_ACCOUNT_ID":' || audit_pkg.json_num(:old.receiver_account_id) ||
             ',"ECUSTOMER_ID":'        || audit_pkg.json_num(:old.ecustomer_id) ||
             ',"CARD_ID":'             || audit_pkg.json_num(:old.card_id) ||
             ',"EMPLOYEE_ID":'         || audit_pkg.json_num(:old.employee_id) || '}';
    audit_pkg.log_change('TRANSACTION', 'DELETE', v_key, v_old, NULL);
  END IF;
END trg_audit_transaction;
/
