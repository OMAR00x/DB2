@echo off
rem Starts Oracle services (asks for admin) and then opens SQL Developer.
powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-WindowStyle','Hidden','-File','D:\DB2\scripts\open_sql_developer.ps1'"
