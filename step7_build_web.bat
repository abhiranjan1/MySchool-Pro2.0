@echo off
setlocal
set "FLUTTER_ROOT=C:\Users\Abhiranjan\Downloads\flutter"
set "FLUTTER_BAT=%FLUTTER_ROOT%\bin\flutter.bat"
cd /d C:\MySchool-Pro

echo === build web === > build_web_log.txt
call "%FLUTTER_BAT%" build web >> build_web_log.txt 2>&1
echo exit code %errorlevel% >> build_web_log.txt

echo === starting static server on 8899 === >> build_web_log.txt
start "StaticServer" /min python -m http.server 8899 --directory build\web
echo server launch attempted >> build_web_log.txt
