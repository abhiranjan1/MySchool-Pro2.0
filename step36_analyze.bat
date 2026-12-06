@echo off
cd /d C:\MySchool-Pro2.0
echo === flutter analyze === > step36_log.txt
call flutter analyze >> step36_log.txt 2>&1
echo DONE >> step36_log.txt
