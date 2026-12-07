@echo off
set "PATH=%PATH%;C:\flutter\bin;C:\Users\Abhiranjan\AppData\Local\Pub\Cache\bin"
cd /d C:\MySchool-Pro2.0
echo === firebase deploy --only firestore:rules,storage === > step49_log.txt
call firebase deploy --only firestore:rules,storage --project=educonnect-pro-8e4ce >> step49_log.txt 2>&1
echo === git add/commit/push === >> step49_log.txt
call git add -A >> step49_log.txt 2>&1
call git commit -m "Lock schools collection to Super Admin writes only in Firestore rules" -m "Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01UhCLixtxsviVtCbYJQcn3o" >> step49_log.txt 2>&1
call git push >> step49_log.txt 2>&1
echo === DONE === >> step49_log.txt
