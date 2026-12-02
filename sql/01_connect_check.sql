-- 01_connect_check.sql
-- Sanity-check the connection and see what you're running.
-- Connect (after `make connect`):  sql system@localhost:1521/FREEPDB1
-- (SQLcl, SQL Developer, or any Oracle client works; password: make password)

-- Version and edition
SELECT banner_full FROM v$version;

-- Which container am I in? Should be FREEPDB1, not CDB$ROOT.
SELECT sys_context('USERENV', 'CON_NAME')     AS container,
       sys_context('USERENV', 'SESSION_USER') AS db_user,
       sys_context('USERENV', 'SERVER_HOST')  AS host
FROM dual;

-- Free edition limits: ~2 CPU threads, ~2 GB RAM, 12 GB user data.
SELECT name, value FROM v$parameter WHERE name IN ('cpu_count', 'sga_target', 'pga_aggregate_target');

-- Create a practice user so you don't work as SYSTEM.
-- Replace the password below before running (it's a throwaway lab user).
-- CREATE USER lab IDENTIFIED BY "ChangeMe_12345" QUOTA UNLIMITED ON users;
-- GRANT DB_DEVELOPER_ROLE TO lab;
