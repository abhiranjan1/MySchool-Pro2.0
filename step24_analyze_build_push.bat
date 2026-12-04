@echo off
setlocal
set "FLUTTER_ROOT=C:\Users\Abhiranjan\Downloads\flutter"
set "FLUTTER_BAT=%FLUTTER_ROOT%\bin\flutter.bat"
cd /d C:\MySchool-Pro

echo === flutter analyze === > step24_log.txt
call "%FLUTTER_BAT%" analyze >> step24_log.txt 2>&1
echo analyze exit code %errorlevel% >> step24_log.txt

echo === flutter build web === >> step24_log.txt
call "%FLUTTER_BAT%" build web >> step24_log.txt 2>&1
echo build exit code %errorlevel% >> step24_log.txt

echo === git add/commit/push === >> step24_log.txt
git add -A >> step24_log.txt 2>&1
git commit -m "Wire up all missing routes: Teacher leave/materials/online-class/reports, and full Accountant/Librarian/Transport shells with sub-navigation (previously only had a bare dashboard with no sidebar and most nav items crashed with no routes for location)" >> step24_log.txt 2>&1
git push >> step24_log.txt 2>&1

echo DONE >> step24_log.txt
