@echo off
setlocal
set "FLUTTER_ROOT=C:\Users\Abhiranjan\Downloads\flutter"
set "FLUTTER_BAT=%FLUTTER_ROOT%\bin\flutter.bat"
cd /d C:\MySchool-Pro

echo === flutter test === > step16_log.txt
call "%FLUTTER_BAT%" test >> step16_log.txt 2>&1
echo test exit code %errorlevel% >> step16_log.txt
echo DONE >> step16_log.txt
