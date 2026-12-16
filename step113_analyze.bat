@echo off
cd /d C:\MySchool-Pro2.0
echo ===ANALYZE=== > step113_log.txt
flutter analyze >> step113_log.txt 2>&1
echo ANALYZE_EXIT_%ERRORLEVEL% >> step113_log.txt
echo DONE_ALL >> step113_log.txt
