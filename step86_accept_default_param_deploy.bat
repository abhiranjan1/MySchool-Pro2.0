@echo off
cd /d C:\MySchool-Pro2.0
set CI=true
echo === firebase deploy --only firestore:rules,functions (CI=true to auto-accept param defaults) === > step86_log.txt
call firebase deploy --only firestore:rules,functions >> step86_log.txt 2>&1
echo === deploy exit code: %errorlevel% === >> step86_log.txt
echo === DONE === >> step86_log.txt
