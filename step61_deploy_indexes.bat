@echo off
set "PATH=%PATH%;C:\flutter\bin;C:\Users\Abhiranjan\AppData\Local\Pub\Cache\bin"
cd /d C:\MySchool-Pro2.0
echo === firebase deploy --only firestore:indexes === > step61_log.txt
call firebase deploy --only firestore:indexes --project=educonnect-pro-8e4ce >> step61_log.txt 2>&1
echo === DONE === >> step61_log.txt
