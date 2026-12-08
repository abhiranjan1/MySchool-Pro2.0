@echo off
cd /d C:\MySchool-Pro2.0
echo === firebase deploy --only firestore:rules,functions (retry 1) === > step81_log.txt
call firebase deploy --only firestore:rules,functions >> step81_log.txt 2>&1
echo === attempt 1 exit code: %errorlevel% === >> step81_log.txt

findstr /C:"Deploy complete" step81_log.txt >nul
if %errorlevel%==0 goto :done

echo === firebase deploy --only firestore:rules,functions (retry 2) === >> step81_log.txt
call firebase deploy --only firestore:rules,functions >> step81_log.txt 2>&1
echo === attempt 2 exit code: %errorlevel% === >> step81_log.txt

:done
echo === DONE === >> step81_log.txt
