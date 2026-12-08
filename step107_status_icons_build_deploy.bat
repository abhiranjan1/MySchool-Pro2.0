@echo off
cd /d C:\MySchool-Pro2.0 > "%TEMP%\step107_log.txt" 2>&1
echo ===BUILD_WEB=== >> "%TEMP%\step107_log.txt"
call flutter build web --release >> "%TEMP%\step107_log.txt" 2>&1
echo BUILD_WEB_EXIT_%ERRORLEVEL% >> "%TEMP%\step107_log.txt"

echo ===GIT=== >> "%TEMP%\step107_log.txt"
git add lib\core\widgets\admin_login_actions.dart lib\presentation\screens\admin\student_detail_screen.dart >> "%TEMP%\step107_log.txt" 2>&1
git commit -m "Show an enabled/disabled status icon next to each user's login actions" -m "Teachers, Students, Parents and Staff admin lists only showed the enable/disable choice inside the ... menu, with no visible indicator of current state. Adds a tooltip-labelled Font Awesome status icon (green check for enabled, red ban for disabled, grey circle-minus for no login yet) next to the menu button, and a matching icon on the student detail screen's Active/Inactive chip." -m "" -m "Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01UhCLixtxsviVtCbYJQcn3o" >> "%TEMP%\step107_log.txt" 2>&1
echo COMMIT_EXIT_%ERRORLEVEL% >> "%TEMP%\step107_log.txt"
git push >> "%TEMP%\step107_log.txt" 2>&1
echo PUSH_EXIT_%ERRORLEVEL% >> "%TEMP%\step107_log.txt"

echo ===DEPLOY_HOSTING=== >> "%TEMP%\step107_log.txt"
call firebase deploy --only hosting >> "%TEMP%\step107_log.txt" 2>&1
echo HOSTING_EXIT_%ERRORLEVEL% >> "%TEMP%\step107_log.txt"

echo ===DONE=== >> "%TEMP%\step107_log.txt"
copy "%TEMP%\step107_log.txt" C:\MySchool-Pro2.0\step107_log.txt
