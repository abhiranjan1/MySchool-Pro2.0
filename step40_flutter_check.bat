@echo off
set LOG=C:\MySchool-Pro2.0\step40_log.txt
cd /d C:\MySchool-Pro2.0
echo === flutter pub get === > "%LOG%"
call flutter pub get >> "%LOG%" 2>&1
echo === pub get exit %ERRORLEVEL% === >> "%LOG%"
echo === flutter analyze === >> "%LOG%"
call flutter analyze >> "%LOG%" 2>&1
echo === analyze exit %ERRORLEVEL% === >> "%LOG%"
echo === DONE === >> "%LOG%"
