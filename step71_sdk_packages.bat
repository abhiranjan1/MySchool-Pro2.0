@echo off
setlocal enabledelayedexpansion
set "PATH=%PATH%;C:\flutter\bin"
set "LOGFILE=C:\MySchool-Pro2.0\step71_log.txt"
echo === step71: accept licenses via known hashes + install SDK packages === > "%LOGFILE%"

set "JDKHOME=C:\MySchool-Pro2.0\tools\jdk21_extract\jdk-21.0.13.1+2"
set "JAVA_HOME=%JDKHOME%"
set "PATH=%JDKHOME%\bin;%PATH%"

set "SDKROOT=C:\Android\sdk"
set "SDKMGR=%SDKROOT%\cmdline-tools\latest\bin\sdkmanager.bat"

echo === writing license acceptance files directly (avoids interactive prompt) === >> "%LOGFILE%"
if not exist "%SDKROOT%\licenses" mkdir "%SDKROOT%\licenses"

> "%SDKROOT%\licenses\android-sdk-license" (
  echo 8933bad161af4178b1185d1a37fbf41ea5269c55
  echo d56f5187479451eabf01fb78af6dfcb131a6481e
  echo 24333f8a63b6825ea9c5514f83c2829b004d1fee
)
> "%SDKROOT%\licenses\android-sdk-preview-license" (
  echo 84831b9409646a918e30573bab4c9c91346d8abd
)
> "%SDKROOT%\licenses\android-sdk-arm-dbt-license" (
  echo 859f317696f67ef3d7f30a50a5560e7834b43903
)
> "%SDKROOT%\licenses\intel-android-extra-license" (
  echo d975f751698a77b662f1254ddbeed3901e976f5
)
> "%SDKROOT%\licenses\google-gdk-license" (
  echo 33b6a2b64607f11b759f320ef9dff4ae5c47d97a
)

echo === installing platform-tools, platform, build-tools (licenses pre-accepted) === >> "%LOGFILE%"
echo y| call "%SDKMGR%" --sdk_root="%SDKROOT%" "platform-tools" "platforms;android-35" "build-tools;35.0.0" >> "%LOGFILE%" 2>&1

echo === verifying install === >> "%LOGFILE%"
dir "%SDKROOT%\platform-tools" >> "%LOGFILE%" 2>&1
dir "%SDKROOT%\platforms" >> "%LOGFILE%" 2>&1
dir "%SDKROOT%\build-tools" >> "%LOGFILE%" 2>&1

echo === writing android/local.properties === >> "%LOGFILE%"
> "C:\MySchool-Pro2.0\android\local.properties" (
  echo sdk.dir=C:/Android/sdk
)

echo === flutter config --android-sdk === >> "%LOGFILE%"
call flutter config --android-sdk "%SDKROOT%" >> "%LOGFILE%" 2>&1

echo === DONE === >> "%LOGFILE%"
