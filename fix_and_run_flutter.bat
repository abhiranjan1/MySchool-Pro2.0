@echo off
setlocal
set "FLUTTER_BIN=C:\flutter\bin"

echo ============================================
echo  Fixing Flutter PATH
echo ============================================
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$p=[Environment]::GetEnvironmentVariable('Path','User'); if ($null -eq $p) { $p='' }; if ($p -notlike '*C:\flutter\bin*') { [Environment]::SetEnvironmentVariable('Path', ($p.TrimEnd(';') + ';C:\flutter\bin'), 'User'); Write-Host 'Added C:\flutter\bin to your permanent User PATH.' } else { Write-Host 'C:\flutter\bin is already in your User PATH.' }"

set "PATH=%PATH%;%FLUTTER_BIN%"

cd /d C:\MySchool-Pro2.0

echo.
echo ============================================
echo  flutter --version
echo ============================================
flutter --version

echo.
echo ============================================
echo  flutter pub get
echo ============================================
flutter pub get

echo.
echo ============================================
echo  Available devices (flutter devices)
echo ============================================
flutter devices

echo.
echo ============================================
echo  Done. PATH is fixed permanently (new terminals
echo  will have "flutter" available automatically).
echo  To launch the app, run:   flutter run
echo  (or flutter run -d ^<device id^> for a specific
echo  device from the list above)
echo ============================================
pause
