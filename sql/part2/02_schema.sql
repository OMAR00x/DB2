-- ============================================================
-- Part 2 - Bank Management System schema
-- Run as homeworku in SQL Developer.
-- Tables follow the project diagram (page 3):
--   Branch, Employee, Customer, Customer_Account, Account, Card,
--   Loan, Loan_Payment, External_Customer, Transaction
-- Plus the audit table: Audit_Log
-- ============================================================
SET DEFINE OFF;

-- ---------- Branch ----------
CREATE TABLE branch (
  branch_id    NUMBER(10)    PRIMARY KEY,
  branch_code  VARCHAR2(20)  NOT NULL UNIQUE,
  address      VARCHAR2(200),
  phone        VARCHAR2(30)
);

-- ---------- Employee ----------
CREATE TABLE employee (
  employee_id  NUMBER(10)    PRIMARY KEY,
  first_name   VARCHAR2(50)  NOT NULL,
  last_name    VARCHAR2(50)  NOT NULL,
  position     VARCHAR2(50),
  branch_id    NUMBER(10)    NOT NULL,
  CONSTRAINT fk_employee_branch FOREIGN KEY (branch_id) REFERENCES branch (branch_id)
);

-- ---------- Customer ----------
CREATE TABLE customer (
  customer_id    NUMBER(10)    PRIMARY KEY,
  first_name     VARCHAR2(50)  NOT NULL,
  last_name      VARCHAR2(50)  NOT NULL,
  date_of_birth  DATE,
  address        VARCHAR2(200),
  phone          VARCHAR2(30),
  email          VARCHAR2(100),
  CONSTRAINT uq_customer_email UNIQUE (email)
);

-- ---------- Account ----------
CREATE TABLE account (
  account_id      NUMBER(10)    PRIMARY KEY,
  account_number  VARCHAR2(30)  NOT NULL UNIQUE,
  account_type    VARCHAR2(20)  NOT NULL,
  balance         NUMBER(15,2)  DEFAULT 0 NOT NULL,
  opening_date    DATE          NOT NULL,
  branch_id       NUMBER(10)    NOT NULL,
  CONSTRAINT ck_account_type    CHECK (account_type IN ('CURRENT','SAVINGS','BUSINESS')),
  CONSTRAINT ck_account_balance CHECK (balance >= 0),
  CONSTRAINT fk_account_branch  FOREIGN KEY (branch_id) REFERENCES branch (branch_id)
);

-- ---------- Customer_Account (many-to-many) ----------
CREATE TABLE customer_account (
  customer_id      NUMBER(10)   NOT NULL,
  account_id       NUMBER(10)   NOT NULL,
  ownership_share  NUMBER(5,2)  NOT NULL,
  CONSTRAINT pk_customer_account PRIMARY KEY (customer_id, account_id),
  CONSTRAINT ck_customer_account_share CHECK (ownership_share > 0 AND ownership_share <= 100),
  CONSTRAINT fk_ca_customer FOREIGN KEY (customer_id) REFERENCES customer (customer_id),
  CONSTRAINT fk_ca_account  FOREIGN KEY (account_id)  REFERENCES account (account_id)
);

-- ---------- Card ----------
CREATE TABLE card (
  card_id          NUMBER(10)    PRIMARY KEY,
  card_number      VARCHAR2(20)  NOT NULL UNIQUE,
  card_type        VARCHAR2(20)  NOT NULL,
  expiration_date  DATE          NOT NULL,
  cvv_code         CHAR(3)       NOT NULL,
  issue_date       DATE          NOT NULL,
  card_status      VARCHAR2(15)  DEFAULT 'ACTIVE' NOT NULL,
  account_id       NUMBER(10)    NOT NULL,
  customer_id      NUMBER(10)    NOT NULL,
  CONSTRAINT ck_card_type   CHECK (card_type IN ('DEBIT','CREDIT')),
  CONSTRAINT ck_card_status CHECK (card_status IN ('ACTIVE','BLOCKED','EXPIRED')),
  CONSTRAINT fk_card_account  FOREIGN KEY (account_id)  REFERENCES account (account_id),
  CONSTRAINT fk_card_customer FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
);

-- ---------- Loan ----------
CREATE TABLE loan (
  loan_id          NUMBER(10)    PRIMARY KEY,
  loan_amount      NUMBER(15,2)  NOT NULL,
  interest_rate    NUMBER(5,2)   NOT NULL,
  term             NUMBER(4)     NOT NULL,
  application_date DATE          NOT NULL,
  approval_status  VARCHAR2(15)  NOT NULL,
  customer_id      NUMBER(10)    NOT NULL,
  CONSTRAINT ck_loan_amount CHECK (loan_amount > 0),
  CONSTRAINT ck_loan_status CHECK (approval_status IN ('PENDING','APPROVED','REJECTED','CLOSED')),
  CONSTRAINT fk_loan_customer FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
);

