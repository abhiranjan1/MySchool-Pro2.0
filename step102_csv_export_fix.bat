@echo off
cd /d C:\MySchool-Pro2.0 > "%TEMP%\step102_log.txt" 2>&1
echo ===ANALYZE=== >> "%TEMP%\step102_log.txt"
call flutter analyze lib\core\services\csv_export.dart lib\core\services\csv_export_web.dart lib\core\services\csv_export_stub.dart lib\presentation\screens\accountant\accountant_screens.dart >> "%TEMP%\step102_log.txt" 2>&1
echo ANALYZE_EXIT_%ERRORLEVEL% >> "%TEMP%\step102_log.txt"

echo ===BUILD_WEB=== >> "%TEMP%\step102_log.txt"
call flutter build web --release >> "%TEMP%\step102_log.txt" 2>&1
echo BUILD_WEB_EXIT_%ERRORLEVEL% >> "%TEMP%\step102_log.txt"

echo ===GIT=== >> "%TEMP%\step102_log.txt"
git add lib\core\services\csv_export.dart lib\core\services\csv_export_web.dart lib\core\services\csv_export_stub.dart lib\presentation\screens\accountant\accountant_screens.dart >> "%TEMP%\step102_log.txt" 2>&1
git commit -m "Fix CSV export on web (dart:io File is unavailable there)" -m "Export as CSV always failed on the deployed web app because the handler used dart:io's File and path_provider's getApplicationDocumentsDirectory(), neither of which exists on Flutter web. Added a conditional (mobile/web) csv_export.dart that writes to disk on Android/iOS and triggers a real browser download (Blob + anchor click) on web, same pattern already used for razorpay_web_checkout.dart." -m "" -m "Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01UhCLixtxsviVtCbYJQcn3o" >> "%TEMP%\step102_log.txt" 2>&1
echo COMMIT_EXIT_%ERRORLEVEL% >> "%TEMP%\step102_log.txt"
git push >> "%TEMP%\step102_log.txt" 2>&1
echo PUSH_EXIT_%ERRORLEVEL% >> "%TEMP%\step102_log.txt"

echo ===DEPLOY_HOSTING=== >> "%TEMP%\step102_log.txt"
call firebase deploy --only hosting >> "%TEMP%\step102_log.txt" 2>&1
echo HOSTING_EXIT_%ERRORLEVEL% >> "%TEMP%\step102_log.txt"

echo ===DONE=== >> "%TEMP%\step102_log.txt"
copy "%TEMP%\step102_log.txt" C:\MySchool-Pro2.0\step102_log.txt
