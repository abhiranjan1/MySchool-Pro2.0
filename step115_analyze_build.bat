@echo off
cd /d C:\MySchool-Pro2.0
echo ===ANALYZE=== > step115_log.txt
flutter analyze >> step115_log.txt 2>&1
echo ANALYZE_EXIT_%ERRORLEVEL% >> step115_log.txt
echo ===BUILD_WEB=== >> step115_log.txt
flutter build web >> step115_log.txt 2>&1
echo BUILD_WEB_EXIT_%ERRORLEVEL% >> step115_log.txt
echo DONE_ALL >> step115_log.txt
