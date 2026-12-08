@echo off
setlocal enabledelayedexpansion
set "PATH=%PATH%;C:\flutter\bin"
set "LOGFILE=C:\MySchool-Pro2.0\step72_log.txt"
echo === step72: Android release build (keystore + appbundle + apk) === > "%LOGFILE%"

set "JDKHOME=C:\MySchool-Pro2.0\tools\jdk21_extract\jdk-21.0.13.1+2"
set "JAVA_HOME=%JDKHOME%"
set "PATH=%JDKHOME%\bin;%PATH%"
set "KEYTOOL=%JDKHOME%\bin\keytool.exe"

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

echo === flutter doctor -v (confirm android toolchain now green) === >> "%LOGFILE%"
call flutter doctor -v >> "%LOGFILE%" 2>&1

echo === flutter build appbundle --release === >> "%LOGFILE%"
call flutter build appbundle --release >> "%LOGFILE%" 2>&1

echo === flutter build apk --release === >> "%LOGFILE%"
call flutter build apk --release >> "%LOGFILE%" 2>&1

echo === DONE === >> "%LOGFILE%"
