@echo off
cd /d C:\MySchool-Pro2.0
echo === git log --oneline -10 === > step79_check_log.txt
git log --oneline -10 >> step79_check_log.txt 2>&1
echo === git log --oneline origin/main..HEAD === >> step79_check_log.txt
git log --oneline origin/main..HEAD >> step79_check_log.txt 2>&1
echo === git status === >> step79_check_log.txt
git status >> step79_check_log.txt 2>&1
echo === DONE === >> step79_check_log.txt
