@echo off
cd /d C:\MySchool-Pro2.0
set "JAVA_HOME=C:\MySchool-Pro2.0\tools\jdk21_extract\jdk-21.0.13.1+2"
set "PATH=%JAVA_HOME%\bin;%PATH%"
echo ===COMMIT_PUSH=== > C:\MySchool-Pro2.0\step111_log.txt
call git add -A >> C:\MySchool-Pro2.0\step111_log.txt 2>&1
call git commit -m "SECURITY FIX: close privilege-escalation hole in users/{userId} Firestore rules" -m "Two related gaps in firebase/firestore.rules: (1) allow create still had a TEMP-SEED-BOOTSTRAP isOwner(userId) exception the file's own comment said to revert once seeding finished; all real accounts are now created server-side via the createSchoolAdmin/createSchoolUser Cloud Functions (Admin SDK, bypasses rules), so that exception had no legitimate caller left and only let any signed-in user self-create a /users doc with any role/schoolId they chose. (2) allow update let isOwner(userId) rewrite the WHOLE doc with no field restriction, so an existing student/parent/teacher account could self-promote by setting their own role to admin or superAdmin. Fixed: create now requires isAdmin() only; update allows isAdmin() to change anything, and a self-update only when it touches nothing but displayName/phone/photoUrl/lastLoginAt/metadata (role, schoolId, isActive, email excluded)." -m "" -m "Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01UhCLixtxsviVtCbYJQcn3o" >> C:\MySchool-Pro2.0\step111_log.txt 2>&1
echo COMMIT_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step111_log.txt
call git push origin main >> C:\MySchool-Pro2.0\step111_log.txt 2>&1
echo PUSH_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step111_log.txt
echo ===DEPLOY_FIRESTORE_RULES=== >> C:\MySchool-Pro2.0\step111_log.txt
call firebase deploy --only firestore:rules >> C:\MySchool-Pro2.0\step111_log.txt 2>&1
echo RULES_DEPLOY_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step111_log.txt
echo DONE_ALL >> C:\MySchool-Pro2.0\step111_log.txt