-- ---------- Loan_Payment ----------
CREATE TABLE loan_payment (
  payment_id            NUMBER(10)    PRIMARY KEY,
  loan_id               NUMBER(10)    NOT NULL,
  customer_id           NUMBER(10)    NOT NULL,
  account_id            NUMBER(10)    NOT NULL,
  payment_date          DATE          NOT NULL,
  payment_amount        NUMBER(15,2)  NOT NULL,
  remaining_balance     NUMBER(15,2)  NOT NULL,
  payment_status        VARCHAR2(20)  NOT NULL,
  late_fee              NUMBER(15,2),
  account_cut_off_date  DATE,
  CONSTRAINT ck_lp_amount CHECK (payment_amount > 0),
  CONSTRAINT ck_lp_status CHECK (payment_status IN ('COMPLETED','PENDING','LATE','FAILED')),
  CONSTRAINT fk_lp_loan     FOREIGN KEY (loan_id)     REFERENCES loan (loan_id),
  CONSTRAINT fk_lp_customer FOREIGN KEY (customer_id) REFERENCES customer (customer_id),
  CONSTRAINT fk_lp_account  FOREIGN KEY (account_id)  REFERENCES account (account_id)
);

-- ---------- External_Customer ----------
CREATE TABLE external_customer (
  ecustomer_id    NUMBER(10)    PRIMARY KEY,
  first_name      VARCHAR2(50)  NOT NULL,
  last_name       VARCHAR2(50)  NOT NULL,
  bank_name       VARCHAR2(100) NOT NULL,
  iban_number     VARCHAR2(34)  NOT NULL,
  account_number  VARCHAR2(30)  NOT NULL
);

-- ---------- Transaction ----------
CREATE TABLE transaction (
  transaction_id      NUMBER(10)    PRIMARY KEY,
  transaction_date    DATE          NOT NULL,
  transaction_type    VARCHAR2(20)  NOT NULL,
  amount              NUMBER(15,2)  NOT NULL,
  description         VARCHAR2(200),
  sender_account_id   NUMBER(10),
  receiver_account_id NUMBER(10),
  ecustomer_id        NUMBER(10),
  card_id             NUMBER(10),
  employee_id         NUMBER(10),
  CONSTRAINT ck_transaction_type CHECK (transaction_type IN ('WITHDRAWAL','TRANSFER','DEPOSIT')),
  CONSTRAINT ck_transaction_amount CHECK (amount > 0),
  CONSTRAINT fk_tr_sender    FOREIGN KEY (sender_account_id)   REFERENCES account (account_id),
  CONSTRAINT fk_tr_receiver  FOREIGN KEY (receiver_account_id) REFERENCES account (account_id),
  CONSTRAINT fk_tr_ecustomer FOREIGN KEY (ecustomer_id)        REFERENCES external_customer (ecustomer_id),
  CONSTRAINT fk_tr_card      FOREIGN KEY (card_id)             REFERENCES card (card_id),
  CONSTRAINT fk_tr_employee  FOREIGN KEY (employee_id)         REFERENCES employee (employee_id)
);

-- ---------- Audit_Log (task 6) ----------
-- Oracle 11g has no JSON data type. JSON text is stored in CLOB columns.
CREATE TABLE audit_log (
  audit_id        NUMBER(12)    PRIMARY KEY,
  table_name      VARCHAR2(30)  NOT NULL,
  operation_type  VARCHAR2(10)  NOT NULL,
  operation_date  TIMESTAMP     DEFAULT SYSTIMESTAMP NOT NULL,
  db_user         VARCHAR2(30)  NOT NULL,
  record_key      VARCHAR2(100),
  old_values      CLOB,
  new_values      CLOB,
  CONSTRAINT ck_audit_operation CHECK (operation_type IN ('INSERT','UPDATE','DELETE'))
);

-- ---------- Sequences for new rows ----------
CREATE SEQUENCE seq_branch       START WITH 1000 NOCACHE;
CREATE SEQUENCE seq_employee     START WITH 1000 NOCACHE;
CREATE SEQUENCE seq_customer     START WITH 1000 NOCACHE;
CREATE SEQUENCE seq_account      START WITH 1000 NOCACHE;
CREATE SEQUENCE seq_card         START WITH 1000 NOCACHE;
CREATE SEQUENCE seq_loan         START WITH 1000 NOCACHE;
CREATE SEQUENCE seq_loan_payment START WITH 20000 NOCACHE;
CREATE SEQUENCE seq_transaction  START WITH 1000 NOCACHE;
CREATE SEQUENCE seq_ecustomer    START WITH 1000 NOCACHE;
CREATE SEQUENCE seq_audit        START WITH 1 NOCACHE;

-- Check: 11 tables
SELECT table_name FROM user_tables ORDER BY table_name;
