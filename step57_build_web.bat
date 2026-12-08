@echo off
set "PATH=%PATH%;C:\flutter\bin"
cd /d C:\MySchool-Pro2.0
echo === flutter build web --release (demo mode OFF) === > step57_log.txt
call flutter build web --release >> step57_log.txt 2>&1
echo === DONE === >> step57_log.txt
