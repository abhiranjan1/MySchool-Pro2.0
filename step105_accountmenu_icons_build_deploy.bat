@echo off
cd /d C:\MySchool-Pro2.0 > "%TEMP%\step105_log.txt" 2>&1
echo ===BUILD_WEB=== >> "%TEMP%\step105_log.txt"
call flutter build web --release >> "%TEMP%\step105_log.txt" 2>&1
echo BUILD_WEB_EXIT_%ERRORLEVEL% >> "%TEMP%\step105_log.txt"

echo ===GIT=== >> "%TEMP%\step105_log.txt"
git add lib\core\widgets\role_shell_scaffold.dart >> "%TEMP%\step105_log.txt" 2>&1
git commit -m "Add Font Awesome icons to the shared account menu, notifications sheet and school branding" -m "The account dropdown (Change photo / Change password / Sign out), notification bell, notices sheet and school-logo fallback in the shared RoleShellScaffold were still on plain Material icons; brings them in line with the rest of the app's Font Awesome redesign." -m "" -m "Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01UhCLixtxsviVtCbYJQcn3o" >> "%TEMP%\step105_log.txt" 2>&1
echo COMMIT_EXIT_%ERRORLEVEL% >> "%TEMP%\step105_log.txt"
git push >> "%TEMP%\step105_log.txt" 2>&1
echo PUSH_EXIT_%ERRORLEVEL% >> "%TEMP%\step105_log.txt"

echo ===DEPLOY_HOSTING=== >> "%TEMP%\step105_log.txt"
call firebase deploy --only hosting >> "%TEMP%\step105_log.txt" 2>&1
echo HOSTING_EXIT_%ERRORLEVEL% >> "%TEMP%\step105_log.txt"

echo ===DONE=== >> "%TEMP%\step105_log.txt"
copy "%TEMP%\step105_log.txt" C:\MySchool-Pro2.0\step105_log.txt
