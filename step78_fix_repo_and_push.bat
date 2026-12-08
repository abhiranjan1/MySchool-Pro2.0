@echo off
cd /d C:\MySchool-Pro2.0
echo === git rm --cached tools (large JDK binaries that broke the push) === > step78_log.txt
git rm -r --cached tools >> step78_log.txt 2>&1
echo === git rm --cached .firebase === >> step78_log.txt
git rm -r --cached .firebase >> step78_log.txt 2>&1
echo === git rm --cached android/build === >> step78_log.txt
git rm -r --cached android/build >> step78_log.txt 2>&1
echo === git add .gitignore and functions/package.json === >> step78_log.txt
git add .gitignore functions/package.json >> step78_log.txt 2>&1
echo === git commit === >> step78_log.txt
git commit -m "Remove accidentally committed build tools/binaries that exceeded GitHub's size limit; bump Cloud Functions runtime to Node 22 (Node 20 was decommissioned)" >> step78_log.txt 2>&1
echo === git commit exit code: %errorlevel% === >> step78_log.txt
echo === git push === >> step78_log.txt
git push >> step78_log.txt 2>&1
echo === git push exit code: %errorlevel% === >> step78_log.txt

echo === firebase deploy --only firestore:rules,functions (retry with Node 22) === >> step78_log.txt
call firebase deploy --only firestore:rules,functions >> step78_log.txt 2>&1
echo === rules/functions deploy exit code: %errorlevel% === >> step78_log.txt

set "JAVA_HOME=C:\MySchool-Pro2.0\tools\jdk21_extract\jdk-21.0.13.1+2"
set "PATH=%JAVA_HOME%\bin;%PATH%"
echo === JAVA_HOME set to %JAVA_HOME% === >> step78_log.txt
java -version >> step78_log.txt 2>&1

echo === flutter build appbundle --release === >> step78_log.txt
call flutter build appbundle --release >> step78_log.txt 2>&1
echo === appbundle exit code: %errorlevel% === >> step78_log.txt

echo === flutter build apk --release === >> step78_log.txt
call flutter build apk --release >> step78_log.txt 2>&1
echo === apk exit code: %errorlevel% === >> step78_log.txt

echo === DONE === >> step78_log.txt
