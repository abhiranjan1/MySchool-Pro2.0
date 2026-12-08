@echo off
cd /d C:\MySchool-Pro2.0\functions
echo === node seed.js === > ..\step56_log.txt
call node seed.js >> ..\step56_log.txt 2>&1
echo === DONE === >> ..\step56_log.txt
