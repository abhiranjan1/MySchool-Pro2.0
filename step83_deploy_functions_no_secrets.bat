@echo off
cd /d C:\MySchool-Pro2.0
echo === firebase deploy: rules + functions that do NOT need Razorpay secrets === > step83_log.txt
call firebase deploy --only firestore:rules,functions:createSchoolAdmin,functions:createSchoolUser,functions:onNoticeCreated,functions:onHomeworkCreated,functions:onExamResultCreated,functions:markAttendanceByQr,functions:askHomeworkHelper >> step83_log.txt 2>&1
echo === exit code: %errorlevel% === >> step83_log.txt
echo === DONE === >> step83_log.txt
