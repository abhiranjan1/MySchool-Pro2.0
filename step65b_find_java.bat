@echo off
set "PATH=%PATH%;C:\flutter\bin"
set "LOGFILE=C:\MySchool-Pro2.0\step65b_log.txt"
echo === flutter doctor -v === > "%LOGFILE%"
call flutter doctor -v >> "%LOGFILE%" 2>&1
echo === java_home env === >> "%LOGFILE%"
echo JAVA_HOME=%JAVA_HOME% >> "%LOGFILE%"
echo === where java === >> "%LOGFILE%"
where java >> "%LOGFILE%" 2>&1
echo === where keytool === >> "%LOGFILE%"
where keytool >> "%LOGFILE%" 2>&1
echo === search common roots for keytool.exe (may take a bit) === >> "%LOGFILE%"
dir /s /b "C:\Program Files\keytool.exe" >> "%LOGFILE%" 2>&1
dir /s /b "C:\Program Files (x86)\keytool.exe" >> "%LOGFILE%" 2>&1
if exist "%LOCALAPPDATA%\Android" dir /s /b "%LOCALAPPDATA%\Android\keytool.exe" >> "%LOGFILE%" 2>&1
if exist "%USERPROFILE%\AppData\Local\Android" dir /s /b "%USERPROFILE%\AppData\Local\Android\keytool.exe" >> "%LOGFILE%" 2>&1
echo === DONE === >> "%LOGFILE%"
