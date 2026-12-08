@echo off
cd /d C:\MySchool-Pro2.0\functions
call npm run build > C:\MySchool-Pro2.0\step97_log.txt 2>&1
echo BUILD_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step97_log.txt
cd /d C:\MySchool-Pro2.0
echo ===DEPLOY_FUNCTIONS=== >> C:\MySchool-Pro2.0\step97_log.txt
call firebase deploy --only functions >> C:\MySchool-Pro2.0\step97_log.txt 2>&1
echo FUNCTIONS_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step97_log.txt
echo DONE_ALL >> C:\MySchool-Pro2.0\step97_log.txt
