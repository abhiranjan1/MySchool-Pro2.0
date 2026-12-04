git config --global --add safe.directory C:/MySchool-Pro
@echo off
cd /d C:\MySchool-Pro
echo === add === > push_log.txt
git add -A >> push_log.txt 2>&1
echo === commit === >> push_log.txt
git commit -m "Update EduConnect implementation" >> push_log.txt 2>&1
echo === remote === >> push_log.txt
git remote set-url origin https://github.com/abhiranjan1/MySchool-Pro2.0.git >> push_log.txt 2>&1
echo === push === >> push_log.txt
git push -u origin main --force >> push_log.txt 2>&1
echo === DONE === >> push_log.txt
pause
