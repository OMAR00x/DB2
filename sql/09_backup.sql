-- ============================================================
-- 9) Backup all objects of user homeworku (schema) + log file
--    Part A: one time, run as SYSTEM (or SYSDBA)
-- ============================================================
CREATE OR REPLACE DIRECTORY backup_dir AS 'D:\DB2\backup';

GRANT READ, WRITE ON DIRECTORY backup_dir TO system;

-- Part B: run in Windows command line (cmd), not in SQL Developer:
--
--   set ORACLE_HOME=D:\University\oraclexe\app\oracle\product\11.2.0\server
--   set ORACLE_SID=XE
--   %ORACLE_HOME%\bin\expdp.exe system/<PASSWORD>@xe ^
--       SCHEMAS=homeworku ^
--       DIRECTORY=backup_dir ^
--       DUMPFILE=homeworku_%date:~-4%%date:~4,2%%date:~7,2%.dmp ^
--       LOGFILE=homeworku_backup.log
--
-- The dump file and the log file are written to D:\DB2\backup
-- If you do not have the SYSTEM password, run expdp from cmd as:
--   expdp.exe ""/ as sysdba"" SCHEMAS=homeworku DIRECTORY=backup_dir
--       DUMPFILE=homeworku.dmp LOGFILE=homeworku_backup.log
--
-- To restore later (impdp):
--   impdp system/<PASSWORD>@xe SCHEMAS=homeworku DIRECTORY=backup_dir
--       DUMPFILE=homeworku_YYYYMMDD.dmp LOGFILE=homeworku_restore.log
-- ============================================================
