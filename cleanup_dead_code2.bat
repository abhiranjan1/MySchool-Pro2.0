@echo off
set LOG=C:\MySchool-Pro2.0\cleanup_log2.txt
echo === cleanup 2 === > "%LOG%"
cd /d C:\MySchool-Pro2.0
if exist "flutter_ci_new.yml" (
  del "flutter_ci_new.yml"
  echo deleted flutter_ci_new.yml >> "%LOG%"
) else (
  echo flutter_ci_new.yml already gone >> "%LOG%"
)
if exist "_new_flutter_ci.yml" (
  copy /Y "_new_flutter_ci.yml" ".github\workflows\flutter_ci.yml" >> "%LOG%" 2>&1
  del "_new_flutter_ci.yml"
  echo installed new .github\workflows\flutter_ci.yml >> "%LOG%"
) else (
  echo _new_flutter_ci.yml not found — workflow NOT updated >> "%LOG%"
)
echo === DONE === >> "%LOG%"
