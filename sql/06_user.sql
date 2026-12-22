-- ============================================================
-- 6) User  homeworku
--    - default tablespace: homeworkts
--    - quota: 100 MB only on homeworkts
--    - profile: homeworkpf
--    - can connect and create tables only
--    Run as SYSTEM (or SYSDBA)
-- ============================================================
CREATE USER homeworku IDENTIFIED BY "Homework_2026"
  DEFAULT TABLESPACE homeworkts
  TEMPORARY TABLESPACE homeworktemp
  QUOTA 100M ON homeworkts
  PROFILE homeworkpf;

GRANT CREATE SESSION, CREATE TABLE TO homeworku;

-- Check the result
SELECT username, default_tablespace, temporary_tablespace, profile
FROM   dba_users
WHERE  username = 'HOMEWORKU';

SELECT tablespace_name, max_bytes / 1024 / 1024 AS quota_mb
FROM   dba_ts_quotas
WHERE  username = 'HOMEWORKU';

SELECT privilege
FROM   dba_sys_privs
WHERE  grantee = 'HOMEWORKU'
ORDER  BY privilege;
