@echo off
set "PATH=%PATH%;C:\flutter\bin"
cd /d C:\MySchool-Pro2.0
if exist tool\export_mock_data.dart del tool\export_mock_data.dart
echo === flutter test test/export_mock_data_test.dart === > step54_log.txt
call flutter test test/export_mock_data_test.dart >> step54_log.txt 2>&1
echo === DONE === >> step54_log.txt
