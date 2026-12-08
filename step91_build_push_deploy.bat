@echo off
cd /d C:\MySchool-Pro2.0
set "JAVA_HOME=C:\MySchool-Pro2.0\tools\jdk21_extract\jdk-21.0.13.1+2"
set "PATH=%JAVA_HOME%\bin;%PATH%"

echo === flutter build web (for hosting) === > step91_log.txt
call flutter build web --release >> step91_log.txt 2>&1
echo === web build exit code: %errorlevel% === >> step91_log.txt

echo === flutter build apk (release) === >> step91_log.txt
call flutter build apk --release >> step91_log.txt 2>&1
echo === apk build exit code: %errorlevel% === >> step91_log.txt

echo === git add/commit/push === >> step91_log.txt
git add -A >> step91_log.txt 2>&1
git commit -m "Fix schoolId scoping bugs across admin/teacher/accountant/librarian/transport screens; add Staff login creation" >> step91_log.txt 2>&1
git push origin main >> step91_log.txt 2>&1
echo === push exit code: %errorlevel% === >> step91_log.txt

echo === firebase deploy (hosting + firestore rules + functions) === >> step91_log.txt
(echo 1)| call firebase deploy --only hosting,firestore:rules,functions >> step91_log.txt 2>&1
echo === deploy exit code: %errorlevel% === >> step91_log.txt
echo === DONE === >> step91_log.txt
