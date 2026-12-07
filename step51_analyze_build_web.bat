@echo off
set "PATH=%PATH%;C:\flutter\bin"
cd /d C:\MySchool-Pro2.0
echo === flutter analyze === > step51_log.txt
call flutter analyze >> step51_log.txt 2>&1
echo === flutter build web (compile check) === >> step51_log.txt
call flutter build web >> step51_log.txt 2>&1
echo === DONE === >> step51_log.txt
