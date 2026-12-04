@echo off
setlocal
set "FLUTTER_ROOT=C:\Users\Abhiranjan\Downloads\flutter"
set "FLUTTER_BAT=%FLUTTER_ROOT%\bin\flutter.bat"
cd /d C:\MySchool-Pro

echo === flutter run -d chrome (fresh, with login fix) === > step9_log.txt
call "%FLUTTER_BAT%" run -d chrome --web-port=9100 >> step9_log.txt 2>&1
