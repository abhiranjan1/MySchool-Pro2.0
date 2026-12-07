@echo off
set "PATH=%PATH%;C:\flutter\bin"
cd /d C:\MySchool-Pro2.0
echo === flutter run -d web-server (port 9501, rebuild with fixes) === > step43_log.txt
call flutter run -d web-server --web-port 9501 --web-hostname 0.0.0.0 >> step43_log.txt 2>&1
