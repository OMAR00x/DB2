-- ============================================================
-- 2) Check the control files before the database opens (MOUNT stage)
--    Control files are named by the parameter CONTROL_FILES.
--    The instance reads them in NOMOUNT, then opens them in MOUNT.
--    These commands are for SYSDBA (sqlplus):
--
--      STARTUP NOMOUNT;
--      SHOW PARAMETER control_files;
--
--      ALTER DATABASE MOUNT;      -- instance opens the control files
--      SELECT name, status, is_recovery_dest_file,
--             block_size, file_size_blks
--      FROM   v$controlfile;
--
--    Content of the control file as text (OS command, SQL*Plus):
--      HOST strings D:\University\oraclexe\app\oracle\oradata\XE\CONTROL.DBF
--
--    Or ask Oracle to write it as a readable trace file:
--      ALTER DATABASE BACKUP CONTROLFILE TO TRACE
--        AS 'D:\DB2\backup\controlfile_trace.sql';
--
--    The queries below work in MOUNT and OPEN state, as SYSTEM.
-- ============================================================
COLUMN name FORMAT A60
SELECT name, status, is_recovery_dest_file, block_size, file_size_blks
FROM   v$controlfile;

COLUMN type FORMAT A40
SELECT type, records_total, records_used
FROM   v$controlfile_record_section
ORDER  BY type;

SHOW PARAMETER control_files
