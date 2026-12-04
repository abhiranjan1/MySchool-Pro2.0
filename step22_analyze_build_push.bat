@echo off
setlocal
set "FLUTTER_ROOT=C:\Users\Abhiranjan\Downloads\flutter"
set "FLUTTER_BAT=%FLUTTER_ROOT%\bin\flutter.bat"
cd /d C:\MySchool-Pro

echo === flutter analyze === > step22_log.txt
call "%FLUTTER_BAT%" analyze >> step22_log.txt 2>&1
echo analyze exit code %errorlevel% >> step22_log.txt

echo === flutter build web === >> step22_log.txt
call "%FLUTTER_BAT%" build web >> step22_log.txt 2>&1
echo build exit code %errorlevel% >> step22_log.txt

echo === git add/commit/push === >> step22_log.txt
git add -A >> step22_log.txt 2>&1
git commit -m "Fix [core/no-app] crash across the app: lazily resolve FirebaseFirestore.instance in all 18 repository implementations" >> step22_log.txt 2>&1
git push >> step22_log.txt 2>&1

echo DONE >> step22_log.txt
