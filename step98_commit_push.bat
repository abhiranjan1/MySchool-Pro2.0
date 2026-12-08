@echo off
cd /d C:\MySchool-Pro2.0
echo ===STATUS=== > C:\MySchool-Pro2.0\step98_log.txt
call git add -A >> C:\MySchool-Pro2.0\step98_log.txt 2>&1
call git commit -m "Avoid interactive Firebase CLI prompt for MSG91 template/sender id" -m "Read MSG91_TEMPLATE_ID/MSG91_SENDER_ID as plain process.env values instead of declared Firebase params, so firebase deploy never stops to prompt for them when functions/.env has no entry for them yet." -m "" -m "Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01UhCLixtxsviVtCbYJQcn3o" >> C:\MySchool-Pro2.0\step98_log.txt 2>&1
echo COMMIT_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step98_log.txt
call git push origin main >> C:\MySchool-Pro2.0\step98_log.txt 2>&1
echo PUSH_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step98_log.txt
echo DONE_ALL >> C:\MySchool-Pro2.0\step98_log.txt
