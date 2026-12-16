@echo off
cd /d C:\MySchool-Pro2.0
echo ===BUILD_WEB=== > step116_log.txt
call flutter build web >> step116_log.txt 2>&1
echo BUILD_WEB_EXIT_%ERRORLEVEL% >> step116_log.txt
echo DONE_ALL >> step116_log.txt
