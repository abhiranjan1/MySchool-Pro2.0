@echo off
setlocal enabledelayedexpansion
set "PATH=%PATH%;C:\flutter\bin"
set "LOGFILE=C:\MySchool-Pro2.0\step66_log.txt"
echo === step66: install JDK + Android SDK cmdline-tools === > "%LOGFILE%"

echo === winget --version === >> "%LOGFILE%"
where winget >> "%LOGFILE%" 2>&1
winget --version >> "%LOGFILE%" 2>&1

echo === installing Microsoft OpenJDK 21 via winget === >> "%LOGFILE%"
winget install --id Microsoft.OpenJDK.21 -e --silent --accept-package-agreements --accept-source-agreements >> "%LOGFILE%" 2>&1

rem Find the JDK bin dir (winget installs under Program Files\Microsoft\jdk-21.x.x.x-hotspot)
set "JDKBIN="
for /d %%D in ("C:\Program Files\Microsoft\jdk-21*") do set "JDKBIN=%%D\bin"
echo JDKBIN=!JDKBIN! >> "%LOGFILE%"

if not defined JDKBIN (
  echo ERROR: could not locate installed JDK bin directory. >> "%LOGFILE%"
  echo === DONE (failed at jdk) === >> "%LOGFILE%"
  goto :eof
)

set "PATH=%PATH%;!JDKBIN!"
echo === java -version === >> "%LOGFILE%"
"!JDKBIN!\java.exe" -version >> "%LOGFILE%" 2>&1
echo === keytool check === >> "%LOGFILE%"
if exist "!JDKBIN!\keytool.exe" (
  echo keytool found at !JDKBIN!\keytool.exe >> "%LOGFILE%"
) else (
  echo ERROR: keytool.exe not found in !JDKBIN! >> "%LOGFILE%"
)

rem --- Download Android commandline-tools ---
set "SDKROOT=C:\Android\sdk"
set "CLTZIP=C:\Android\commandlinetools.zip"
if not exist "C:\Android" mkdir "C:\Android"
if not exist "%SDKROOT%" mkdir "%SDKROOT%"

echo === downloading Android commandline-tools === >> "%LOGFILE%"
curl.exe -L -o "%CLTZIP%" "https://dl.google.com/android/repo/commandlinetools-win-11076708_latest.zip" >> "%LOGFILE%" 2>&1

echo === extracting commandline-tools === >> "%LOGFILE%"
powershell -NoProfile -Command "Expand-Archive -LiteralPath '%CLTZIP%' -DestinationPath 'C:\Android\clt_tmp' -Force" >> "%LOGFILE%" 2>&1

if not exist "%SDKROOT%\cmdline-tools\latest" mkdir "%SDKROOT%\cmdline-tools\latest"
xcopy /E /I /Y "C:\Android\clt_tmp\cmdline-tools\*" "%SDKROOT%\cmdline-tools\latest\" >> "%LOGFILE%" 2>&1

set "SDKMGR=%SDKROOT%\cmdline-tools\latest\bin\sdkmanager.bat"
echo SDKMGR=%SDKMGR% >> "%LOGFILE%"

if not exist "%SDKMGR%" (
  echo ERROR: sdkmanager not found after extraction. >> "%LOGFILE%"
  echo === DONE (failed at sdk extract) === >> "%LOGFILE%"
  goto :eof
)

echo === accepting licenses === >> "%LOGFILE%"
(for /l %%i in (1,1,15) do echo y) | call "%SDKMGR%" --licenses --sdk_root="%SDKROOT%" >> "%LOGFILE%" 2>&1

echo === installing platform-tools, platform, build-tools === >> "%LOGFILE%"
call "%SDKMGR%" --sdk_root="%SDKROOT%" "platform-tools" "platforms;android-35" "build-tools;35.0.0" >> "%LOGFILE%" 2>&1

echo === writing local.properties === >> "%LOGFILE%"
set "LOCALPROPS=C:\MySchool-Pro2.0\android\local.properties"
> "%LOCALPROPS%" (
  echo sdk.dir=C:/Android/sdk
)

echo === flutter config --android-sdk === >> "%LOGFILE%"
call flutter config --android-sdk "%SDKROOT%" >> "%LOGFILE%" 2>&1

echo === flutter doctor -v (recheck) === >> "%LOGFILE%"
call flutter doctor -v >> "%LOGFILE%" 2>&1

echo === DONE === >> "%LOGFILE%"
