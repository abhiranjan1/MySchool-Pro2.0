@echo off
cd /d C:\MySchool-Pro2.0
echo ===STATUS=== > step118_log.txt
git status >> step118_log.txt 2>&1
echo ===LOG5=== >> step118_log.txt
git log --oneline -5 >> step118_log.txt 2>&1
echo ===FETCH=== >> step118_log.txt
git fetch >> step118_log.txt 2>&1
echo ===DIFF_REMOTE=== >> step118_log.txt
git log --oneline HEAD..origin/main >> step118_log.txt 2>&1
echo ===README=== >> step118_log.txt
type README.md >> step118_log.txt 2>&1
echo DONE_ALL >> step118_log.txt
