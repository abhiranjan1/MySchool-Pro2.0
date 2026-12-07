@echo off
set LOG=C:\MySchool-Pro2.0\cleanup_log.txt
echo === cleanup === > "%LOG%"
cd /d C:\MySchool-Pro2.0
if exist "lib\presentation\screens\admin\module_placeholder_screen.dart" (
  del "lib\presentation\screens\admin\module_placeholder_screen.dart"
  echo deleted module_placeholder_screen.dart >> "%LOG%"
) else (
  echo module_placeholder_screen.dart already gone >> "%LOG%"
)
echo === DONE === >> "%LOG%"
