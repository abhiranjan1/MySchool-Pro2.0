@echo off
set LOG=C:\MySchool-Pro2.0\step39_log.txt
echo === node/npm version === > "%LOG%"
call node --version >> "%LOG%" 2>&1
call npm --version >> "%LOG%" 2>&1
cd /d C:\MySchool-Pro2.0\functions
echo === npm install === >> "%LOG%"
call npm install >> "%LOG%" 2>&1
echo === npm install exit %ERRORLEVEL% === >> "%LOG%"
echo === npm run build === >> "%LOG%"
call npm run build >> "%LOG%" 2>&1
echo === build exit %ERRORLEVEL% === >> "%LOG%"
echo === DONE === >> "%LOG%"
