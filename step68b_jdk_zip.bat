@echo off
setlocal enabledelayedexpansion
set "LOGFILE=C:\MySchool-Pro2.0\step68b_log.txt"
echo === step68b: portable JDK via zip (correct URL) === > "%LOGFILE%"

if not exist "C:\MySchool-Pro2.0\tools" mkdir "C:\MySchool-Pro2.0\tools"

echo === downloading Microsoft OpenJDK 21 zip === >> "%LOGFILE%"
curl.exe -L -o "C:\MySchool-Pro2.0\tools\jdk21b.zip" "https://aka.ms/download-jdk/microsoft-jdk-21-windows-x64.zip" >> "%LOGFILE%" 2>&1

for %%F in ("C:\MySchool-Pro2.0\tools\jdk21b.zip") do echo zip size: %%~zF bytes >> "%LOGFILE%"

echo === extracting === >> "%LOGFILE%"
powershell -NoProfile -Command "Expand-Archive -LiteralPath 'C:\MySchool-Pro2.0\tools\jdk21b.zip' -DestinationPath 'C:\MySchool-Pro2.0\tools\jdk21_extract' -Force" >> "%LOGFILE%" 2>&1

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
if exist "!JDKHOME!\bin\keytool.exe" (
  echo keytool found at !JDKHOME!\bin\keytool.exe >> "%LOGFILE%"
) else (
  echo ERROR: keytool.exe not found. >> "%LOGFILE%"
)
echo === DONE === >> "%LOGFILE%"
