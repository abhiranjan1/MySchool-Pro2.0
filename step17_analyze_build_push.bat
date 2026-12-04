@echo off
setlocal
set "FLUTTER_ROOT=C:\Users\Abhiranjan\Downloads\flutter"
set "FLUTTER_BAT=%FLUTTER_ROOT%\bin\flutter.bat"
cd /d C:\MySchool-Pro

echo === flutter analyze === > step17_log.txt
call "%FLUTTER_BAT%" analyze >> step17_log.txt 2>&1
echo analyze exit code %errorlevel% >> step17_log.txt

echo === flutter build web === >> step17_log.txt
call "%FLUTTER_BAT%" build web >> step17_log.txt 2>&1
echo build exit code %errorlevel% >> step17_log.txt

echo === git add/commit/push === >> step17_log.txt
git add -A >> step17_log.txt 2>&1
git commit -m "Code review + E2E test pass: fix login/StatCard overflow bugs, add Hive test init, add login E2E regression test" >> step17_log.txt 2>&1
git push >> step17_log.txt 2>&1

echo DONE >> step17_log.txt
