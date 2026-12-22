-- ============================================================
-- 8) Force a log switch + show the redo log files state
--    Run as SYSTEM (or SYSDBA)
-- ============================================================
ALTER SYSTEM SWITCH LOGFILE;
ALTER SYSTEM CHECKPOINT;

COLUMN status FORMAT A12
SELECT group#, thread#, sequence#, ROUND(bytes / 1024 / 1024) AS size_mb,
       members, archived, status, first_time
FROM   v$log
ORDER  BY group#;

SELECT group#, status, type, member
FROM   v$logfile
ORDER  BY group#;

-- Current log sequence number
SELECT thread#, sequence# AS current_sequence
FROM   v$thread;
