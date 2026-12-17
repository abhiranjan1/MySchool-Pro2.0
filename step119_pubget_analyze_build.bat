@echo off
cd /d C:\MySchool-Pro2.0
echo ===PUB_GET=== > step119_log.txt
call flutter pub get >> step119_log.txt 2>&1
echo PUB_GET_EXIT_%ERRORLEVEL% >> step119_log.txt
echo ===ANALYZE=== >> step119_log.txt
call flutter analyze >> step119_log.txt 2>&1
echo ANALYZE_EXIT_%ERRORLEVEL% >> step119_log.txt
echo ===BUILD_WEB=== >> step119_log.txt
call flutter build web >> step119_log.txt 2>&1
echo BUILD_WEB_EXIT_%ERRORLEVEL% >> step119_log.txt
echo DONE_ALL >> step119_log.txt
