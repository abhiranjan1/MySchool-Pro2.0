@echo off
setlocal
set "FLUTTER_ROOT=C:\Users\Abhiranjan\Downloads\flutter"
set "FLUTTER_BAT=%FLUTTER_ROOT%\bin\flutter.bat"
cd /d C:\MySchool-Pro

echo === flutter run -d chrome (rebuilt app, port 9200) === > step18_log.txt
call "%FLUTTER_BAT%" run -d chrome --web-port 9200 >> step18_log.txt 2>&1
