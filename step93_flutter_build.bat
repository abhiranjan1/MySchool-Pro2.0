@echo off
cd /d C:\MySchool-Pro2.0
set "JAVA_HOME=C:\MySchool-Pro2.0\tools\jdk21_extract\jdk-21.0.13.1+2"
set "PATH=%JAVA_HOME%\bin;%PATH%"
echo ===ANALYZE=== > C:\MySchool-Pro2.0\step93_log.txt
call flutter analyze --no-fatal-infos >> C:\MySchool-Pro2.0\step93_log.txt 2>&1
echo ANALYZE_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step93_log.txt
echo ===BUILD_WEB=== >> C:\MySchool-Pro2.0\step93_log.txt
call flutter build web --release >> C:\MySchool-Pro2.0\step93_log.txt 2>&1
echo BUILD_WEB_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step93_log.txt
echo DONE_ALL >> C:\MySchool-Pro2.0\step93_log.txt
