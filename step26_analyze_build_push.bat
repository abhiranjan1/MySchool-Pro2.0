@echo off
setlocal
set "FLUTTER_ROOT=C:\Users\Abhiranjan\Downloads\flutter"
set "FLUTTER_BAT=%FLUTTER_ROOT%\bin\flutter.bat"
cd /d C:\MySchool-Pro

echo === flutter analyze === > step26_log.txt
call "%FLUTTER_BAT%" analyze >> step26_log.txt 2>&1
echo analyze exit code %errorlevel% >> step26_log.txt

echo === flutter build web === >> step26_log.txt
call "%FLUTTER_BAT%" build web >> step26_log.txt 2>&1
echo build exit code %errorlevel% >> step26_log.txt

echo === git add/commit/push === >> step26_log.txt
git add -A >> step26_log.txt 2>&1
git commit -m "Wire Student/Parent/Teacher/Librarian/Transport/Accountant screens to real demo data, add leave-request board and per-student attendance history providers, add full-app E2E navigation test" >> step26_log.txt 2>&1
git push >> step26_log.txt 2>&1

echo DONE >> step26_log.txt
