-- ============================================================
-- OPTIONAL: remove ALL Part 1 objects.
-- Run as SYSTEM (or SYSDBA) in SQL*Plus / SQL Developer.
-- WARNING: this deletes user homeworku and all Part 2 tables too.
-- Use it only when you want to run Part 1 scripts from zero.
-- After this script run: 01_tablespace.sql ... 09_backup.sql
-- ============================================================
BEGIN
  FOR u IN (SELECT username FROM dba_users WHERE username = 'HOMEWORKU') LOOP
    EXECUTE IMMEDIATE 'DROP USER homeworku CASCADE';
  END LOOP;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP ROLE homework_role';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP PROFILE homeworkpf';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

-- Put the default temporary tablespace back to TEMP first
ALTER DATABASE DEFAULT TEMPORARY TABLESPACE temp;

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLESPACE homeworktemp INCLUDING CONTENTS AND DATAFILES';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLESPACE homeworkts INCLUDING CONTENTS AND DATAFILES';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP DIRECTORY backup_dir';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

ALTER SYSTEM SET RESOURCE_LIMIT = FALSE SCOPE = BOTH;
