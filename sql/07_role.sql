-- ============================================================
-- 7) Role  homework_role
--    - connect to the database
--    - create indexes
--    - read and DML on one table of another account
--      (example: MYUSER.EMP, change it to your table if needed)
--    Run as SYSTEM (or SYSDBA)
-- ============================================================
CREATE ROLE homework_role;

GRANT CREATE SESSION TO homework_role;

-- Oracle 11g rejects: GRANT CREATE INDEX TO homework_role (ORA-00990).
-- A role can get CREATE ANY INDEX instead (index in any schema).
GRANT CREATE ANY INDEX TO homework_role;

-- Object privileges on a table of another account
GRANT SELECT, INSERT, UPDATE, DELETE ON myuser.emp TO homework_role;

GRANT homework_role TO homeworku;

-- Check the result
SELECT granted_role FROM dba_role_privs WHERE grantee = 'HOMEWORKU';

SELECT privilege FROM dba_sys_privs WHERE grantee = 'HOMEWORK_ROLE';

SELECT owner, table_name, privilege
FROM   dba_tab_privs
WHERE  grantee = 'HOMEWORK_ROLE';

-- ------------------------------------------------------------
-- Test the privileges: open a NEW connection as homeworku
-- and run these statements (one by one):
-- ------------------------------------------------------------
-- 1. connect + create table  (must work)
--    CREATE TABLE t_test (id NUMBER PRIMARY KEY, name VARCHAR2(50));
-- 2. create index            (must work)
--    CREATE INDEX ix_t_test ON t_test(name);
-- 3. select from the other account's table (must work)
--    SELECT * FROM myuser.emp;
-- 4. insert into that table               (must work)
--    INSERT INTO myuser.emp (empno, ename) VALUES (9999, 'TEST');
--    ROLLBACK;
-- 5. drop the test table
--    DROP TABLE t_test PURGE;
-- 6. forbidden action (must FAIL with ORA-01031):
--    CREATE VIEW v_test AS SELECT * FROM myuser.emp;
--    DROP ANY TABLE  -> not granted
