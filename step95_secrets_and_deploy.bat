@echo off
cd /d C:\MySchool-Pro2.0
echo ===SET_MSG91_SECRET=== > C:\MySchool-Pro2.0\step95_log.txt
echo PENDING_REAL_MSG91_KEY| call firebase functions:secrets:set MSG91_AUTH_KEY --data-file - >> C:\MySchool-Pro2.0\step95_log.txt 2>&1
echo SECRET_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step95_log.txt
echo ===DEPLOY_HOSTING=== >> C:\MySchool-Pro2.0\step95_log.txt
call firebase deploy --only hosting >> C:\MySchool-Pro2.0\step95_log.txt 2>&1
echo HOSTING_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step95_log.txt
echo ===DEPLOY_FIRESTORE_RULES=== >> C:\MySchool-Pro2.0\step95_log.txt
call firebase deploy --only firestore:rules >> C:\MySchool-Pro2.0\step95_log.txt 2>&1
echo RULES_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step95_log.txt
echo ===DEPLOY_FUNCTIONS=== >> C:\MySchool-Pro2.0\step95_log.txt
call firebase deploy --only functions >> C:\MySchool-Pro2.0\step95_log.txt 2>&1
echo FUNCTIONS_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step95_log.txt
echo DONE_ALL >> C:\MySchool-Pro2.0\step95_log.txt
