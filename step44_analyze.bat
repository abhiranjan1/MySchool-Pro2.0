@echo off
set "PATH=%PATH%;C:\flutter\bin"
cd /d C:\MySchool-Pro2.0
echo === flutter analyze (post QA-fix verification) === > step44_log.txt
call flutter analyze >> step44_log.txt 2>&1
echo === DONE === >> step44_log.txt
