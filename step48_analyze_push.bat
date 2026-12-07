@echo off
set "PATH=%PATH%;C:\flutter\bin"
cd /d C:\MySchool-Pro2.0
echo === flutter pub get === > step48_log.txt
call flutter pub get >> step48_log.txt 2>&1
echo === flutter analyze === >> step48_log.txt
call flutter analyze >> step48_log.txt 2>&1
echo === git add/commit/push === >> step48_log.txt
call git add -A >> step48_log.txt 2>&1
call git commit -m "Add Super Admin multi-tenant SaaS panel: school management, subscription/billing, branding, and school-active login enforcement" -m "Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01UhCLixtxsviVtCbYJQcn3o" >> step48_log.txt 2>&1
call git push >> step48_log.txt 2>&1
echo === DONE === >> step48_log.txt
