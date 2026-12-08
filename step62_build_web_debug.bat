@echo off
set "PATH=%PATH%;C:\flutter\bin"
cd /d C:\MySchool-Pro2.0
echo === flutter build web --debug === > step62_log.txt
call flutter build web --debug >> step62_log.txt 2>&1
echo === DONE === >> step62_log.txt
