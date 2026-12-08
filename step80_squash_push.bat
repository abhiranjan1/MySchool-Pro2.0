@echo off
cd /d C:\MySchool-Pro2.0
echo === git reset --soft HEAD~2 (squash the 2 unpushed commits so the large JDK blobs never existed in pushed history) === > step80_log.txt
git reset --soft HEAD~2 >> step80_log.txt 2>&1
echo === reset exit code: %errorlevel% === >> step80_log.txt

echo === git add .firebaserc (restore missing project alias file) === >> step80_log.txt
git add .firebaserc >> step80_log.txt 2>&1

echo === git commit (single clean commit) === >> step80_log.txt
git commit -m "Add Firestore-backed leave requests module, school-admin/teacher login creation, class/section dropdowns across Attendance/Timetable/Homework/Online Classes/Study Materials, and restore .firebaserc" >> step80_log.txt 2>&1
echo === commit exit code: %errorlevel% === >> step80_log.txt

echo === git log --oneline -5 === >> step80_log.txt
git log --oneline -5 >> step80_log.txt 2>&1

echo === git push === >> step80_log.txt
git push >> step80_log.txt 2>&1
echo === git push exit code: %errorlevel% === >> step80_log.txt

echo === firebase deploy --only firestore:rules,functions === >> step80_log.txt
call firebase deploy --only firestore:rules,functions >> step80_log.txt 2>&1
echo === rules/functions deploy exit code: %errorlevel% === >> step80_log.txt

echo === DONE === >> step80_log.txt
