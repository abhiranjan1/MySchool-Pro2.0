@echo off
setlocal enabledelayedexpansion
set "PATH=%PATH%;C:\flutter\bin"
set "LOGFILE=C:\MySchool-Pro2.0\step75_log.txt"
echo === step75: deploy web build to Firebase Hosting === > "%LOGFILE%"

cd /d C:\MySchool-Pro2.0

echo === confirm build/web exists === >> "%LOGFILE%"
dir build\web >> "%LOGFILE%" 2>&1

echo === firebase deploy --only hosting === >> "%LOGFILE%"
call firebase deploy --only hosting --project=educonnect-pro-8e4ce >> "%LOGFILE%" 2>&1

echo === DONE === >> "%LOGFILE%"
