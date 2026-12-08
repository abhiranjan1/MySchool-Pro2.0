@echo off
set "PATH=%PATH%;C:\flutter\bin"
cd /d C:\MySchool-Pro2.0
echo === flutter build web --debug (auth pigeon fix) === > step60_log.txt
call flutter build web --debug >> step60_log.txt 2>&1
echo === DONE === >> step60_log.txt
