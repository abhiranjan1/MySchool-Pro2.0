@echo off
setlocal enabledelayedexpansion
set LOG=%TEMP%\step108_log.txt
echo ===== step108 start ===== > "%LOG%"
cd /d C:\MySchool-Pro2.0 >> "%LOG%" 2>&1

echo ----- flutter pub get ----- >> "%LOG%"
call flutter pub get >> "%LOG%" 2>&1
echo PUB_GET_EXIT_%ERRORLEVEL% >> "%LOG%"

echo ----- flutter analyze ----- >> "%LOG%"
call flutter analyze --no-fatal-infos >> "%LOG%" 2>&1
echo ANALYZE_EXIT_%ERRORLEVEL% >> "%LOG%"

echo ----- flutter build web ----- >> "%LOG%"
call flutter build web --release >> "%LOG%" 2>&1
echo BUILD_WEB_EXIT_%ERRORLEVEL% >> "%LOG%"

echo ----- git add/commit ----- >> "%LOG%"
call git add -A >> "%LOG%" 2>&1
call git commit -m "Show a global loading overlay while any server operation is in progress" -m "Password reset, enable/disable login toggle, creating student/teacher/parent/staff/admin logins, the homework helper, QR attendance and payment verification all go through Cloud Functions and previously gave zero feedback while waiting on the network round trip. Added a reusable GlobalLoader/GlobalLoaderOverlay (mounted once at the app root) and wired it into every CloudFunctionsService call with an operation-specific message, so any of these now show a translucent full-screen spinner until they finish." -m "Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01UhCLixtxsviVtCbYJQcn3o" >> "%LOG%" 2>&1
echo COMMIT_EXIT_%ERRORLEVEL% >> "%LOG%"

echo ----- git push ----- >> "%LOG%"
call git push origin main >> "%LOG%" 2>&1
echo PUSH_EXIT_%ERRORLEVEL% >> "%LOG%"

echo ----- firebase deploy ----- >> "%LOG%"
call firebase deploy --only hosting >> "%LOG%" 2>&1
echo HOSTING_EXIT_%ERRORLEVEL% >> "%LOG%"

echo ===== step108 done ===== >> "%LOG%"
copy /y "%LOG%" C:\MySchool-Pro2.0\step108_log.txt
