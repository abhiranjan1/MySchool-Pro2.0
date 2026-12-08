@echo off
cd /d C:\MySchool-Pro2.0\functions
call npm run build > C:\MySchool-Pro2.0\step92_log.txt 2>&1
echo DONE_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step92_log.txt
