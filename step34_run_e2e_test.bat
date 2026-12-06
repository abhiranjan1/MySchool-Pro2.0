@echo off
cd /d C:\MySchool-Pro
echo === flutter test full_app_navigation_test === > step34_log.txt
call flutter test test\full_app_navigation_test.dart >> step34_log.txt 2>&1
echo. >> step34_log.txt
echo === flutter test login_flow_test === >> step34_log.txt
call flutter test test\login_flow_test.dart >> step34_log.txt 2>&1
echo DONE >> step34_log.txt
