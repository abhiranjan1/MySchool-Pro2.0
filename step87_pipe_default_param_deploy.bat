@echo off
cd /d C:\MySchool-Pro2.0
echo === firebase deploy --only firestore:rules,functions (piping blank line to accept ANTHROPIC_MODEL default) === > step87_log.txt
(echo.)| call firebase deploy --only firestore:rules,functions >> step87_log.txt 2>&1
echo === deploy exit code: %errorlevel% === >> step87_log.txt
echo === DONE === >> step87_log.txt
