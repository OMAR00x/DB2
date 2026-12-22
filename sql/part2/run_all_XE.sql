-- ============================================================
-- Part 2 - run everything on Oracle 11g XE (one click)
-- Run as homeworku in SQL Developer: open this file, press F5.
-- It DROPS the Part 2 objects first, then rebuilds them and runs
-- all tests, EXPLAIN PLAN tests and the overdue report.
-- Requirement: 00_grants_homeworku.sql was run once as SYSTEM.
-- Paths are absolute for this computer (D:/DB2/...).
-- ============================================================
@D:/DB2/sql/part2/01_drop_part2.sql
@D:/DB2/sql/part2/02_schema.sql
@D:/DB2/sql/part2/03_seed_data.sql
@D:/DB2/sql/part2/04_function_net_balance.sql
@D:/DB2/sql/part2/05_procedure_transfer.sql
@D:/DB2/sql/part2/06_procedure_card_payment.sql
@D:/DB2/sql/part2/07_card_trigger.sql
@D:/DB2/sql/part2/08_loan_payment_trigger.sql
@D:/DB2/sql/part2/09_view_loan_payments.sql
@D:/DB2/sql/part2/10_package_audit.sql
@D:/DB2/sql/part2/11_audit_triggers_account.sql
@D:/DB2/sql/part2/12b_xe_indexes.sql
@D:/DB2/sql/part2/13_tests.sql
@D:/DB2/sql/part2/14_tuning_task9.sql
@D:/DB2/sql/part2/15_tuning_task10.sql
