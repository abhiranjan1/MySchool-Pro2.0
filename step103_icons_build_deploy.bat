@echo off
cd /d C:\MySchool-Pro2.0 > "%TEMP%\step103_log.txt" 2>&1
echo ===PUB_GET=== >> "%TEMP%\step103_log.txt"
call flutter pub get >> "%TEMP%\step103_log.txt" 2>&1
echo PUB_GET_EXIT_%ERRORLEVEL% >> "%TEMP%\step103_log.txt"

echo ===ANALYZE=== >> "%TEMP%\step103_log.txt"
call flutter analyze >> "%TEMP%\step103_log.txt" 2>&1
echo ANALYZE_EXIT_%ERRORLEVEL% >> "%TEMP%\step103_log.txt"

echo ===BUILD_WEB=== >> "%TEMP%\step103_log.txt"
call flutter build web --release >> "%TEMP%\step103_log.txt" 2>&1
echo BUILD_WEB_EXIT_%ERRORLEVEL% >> "%TEMP%\step103_log.txt"

echo ===GIT=== >> "%TEMP%\step103_log.txt"
git add pubspec.yaml pubspec.lock lib\core\widgets\role_shell_scaffold.dart lib\presentation\screens\accountant\accountant_shell.dart lib\presentation\screens\accountant\accountant_dashboard.dart lib\presentation\screens\accountant\accountant_screens.dart lib\presentation\screens\admin\admin_shell.dart lib\presentation\screens\admin\admin_dashboard.dart lib\presentation\screens\teacher\teacher_shell.dart lib\presentation\screens\teacher\teacher_dashboard.dart lib\presentation\screens\parent\parent_shell.dart lib\presentation\screens\parent\parent_dashboard.dart lib\presentation\screens\student\student_shell.dart lib\presentation\screens\student\student_dashboard.dart lib\presentation\screens\librarian\librarian_shell.dart lib\presentation\screens\librarian\librarian_dashboard.dart lib\presentation\screens\transport\transport_shell.dart lib\presentation\screens\transport\transport_dashboard.dart lib\presentation\screens\superadmin\super_admin_shell.dart lib\presentation\screens\superadmin\super_admin_dashboard.dart >> "%TEMP%\step103_log.txt" 2>&1
git commit -m "Redesign navigation and dashboards with Font Awesome icons" -m "Replaces the generic Material icon set across every role's sidebar navigation and dashboard stat/module cards with Font Awesome icons (font_awesome_flutter) for a more distinctive, polished look, consistent across Admin, Finance/Accountant, Teacher, Parent, Student, Librarian, Transport and Super Admin portals." -m "" -m "Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01UhCLixtxsviVtCbYJQcn3o" >> "%TEMP%\step103_log.txt" 2>&1
echo COMMIT_EXIT_%ERRORLEVEL% >> "%TEMP%\step103_log.txt"
git push >> "%TEMP%\step103_log.txt" 2>&1
echo PUSH_EXIT_%ERRORLEVEL% >> "%TEMP%\step103_log.txt"

echo ===DEPLOY_HOSTING=== >> "%TEMP%\step103_log.txt"
call firebase deploy --only hosting >> "%TEMP%\step103_log.txt" 2>&1
echo HOSTING_EXIT_%ERRORLEVEL% >> "%TEMP%\step103_log.txt"

echo ===DONE=== >> "%TEMP%\step103_log.txt"
copy "%TEMP%\step103_log.txt" C:\MySchool-Pro2.0\step103_log.txt
