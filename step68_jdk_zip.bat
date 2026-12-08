@echo off
setlocal enabledelayedexpansion
set "LOGFILE=C:\MySchool-Pro2.0\step68_log.txt"
echo === step68: portable JDK via zip (no admin/UAC needed) === > "%LOGFILE%"

set "JDKROOT=C:\MySchool-Pro2.0\tools\jdk21"
if not exist "C:\MySchool-Pro2.0\tools" mkdir "C:\MySchool-Pro2.0\tools"

echo === downloading Microsoft OpenJDK 21 zip (portable, no install) === >> "%LOGFILE%"
curl.exe -L -o "C:\MySchool-Pro2.0\tools\jdk21.zip" "https://aka.ms/download-jdk/microsoft-jdk-21.0.13-windows-x64.zip" >> "%LOGFILE%" 2>&1

echo === verifying download === >> "%LOGFILE%"
if not exist "C:\MySchool-Pro2.0\tools\jdk21.zip" (
  echo ERROR: zip did not download. >> "%LOGFILE%"
  echo === DONE (failed) === >> "%LOGFILE%"
  goto :eof
)
for %%F in ("C:\MySchool-Pro2.0\tools\jdk21.zip") do echo zip size: %%~zF bytes >> "%LOGFILE%"

echo === extracting === >> "%LOGFILE%"
powershell -NoProfile -Command "Expand-Archive -LiteralPath 'C:\MySchool-Pro2.0\tools\jdk21.zip' -DestinationPath 'C:\MySchool-Pro2.0\tools\jdk21_extract' -Force" >> "%LOGFILE%" 2>&1

echo === locating extracted JDK home === >> "%LOGFILE%"
set "JDKHOME="
for /d %%D in ("C:\MySchool-Pro2.0\tools\jdk21_extract\jdk-*") do set "JDKHOME=%%D"
echo JDKHOME=!JDKHOME! >> "%LOGFILE%"

if not defined JDKHOME (
  echo ERROR: could not find extracted jdk-* folder. >> "%LOGFILE%"
  dir "C:\MySchool-Pro2.0\tools\jdk21_extract" >> "%LOGFILE%" 2>&1
  echo === DONE (failed) === >> "%LOGFILE%"
  goto :eof
)

echo === java -version === >> "%LOGFILE%"
"!JDKHOME!\bin\java.exe" -version >> "%LOGFILE%" 2>&1
echo === keytool check === >> "%LOGFILE%"
if exist "!JDKHOME!\bin\keytool.exe" (
  echo keytool found at !JDKHOME!\bin\keytool.exe >> "%LOGFILE%"
) else (
  echo ERROR: keytool.exe not found. >> "%LOGFILE%"
)
echo === DONE === >> "%LOGFILE%"
