@echo off
setlocal
set "FLUTTER_ROOT=C:\Users\Abhiranjan\Downloads\flutter"
set "FLUTTER_BAT=%FLUTTER_ROOT%\bin\flutter.bat"
cd /d C:\MySchool-Pro

echo === build web (with firebase fix) === > step8_log.txt
call "%FLUTTER_BAT%" build web >> step8_log.txt 2>&1
echo build exit code %errorlevel% >> step8_log.txt

echo === git add/commit/push === >> step8_log.txt
call git add -A >> step8_log.txt 2>&1
call git commit -m "Fix login crash: defer Firebase instance resolution" -m "FirebaseAuthRemoteDataSource was eagerly resolving FirebaseAuth.instance and FirebaseFirestore.instance in its constructor. Since this project runs in demo mode with no real Firebase project configured, Firebase.initializeApp() fails silently in main.dart, so any access to FirebaseAuth.instance throws [core/no-app]. Riverpod constructs this class as soon as the auth provider is touched, regardless of demo/real mode, which crashed every login attempt. Fix: resolve FirebaseAuth/FirebaseFirestore lazily via getters, only touched by real (non-demo) sign-in paths." -m "Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01UhCLix1nsX46YCAwJXDDdx" >> step8_log.txt 2>&1
call git push origin main >> step8_log.txt 2>&1
echo git exit code %errorlevel% >> step8_log.txt

echo === stopping any server on 8899 === >> step8_log.txt
for /f "tokens=5" %%p in ('netstat -ano ^| findstr :8899 ^| findstr LISTENING') do (taskkill /F /PID %%p >> step8_log.txt 2>&1)

echo === starting static server on 8899 (fresh build) === >> step8_log.txt
start "StaticServer" /min python -m http.server 8899 --directory build\web
echo server launch attempted >> step8_log.txt
echo DONE >> step8_log.txt
