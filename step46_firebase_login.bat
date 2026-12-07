@echo off
set "PATH=%PATH%;C:\flutter\bin"
cd /d C:\MySchool-Pro2.0
echo === Installing Firebase CLI === > step46_log.txt
call npm install -g firebase-tools >> step46_log.txt 2>&1
echo --- Installing FlutterFire CLI --- >> step46_log.txt
call dart pub global activate flutterfire_cli >> step46_log.txt 2>&1
echo --- firebase login (browser window will open for you to approve) --- >> step46_log.txt
call firebase login >> step46_log.txt 2>&1
echo === DONE === >> step46_log.txt
