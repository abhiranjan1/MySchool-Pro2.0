@echo off
setlocal
set "FLUTTER_ROOT=C:\Users\Abhiranjan\Downloads\flutter"
set "FLUTTER_BAT=%FLUTTER_ROOT%\bin\flutter.bat"
cd /d C:\MySchool-Pro

echo === flutter analyze === > step19_log.txt
call "%FLUTTER_BAT%" analyze >> step19_log.txt 2>&1
echo analyze exit code %errorlevel% >> step19_log.txt

echo === flutter build web === >> step19_log.txt
call "%FLUTTER_BAT%" build web >> step19_log.txt 2>&1
echo build exit code %errorlevel% >> step19_log.txt

echo === git add/commit/push === >> step19_log.txt
git add -A >> step19_log.txt 2>&1
git commit -m "Fix blank-screen crash: unbounded-width RenderFlex in RoleShellScaffold brand header" >> step19_log.txt 2>&1
git push >> step19_log.txt 2>&1

echo DONE >> step19_log.txt
