@echo off
setlocal enabledelayedexpansion
set "PATH=%PATH%;C:\flutter\bin"
set "LOGFILE=C:\MySchool-Pro2.0\step65_log.txt"
echo === step65: Android release build === > "%LOGFILE%"

rem --- locate a JDK keytool ---
set "KEYTOOL="
if exist "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" set "KEYTOOL=C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe"
if not defined KEYTOOL if exist "%JAVA_HOME%\bin\keytool.exe" set "KEYTOOL=%JAVA_HOME%\bin\keytool.exe"
if not defined KEYTOOL (
  for /f "delims=" %%K in ('where keytool 2^>nul') do if not defined KEYTOOL set "KEYTOOL=%%K"
)
echo KEYTOOL=%KEYTOOL% >> "%LOGFILE%"

if not defined KEYTOOL (
  echo ERROR: keytool not found on this machine. Cannot generate a release keystore. >> "%LOGFILE%"
  echo === DONE (failed) === >> "%LOGFILE%"
  goto :eof
)

set "KS=C:\MySchool-Pro2.0\android\upload-keystore.jks"
set "KPROPS=C:\MySchool-Pro2.0\android\key.properties"
set "KPASS=43qnQj100Mn5glgHyu5LENej"

if exist "%KS%" (
  echo Keystore already exists at %KS%, skipping generation. >> "%LOGFILE%"
) else (
  echo === generating upload keystore === >> "%LOGFILE%"
  "%KEYTOOL%" -genkeypair -v -storetype JKS -keystore "%KS%" -alias upload -keyalg RSA -keysize 2048 -validity 10000 -storepass %KPASS% -keypass %KPASS% -dname "CN=EduConnect Pro, OU=Mobile, O=EduConnect, L=Bengaluru, ST=Karnataka, C=IN" >> "%LOGFILE%" 2>&1
)

if not exist "%KS%" (
  echo ERROR: keystore generation failed, %KS% not found. >> "%LOGFILE%"
  echo === DONE (failed) === >> "%LOGFILE%"
  goto :eof
)

echo === writing android\key.properties === >> "%LOGFILE%"
> "%KPROPS%" (
  echo storePassword=%KPASS%
  echo keyPassword=%KPASS%
  echo keyAlias=upload
  echo storeFile=C:/MySchool-Pro2.0/android/upload-keystore.jks
)

cd /d C:\MySchool-Pro2.0

echo === flutter build appbundle --release === >> "%LOGFILE%"
call flutter build appbundle --release >> "%LOGFILE%" 2>&1

echo === flutter build apk --release === >> "%LOGFILE%"
call flutter build apk --release >> "%LOGFILE%" 2>&1

echo === DONE === >> "%LOGFILE%"
