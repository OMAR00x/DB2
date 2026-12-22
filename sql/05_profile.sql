-- ============================================================
-- 5) Profile  homeworkpf
--    - change the password every 30 days
--    - lock the account for 1 day after 3 wrong passwords
--    - disconnect an idle session after 15 minutes
--    - max 6 sessions at the same time
--    Run as SYSTEM (or SYSDBA)
-- ============================================================
-- Idle time is a resource limit, it needs RESOURCE_LIMIT = TRUE
ALTER SYSTEM SET RESOURCE_LIMIT = TRUE SCOPE = BOTH;

CREATE PROFILE homeworkpf LIMIT
  PASSWORD_LIFE_TIME     30
  FAILED_LOGIN_ATTEMPTS  3
  PASSWORD_LOCK_TIME     1
  IDLE_TIME              15
  SESSIONS_PER_USER      6;

-- Check the result
COLUMN profile FORMAT A15
COLUMN resource_name FORMAT A25
SELECT profile, resource_name, limit
FROM   dba_profiles
WHERE  profile = 'HOMEWORKPF'
ORDER  BY resource_name;
