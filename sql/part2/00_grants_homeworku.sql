-- ============================================================
-- Part 2 - extra privileges for homeworku
-- Run as SYSTEM (or SYSDBA) BEFORE Part 2 scripts.
-- Part 1 gave homeworku only CREATE SESSION + CREATE TABLE.
-- Part 2 needs PL/SQL objects and a view in the same schema.
-- (CREATE ANY INDEX is already given through homework_role.)
-- ============================================================
GRANT CREATE VIEW, CREATE PROCEDURE, CREATE TRIGGER, CREATE SEQUENCE TO homeworku;

-- Check
SELECT privilege FROM dba_sys_privs
WHERE grantee = 'HOMEWORKU'
ORDER BY privilege;
