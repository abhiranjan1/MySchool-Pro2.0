@echo off
set LOG=C:\MySchool-Pro2.0\step37_log.txt
cd /d C:\MySchool-Pro2.0
echo === flutter pub get === > "%LOG%"
call flutter pub get >> "%LOG%" 2>&1
echo === flutter analyze === >> "%LOG%"
call flutter analyze >> "%LOG%" 2>&1
echo === flutter test === >> "%LOG%"
call flutter test >> "%LOG%" 2>&1
echo === DONE === >> "%LOG%"
