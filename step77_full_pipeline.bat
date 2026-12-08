@echo off
setlocal enabledelayedexpansion
set "PATH=%PATH%;C:\flutter\bin"
set "LOGFILE=C:\MySchool-Pro2.0\step77_log.txt"
echo === step77: analyze, deploy rules+functions, git push, rebuild === > "%LOGFILE%"
cd /d C:\MySchool-Pro2.0

echo === flutter pub get === >> "%LOGFILE%"
call flutter pub get >> "%LOGFILE%" 2>&1

echo === flutter analyze === >> "%LOGFILE%"
call flutter analyze --no-fatal-infos >> "%LOGFILE%" 2>&1
echo === analyze exit code: %errorlevel% === >> "%LOGFILE%"

echo === firebase deploy --only firestore:rules,functions === >> "%LOGFILE%"
call firebase deploy --only firestore:rules,functions --project=educonnect-pro-8e4ce >> "%LOGFILE%" 2>&1
echo === rules/functions deploy exit code: %errorlevel% === >> "%LOGFILE%"

echo === git add/commit/push === >> "%LOGFILE%"
call git add -A >> "%LOGFILE%" 2>&1
call git commit -m "Add Firestore-backed leave requests module and school-admin login creation" >> "%LOGFILE%" 2>&1
call git push >> "%LOGFILE%" 2>&1
echo === git push exit code: %errorlevel% === >> "%LOGFILE%"

echo === flutter build web --release === >> "%LOGFILE%"
call flutter build web --release >> "%LOGFILE%" 2>&1
echo === web build exit code: %errorlevel% === >> "%LOGFILE%"

echo === firebase deploy --only hosting === >> "%LOGFILE%"
call firebase deploy --only hosting --project=educonnect-pro-8e4ce >> "%LOGFILE%" 2>&1
echo === hosting deploy exit code: %errorlevel% === >> "%LOGFILE%"

echo === flutter build appbundle --release === >> "%LOGFILE%"
call flutter build appbundle --release >> "%LOGFILE%" 2>&1
echo === appbundle exit code: %errorlevel% === >> "%LOGFILE%"

echo === flutter build apk --release === >> "%LOGFILE%"
call flutter build apk --release >> "%LOGFILE%" 2>&1
echo === apk exit code: %errorlevel% === >> "%LOGFILE%"

echo === DONE === >> "%LOGFILE%"
