@echo off
set "PATH=%PATH%;C:\flutter\bin"
cd /d C:\MySchool-Pro2.0
echo === dart run tool/export_mock_data.dart === > step53_log.txt
call dart run tool/export_mock_data.dart >> step53_log.txt 2>&1
echo === DONE === >> step53_log.txt
