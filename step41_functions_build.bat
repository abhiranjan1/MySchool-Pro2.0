@echo off
set LOG=C:\MySchool-Pro2.0\step41_log.txt
cd /d C:\MySchool-Pro2.0\functions
echo === npm run build === > "%LOG%"
call npm run build >> "%LOG%" 2>&1
echo === build exit %ERRORLEVEL% === >> "%LOG%"
echo === DONE === >> "%LOG%"
