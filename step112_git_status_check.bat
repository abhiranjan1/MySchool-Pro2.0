@echo off
cd /d C:\MySchool-Pro2.0
echo ===GIT_STATUS=== > step112_log.txt
git status >> step112_log.txt 2>&1
echo ===UNPUSHED_COMMITS=== >> step112_log.txt
git log --oneline origin/main..HEAD >> step112_log.txt 2>&1
echo ===BEHIND_REMOTE=== >> step112_log.txt
git fetch origin >> step112_log.txt 2>&1
git log --oneline HEAD..origin/main >> step112_log.txt 2>&1
echo ===LAST_5_COMMITS=== >> step112_log.txt
git log --oneline -5 >> step112_log.txt 2>&1
echo DONE_ALL >> step112_log.txt
