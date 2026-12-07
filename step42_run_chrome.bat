@echo off
set "PATH=%PATH%;C:\flutter\bin"
cd /d C:\MySchool-Pro2.0
echo === flutter run -d web-server (port 9500) === > step42_log.txt
call flutter run -d web-server --web-port 9500 --web-hostname 0.0.0.0 >> step42_log.txt 2>&1
