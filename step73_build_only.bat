@echo off
setlocal enabledelayedexpansion
set "PATH=%PATH%;C:\flutter\bin"
set "LOGFILE=C:\MySchool-Pro2.0\step73_log.txt"
echo === step73: write key.properties + build appbundle + apk (release) === > "%LOGFILE%"

set "JDKHOME=C:\MySchool-Pro2.0\tools\jdk21_extract\jdk-21.0.13.1+2"
set "JAVA_HOME=%JDKHOME%"
set "PATH=%JDKHOME%\bin;%PATH%"

set "KPASS=43qnQj100Mn5glgHyu5LENej"
set "KPROPS=C:\MySchool-Pro2.0\android\key.properties"

echo === writing android\key.properties === >> "%LOGFILE%"
(
  echo storePassword=%KPASS%
  echo keyPassword=%KPASS%
  echo keyAlias=upload
  echo storeFile=C:/MySchool-Pro2.0/android/upload-keystore.jks
) > "%KPROPS%"

echo === key.properties written, contents: === >> "%LOGFILE%"
type "%KPROPS%" >> "%LOGFILE%" 2>&1

cd /d C:\MySchool-Pro2.0

echo === flutter build appbundle --release === >> "%LOGFILE%"
call flutter build appbundle --release >> "%LOGFILE%" 2>&1
echo appbundle exit code: %ERRORLEVEL% >> "%LOGFILE%"

echo === flutter build apk --release === >> "%LOGFILE%"
call flutter build apk --release >> "%LOGFILE%" 2>&1
echo apk exit code: %ERRORLEVEL% >> "%LOGFILE%"

echo === DONE === >> "%LOGFILE%"
