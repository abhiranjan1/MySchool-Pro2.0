@echo off
setlocal
set "FLUTTER_ROOT=C:\Users\Abhiranjan\Downloads\flutter"
set "FLUTTER_BAT=%FLUTTER_ROOT%\bin\flutter.bat"
cd /d C:\MySchool-Pro

echo === flutter test === > step15_log.txt
call "%FLUTTER_BAT%" test >> step15_log.txt 2>&1
echo test exit code %errorlevel% >> step15_log.txt
echo DONE >> step15_log.txt
