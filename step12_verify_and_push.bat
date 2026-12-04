@echo off
setlocal
set "FLUTTER_ROOT=C:\Users\Abhiranjan\Downloads\flutter"
set "FLUTTER_BAT=%FLUTTER_ROOT%\bin\flutter.bat"
cd /d C:\MySchool-Pro

echo === verify analyze === > step12_log.txt
call "%FLUTTER_BAT%" analyze >> step12_log.txt 2>&1
echo analyze exit code %errorlevel% >> step12_log.txt

echo === git add/commit/push === >> step12_log.txt
call git add -A >> step12_log.txt 2>&1
call git commit -m "Fix CI: actually await fetchUserProfile (previous commit did not persist)" -m "Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01UhCLix1nsX46YCAwJXDDdx" >> step12_log.txt 2>&1
call git push origin main >> step12_log.txt 2>&1
echo git exit code %errorlevel% >> step12_log.txt
echo DONE >> step12_log.txt
