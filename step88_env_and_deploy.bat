@echo off
cd /d C:\MySchool-Pro2.0
echo === copying functions\.env with ANTHROPIC_MODEL default === > step88_log.txt
copy /Y functions_env.txt functions\.env >> step88_log.txt 2>&1
type functions\.env >> step88_log.txt

echo === firebase deploy --only firestore:rules,functions === >> step88_log.txt
call firebase deploy --only firestore:rules,functions >> step88_log.txt 2>&1
echo === deploy exit code: %errorlevel% === >> step88_log.txt
echo === DONE === >> step88_log.txt
