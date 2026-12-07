@echo off
setlocal
set LOG=C:\MySchool-Pro2.0\flutter_fix_log.txt
echo === start === > "%LOG%"

if exist C:\flutter_gitclone (
  echo Removing previous partial attempt... >> "%LOG%"
  rmdir /s /q C:\flutter_gitclone
)

echo === cloning Flutter stable (shallow) === >> "%LOG%"
git clone -b stable --depth 1 https://github.com/flutter/flutter.git C:\flutter_gitclone >> "%LOG%" 2>&1
echo === clone exit code %ERRORLEVEL% === >> "%LOG%"
if %ERRORLEVEL% NEQ 0 (
  echo CLONE FAILED - leaving existing C:\flutter untouched >> "%LOG%"
  echo === DONE === >> "%LOG%"
  goto :end
)

echo === testing new SDK === >> "%LOG%"
call C:\flutter_gitclone\bin\flutter --version >> "%LOG%" 2>&1
echo === test exit code %ERRORLEVEL% === >> "%LOG%"
if %ERRORLEVEL% NEQ 0 (
  echo TEST FAILED - leaving existing C:\flutter untouched, new clone kept at C:\flutter_gitclone for inspection >> "%LOG%"
  echo === DONE === >> "%LOG%"
  goto :end
)

echo === swapping C:\flutter to the working clone === >> "%LOG%"
if exist C:\flutter_broken_backup (
  rmdir /s /q C:\flutter_broken_backup
)
ren C:\flutter flutter_broken_backup
ren C:\flutter_gitclone flutter

echo === verifying swapped C:\flutter === >> "%LOG%"
call C:\flutter\bin\flutter --version >> "%LOG%" 2>&1
echo === verify exit code %ERRORLEVEL% === >> "%LOG%"
echo === DONE === >> "%LOG%"

:end
