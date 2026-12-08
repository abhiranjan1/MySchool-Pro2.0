@echo off
set "PATH=%PATH%;C:\flutter\bin"
cd /d C:\MySchool-Pro2.0\build\web
echo === starting static server on :8099 === > ..\..\step58_log.txt
where python >> ..\..\step58_log.txt 2>&1
start "web-serve" cmd /k python -m http.server 8099
echo === SERVER LAUNCHED === >> ..\..\step58_log.txt
