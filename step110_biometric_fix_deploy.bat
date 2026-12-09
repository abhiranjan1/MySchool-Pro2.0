@echo off
cd /d C:\MySchool-Pro2.0
set "JAVA_HOME=C:\MySchool-Pro2.0\tools\jdk21_extract\jdk-21.0.13.1+2"
set "PATH=%JAVA_HOME%\bin;%PATH%"
echo ===ANALYZE=== > C:\MySchool-Pro2.0\step110_log.txt
call flutter analyze --no-fatal-infos >> C:\MySchool-Pro2.0\step110_log.txt 2>&1
echo ANALYZE_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step110_log.txt
echo ===BUILD_WEB=== >> C:\MySchool-Pro2.0\step110_log.txt
call flutter build web --release >> C:\MySchool-Pro2.0\step110_log.txt 2>&1
echo BUILD_WEB_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step110_log.txt
echo ===COMMIT_PUSH=== >> C:\MySchool-Pro2.0\step110_log.txt
call git add -A >> C:\MySchool-Pro2.0\step110_log.txt 2>&1
call git commit -m "Wire up the login screen's biometric sign-in button" -m "It previously had an empty onPressed handler and did nothing when tapped. AuthRepository.loginBiometric() and the Settings > Biometric login toggle already existed and worked, but nothing on the login screen called the former. Added AuthNotifier.loginBiometric() (mirrors loginEmail/loginDemo) and wired the button to it, so tapping it either signs the user back in from their cached session or shows the existing 'Biometric login is not enabled.' error." -m "" -m "Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01UhCLixtxsviVtCbYJQcn3o" >> C:\MySchool-Pro2.0\step110_log.txt 2>&1
echo COMMIT_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step110_log.txt
call git push origin main >> C:\MySchool-Pro2.0\step110_log.txt 2>&1
echo PUSH_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step110_log.txt
echo ===DEPLOY_HOSTING=== >> C:\MySchool-Pro2.0\step110_log.txt
call firebase deploy --only hosting >> C:\MySchool-Pro2.0\step110_log.txt 2>&1
echo HOSTING_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step110_log.txt
echo DONE_ALL >> C:\MySchool-Pro2.0\step110_log.txt
