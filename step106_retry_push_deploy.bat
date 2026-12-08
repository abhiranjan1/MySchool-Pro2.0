@echo off
cd /d C:\MySchool-Pro2.0 > "%TEMP%\step106_log.txt" 2>&1
echo ===GIT_PUSH=== >> "%TEMP%\step106_log.txt"
git push >> "%TEMP%\step106_log.txt" 2>&1
echo PUSH_EXIT_%ERRORLEVEL% >> "%TEMP%\step106_log.txt"

echo ===FIREBASE_WHOAMI=== >> "%TEMP%\step106_log.txt"
call firebase login:list >> "%TEMP%\step106_log.txt" 2>&1

echo ===DEPLOY_HOSTING=== >> "%TEMP%\step106_log.txt"
call firebase deploy --only hosting >> "%TEMP%\step106_log.txt" 2>&1
echo HOSTING_EXIT_%ERRORLEVEL% >> "%TEMP%\step106_log.txt"

echo ===DONE=== >> "%TEMP%\step106_log.txt"
copy "%TEMP%\step106_log.txt" C:\MySchool-Pro2.0\step106_log.txt
