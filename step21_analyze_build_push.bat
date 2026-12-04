@echo off
setlocal
set "FLUTTER_ROOT=C:\Users\Abhiranjan\Downloads\flutter"
set "FLUTTER_BAT=%FLUTTER_ROOT%\bin\flutter.bat"
cd /d C:\MySchool-Pro

echo === flutter analyze === > step21_log.txt
call "%FLUTTER_BAT%" analyze >> step21_log.txt 2>&1
echo analyze exit code %errorlevel% >> step21_log.txt

echo === flutter build web === >> step21_log.txt
call "%FLUTTER_BAT%" build web >> step21_log.txt 2>&1
echo build exit code %errorlevel% >> step21_log.txt

echo === git add/commit/push === >> step21_log.txt
git add -A >> step21_log.txt 2>&1
git commit -m "Fix NavigationRail overflow: make rail scrollable when content exceeds window height" >> step21_log.txt 2>&1
git push >> step21_log.txt 2>&1

echo DONE >> step21_log.txt
