@echo off
cd /d C:\MySchool-Pro2.0
set "JAVA_HOME=C:\MySchool-Pro2.0\tools\jdk21_extract\jdk-21.0.13.1+2"
set "PATH=%JAVA_HOME%\bin;%PATH%"
echo ===ANALYZE=== > C:\MySchool-Pro2.0\step99_log.txt
call flutter analyze --no-fatal-infos >> C:\MySchool-Pro2.0\step99_log.txt 2>&1
echo ANALYZE_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step99_log.txt
echo ===BUILD_WEB=== >> C:\MySchool-Pro2.0\step99_log.txt
call flutter build web --release >> C:\MySchool-Pro2.0\step99_log.txt 2>&1
echo BUILD_WEB_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step99_log.txt
echo ===COMMIT_PUSH=== >> C:\MySchool-Pro2.0\step99_log.txt
call git add -A >> C:\MySchool-Pro2.0\step99_log.txt 2>&1
call git commit -m "Show role label and mobile number in admin Teachers/Students/Parents/Staff lists" -m "- Each list tile now shows the person's role next to their name (Student/Teacher/Parent, Staff already showed its specific role)." -m "- Teachers, Parents and Staff tiles now show their phone number." -m "- Added a dedicated student-own phone field (StudentEntity.phone, distinct from the parent's phone) captured on the admission form and used both for display and to text the student their own login credentials via MSG91 - previously the student's createSchoolUser call never received a phone number at all." -m "" -m "Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01UhCLixtxsviVtCbYJQcn3o" >> C:\MySchool-Pro2.0\step99_log.txt 2>&1
echo COMMIT_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step99_log.txt
call git push origin main >> C:\MySchool-Pro2.0\step99_log.txt 2>&1
echo PUSH_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step99_log.txt
echo ===DEPLOY_HOSTING=== >> C:\MySchool-Pro2.0\step99_log.txt
call firebase deploy --only hosting >> C:\MySchool-Pro2.0\step99_log.txt 2>&1
echo HOSTING_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step99_log.txt
echo DONE_ALL >> C:\MySchool-Pro2.0\step99_log.txt
