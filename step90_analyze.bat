@echo off
cd /d C:\MySchool-Pro2.0
echo === flutter analyze (checking the E2E fixes compile cleanly) === > step90_log.txt
call flutter analyze --no-fatal-infos >> step90_log.txt 2>&1
echo === analyze exit code: %errorlevel% === >> step90_log.txt
echo === DONE === >> step90_log.txt
