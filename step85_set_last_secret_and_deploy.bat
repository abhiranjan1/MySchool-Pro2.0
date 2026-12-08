@echo off
cd /d C:\MySchool-Pro2.0
echo === setting placeholder secret ANTHROPIC_API_KEY === > step85_log.txt
echo PLACEHOLDER_SET_REAL_KEY_LATER| call firebase functions:secrets:set ANTHROPIC_API_KEY --data-file - >> step85_log.txt 2>&1
echo === exit code: %errorlevel% === >> step85_log.txt

echo === firebase deploy --only firestore:rules,functions === >> step85_log.txt
call firebase deploy --only firestore:rules,functions >> step85_log.txt 2>&1
echo === deploy exit code: %errorlevel% === >> step85_log.txt

echo === DONE === >> step85_log.txt
