@echo off
cd /d C:\MySchool-Pro2.0
echo ===DEPLOY_INDEXES=== > C:\MySchool-Pro2.0\step101_log.txt
call firebase deploy --only firestore:indexes >> C:\MySchool-Pro2.0\step101_log.txt 2>&1
echo INDEXES_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step101_log.txt
echo ===COMMIT_PUSH=== >> C:\MySchool-Pro2.0\step101_log.txt
call git add -A >> C:\MySchool-Pro2.0\step101_log.txt 2>&1
call git commit -m "Add missing composite index for leave requests query" -m "The admin Leave Approvals / dashboard leave-requests list queries leaves where schoolId == X orderBy startDate desc, which Firestore cannot serve without a composite index - this was causing a failed-precondition error and a blank/error dashboard. Added the index to firestore.indexes.json and deployed it." -m "" -m "Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01UhCLixtxsviVtCbYJQcn3o" >> C:\MySchool-Pro2.0\step101_log.txt 2>&1
echo COMMIT_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step101_log.txt
call git push origin main >> C:\MySchool-Pro2.0\step101_log.txt 2>&1
echo PUSH_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step101_log.txt
echo DONE_ALL >> C:\MySchool-Pro2.0\step101_log.txt
