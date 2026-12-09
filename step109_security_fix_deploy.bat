@echo off
cd /d C:\MySchool-Pro2.0
set "JAVA_HOME=C:\MySchool-Pro2.0\tools\jdk21_extract\jdk-21.0.13.1+2"
set "PATH=%JAVA_HOME%\bin;%PATH%"
echo ===ANALYZE=== > C:\MySchool-Pro2.0\step109_log.txt
call flutter analyze --no-fatal-infos >> C:\MySchool-Pro2.0\step109_log.txt 2>&1
echo ANALYZE_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step109_log.txt
echo ===BUILD_WEB=== >> C:\MySchool-Pro2.0\step109_log.txt
call flutter build web --release >> C:\MySchool-Pro2.0\step109_log.txt 2>&1
echo BUILD_WEB_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step109_log.txt
echo ===COMMIT_PUSH=== >> C:\MySchool-Pro2.0\step109_log.txt
call git add -A >> C:\MySchool-Pro2.0\step109_log.txt 2>&1
call git commit -m "SECURITY FIX: gate demo quick-login and credentials panel behind kDebugMode" -m "The login screen's 'Continue as <role>' button and the expandable 'Demo credentials' panel signed straight into real, seeded Firebase Auth accounts (including Admin and Super Admin) with no password entry required, and displayed those accounts' real passwords in plain text. Since useDemoMode is false, this ran against the live production Firestore/Auth and was reachable by any visitor to the public site with zero authentication. Both are now wrapped in kDebugMode so they only exist in local debug builds and are compiled out of the release web/app builds served to the public." -m "" -m "Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01UhCLixtxsviVtCbYJQcn3o" >> C:\MySchool-Pro2.0\step109_log.txt 2>&1
echo COMMIT_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step109_log.txt
call git push origin main >> C:\MySchool-Pro2.0\step109_log.txt 2>&1
echo PUSH_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step109_log.txt
echo ===DEPLOY_HOSTING=== >> C:\MySchool-Pro2.0\step109_log.txt
call firebase deploy --only hosting >> C:\MySchool-Pro2.0\step109_log.txt 2>&1
echo HOSTING_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step109_log.txt
echo DONE_ALL >> C:\MySchool-Pro2.0\step109_log.txt
