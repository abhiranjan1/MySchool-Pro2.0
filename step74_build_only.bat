@echo off
setlocal enabledelayedexpansion
set "PATH=%PATH%;C:\flutter\bin"
set "LOGFILE=C:\MySchool-Pro2.0\step74_log.txt"
echo === step74: build appbundle + apk (release) with Gradle 9.3.1 === > "%LOGFILE%"

set "JDKHOME=C:\MySchool-Pro2.0\tools\jdk21_extract\jdk-21.0.13.1+2"
set "JAVA_HOME=%JDKHOME%"
set "PATH=%JDKHOME%\bin;%PATH%"

cd /d C:\MySchool-Pro2.0

echo === flutter build appbundle --release === >> "%LOGFILE%"
call flutter build appbundle --release >> "%LOGFILE%" 2>&1
echo appbundle exit code: %ERRORLEVEL% >> "%LOGFILE%"

echo === flutter build apk --release === >> "%LOGFILE%"
call flutter build apk --release >> "%LOGFILE%" 2>&1
echo apk exit code: %ERRORLEVEL% >> "%LOGFILE%"

echo === DONE === >> "%LOGFILE%"
