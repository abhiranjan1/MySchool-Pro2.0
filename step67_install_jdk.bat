@echo off
setlocal enabledelayedexpansion
set "LOGFILE=C:\MySchool-Pro2.0\step67_log.txt"
echo === step67: install JDK (retry) === > "%LOGFILE%"

echo === installing Microsoft OpenJDK 21 via winget (retry) === >> "%LOGFILE%"
winget install --id Microsoft.OpenJDK.21 -e --silent --accept-package-agreements --accept-source-agreements >> "%LOGFILE%" 2>&1

set "JDKBIN="
for /d %%D in ("C:\Program Files\Microsoft\jdk-21*") do set "JDKBIN=%%D\bin"
echo JDKBIN=!JDKBIN! >> "%LOGFILE%"

if not defined JDKBIN (
  echo ERROR: could not locate installed JDK bin directory. >> "%LOGFILE%"
  echo === DONE (failed) === >> "%LOGFILE%"
  goto :eof
)

echo === java -version === >> "%LOGFILE%"
"!JDKBIN!\java.exe" -version >> "%LOGFILE%" 2>&1
if exist "!JDKBIN!\keytool.exe" (
  echo keytool found at !JDKBIN!\keytool.exe >> "%LOGFILE%"
) else (
  echo ERROR: keytool.exe not found in !JDKBIN! >> "%LOGFILE%"
)
echo === DONE === >> "%LOGFILE%"
