@echo off
setlocal
set "FLUTTER_ROOT=C:\Users\Abhiranjan\Downloads\flutter"
set "FLUTTER_BAT=%FLUTTER_ROOT%\bin\flutter.bat"
cd /d C:\MySchool-Pro

echo === flutter analyze === > step31_log.txt
call "%FLUTTER_BAT%" analyze >> step31_log.txt 2>&1
echo analyze exit code %errorlevel% >> step31_log.txt

echo === flutter build web === >> step31_log.txt
call "%FLUTTER_BAT%" build web >> step31_log.txt 2>&1
echo build exit code %errorlevel% >> step31_log.txt

echo DONE >> step31_log.txt
