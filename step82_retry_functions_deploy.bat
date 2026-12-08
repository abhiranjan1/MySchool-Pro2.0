@echo off
cd /d C:\MySchool-Pro2.0
echo === firebase deploy --only firestore:rules,functions (after enabling Secret Manager API) === > step82_log.txt
call firebase deploy --only firestore:rules,functions >> step82_log.txt 2>&1
echo === exit code: %errorlevel% === >> step82_log.txt
echo === DONE === >> step82_log.txt
