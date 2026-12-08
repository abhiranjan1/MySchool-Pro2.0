@echo off
cd /d C:\MySchool-Pro2.0
echo === retry the 3 Eventarc-triggered functions (propagation delay was expected) === > step89_log.txt
(echo 1)| call firebase deploy --only functions:onNoticeCreated,functions:onHomeworkCreated,functions:onExamResultCreated >> step89_log.txt 2>&1
echo === deploy exit code: %errorlevel% === >> step89_log.txt
echo === DONE === >> step89_log.txt
