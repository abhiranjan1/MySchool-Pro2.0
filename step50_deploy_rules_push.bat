@echo off
set "PATH=%PATH%;C:\flutter\bin;C:\Users\Abhiranjan\AppData\Local\Pub\Cache\bin"
cd /d C:\MySchool-Pro2.0
echo === firebase deploy --only firestore:rules === > step50_log.txt
call firebase deploy --only firestore:rules --project=educonnect-pro-8e4ce >> step50_log.txt 2>&1
echo === git add/commit/push === >> step50_log.txt
call git add -A >> step50_log.txt 2>&1
call git commit -m "Close Firestore tenant-isolation gap: scope every school-owned collection by schoolId" -m "Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01UhCLixtxsviVtCbYJQcn3o" >> step50_log.txt 2>&1
call git push >> step50_log.txt 2>&1
echo === DONE === >> step50_log.txt
