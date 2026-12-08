@echo off
setlocal enabledelayedexpansion
set "PATH=%PATH%;C:\flutter\bin"
set "LOGFILE=C:\MySchool-Pro2.0\step70_log.txt"
echo === step70: Android SDK cmdline-tools setup (retry correct URL) === > "%LOGFILE%"

set "JDKHOME=C:\MySchool-Pro2.0\tools\jdk21_extract\jdk-21.0.13.1+2"
set "JAVA_HOME=%JDKHOME%"
set "PATH=%JDKHOME%\bin;%PATH%"

set "SDKROOT=C:\Android\sdk"
if not exist "C:\Android" mkdir "C:\Android"
if not exist "%SDKROOT%" mkdir "%SDKROOT%"

echo === downloading Android commandline-tools (build 14742923) === >> "%LOGFILE%"
curl.exe -L -o "C:\Android\commandlinetools2.zip" "https://dl.google.com/android/repository/commandlinetools-win-14742923_latest.zip" >> "%LOGFILE%" 2>&1
for %%F in ("C:\Android\commandlinetools2.zip") do echo zip size: %%~zF bytes >> "%LOGFILE%"

echo === extracting commandline-tools === >> "%LOGFILE%"
powershell -NoProfile -Command "Expand-Archive -LiteralPath 'C:\Android\commandlinetools2.zip' -DestinationPath 'C:\Android\clt_tmp2' -Force" >> "%LOGFILE%" 2>&1

if not exist "%SDKROOT%\cmdline-tools\latest" mkdir "%SDKROOT%\cmdline-tools\latest"
xcopy /E /I /Y "C:\Android\clt_tmp2\cmdline-tools\*" "%SDKROOT%\cmdline-tools\latest\" >> "%LOGFILE%" 2>&1

set "SDKMGR=%SDKROOT%\cmdline-tools\latest\bin\sdkmanager.bat"
echo SDKMGR=%SDKMGR% >> "%LOGFILE%"

if not exist "%SDKMGR%" (
  echo ERROR: sdkmanager not found after extraction. >> "%LOGFILE%"
  dir "%SDKROOT%\cmdline-tools\latest" >> "%LOGFILE%" 2>&1
  echo === DONE (failed) === >> "%LOGFILE%"
  goto :eof
)

echo === accepting licenses === >> "%LOGFILE%"
(for /l %%i in (1,1,15) do echo y) | call "%SDKMGR%" --licenses --sdk_root="%SDKROOT%" >> "%LOGFILE%" 2>&1

echo === installing platform-tools, platform, build-tools === >> "%LOGFILE%"
call "%SDKMGR%" --sdk_root="%SDKROOT%" "platform-tools" "platforms;android-35" "build-tools;35.0.0" >> "%LOGFILE%" 2>&1

echo === writing android/local.properties === >> "%LOGFILE%"
> "C:\MySchool-Pro2.0\android\local.properties" (
  echo sdk.dir=C:/Android/sdk
)

echo === flutter config --android-sdk === >> "%LOGFILE%"
call flutter config --android-sdk "%SDKROOT%" >> "%LOGFILE%" 2>&1

echo === DONE === >> "%LOGFILE%"
