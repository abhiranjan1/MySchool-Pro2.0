@echo off
cd /d C:\MySchool-Pro2.0
echo === setting placeholder secret RAZORPAY_KEY_ID === > step84_log.txt
echo PLACEHOLDER_SET_REAL_KEY_LATER| call firebase functions:secrets:set RAZORPAY_KEY_ID --data-file - >> step84_log.txt 2>&1
echo === exit code: %errorlevel% === >> step84_log.txt

echo === setting placeholder secret RAZORPAY_KEY_SECRET === >> step84_log.txt
echo PLACEHOLDER_SET_REAL_KEY_LATER| call firebase functions:secrets:set RAZORPAY_KEY_SECRET --data-file - >> step84_log.txt 2>&1
echo === exit code: %errorlevel% === >> step84_log.txt

echo === firebase deploy --only firestore:rules,functions === >> step84_log.txt
call firebase deploy --only firestore:rules,functions >> step84_log.txt 2>&1
echo === deploy exit code: %errorlevel% === >> step84_log.txt

echo === DONE === >> step84_log.txt
