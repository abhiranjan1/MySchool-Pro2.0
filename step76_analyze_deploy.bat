@echo off
setlocal enabledelayedexpansion
set "PATH=%PATH%;C:\flutter\bin"
set "LOGFILE=C:\MySchool-Pro2.0\step76_log.txt"
echo === step76: analyze + deploy rules/functions === > "%LOGFILE%"
cd /d C:\MySchool-Pro2.0
echo === flutter pub get === >> "%LOGFILE%"
call flutter pub get >> "%LOGFILE%" 2>&1
echo === flutter analyze === >> "%LOGFILE%"
call flutter analyze --no-fatal-infos >> "%LOGFILE%" 2>&1
echo === analyze exit code: %errorlevel% === >> "%LOGFILE%"
echo === firebase deploy --only firestore:rules,functions === >> "%LOGFILE%"
call firebase deploy --only firestore:rules,functions --project=educonnect-pro-8e4ce >> "%LOGFILE%" 2>&1
echo === rules/functions deploy exit code: %errorlevel% === >> "%LOGFILE%"
echo === DONE === >> "%LOGFILE%"
