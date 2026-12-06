@echo off
setlocal
set "FLUTTER_ROOT=C:\Users\Abhiranjan\Downloads\flutter"
set "FLUTTER_BAT=%FLUTTER_ROOT%\bin\flutter.bat"
cd /d C:\MySchool-Pro

echo === flutter test full_app_navigation_test === > step32_log.txt
call "%FLUTTER_BAT%" test test\full_app_navigation_test.dart >> step32_log.txt 2>&1
echo test exit code %errorlevel% >> step32_log.txt

echo DONE >> step32_log.txt
