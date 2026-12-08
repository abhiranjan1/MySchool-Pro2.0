@echo off
set "PATH=%PATH%;C:\flutter\bin"
cd /d C:\MySchool-Pro2.0
echo === firebase deploy --only firestore:rules (temp seed-bootstrap rule) === > step55_log.txt
call firebase deploy --only firestore:rules >> step55_log.txt 2>&1
echo === DONE === >> step55_log.txt
