@echo off
setlocal
set "FLUTTER_ROOT=C:\Users\Abhiranjan\Downloads\flutter"
set "FLUTTER_BAT=%FLUTTER_ROOT%\bin\flutter.bat"
set "DART_BAT=%FLUTTER_ROOT%\bin\dart.bat"
cd /d C:\MySchool-Pro

echo === dart format check === > step10_log.txt
call "%DART_BAT%" format --output=none --set-exit-if-changed . >> step10_log.txt 2>&1
echo format exit code %errorlevel% >> step10_log.txt

echo === flutter analyze === >> step10_log.txt
call "%FLUTTER_BAT%" analyze >> step10_log.txt 2>&1
echo analyze exit code %errorlevel% >> step10_log.txt

echo DONE >> step10_log.txt
