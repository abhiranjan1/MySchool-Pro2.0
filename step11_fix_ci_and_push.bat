@echo off
setlocal
set "FLUTTER_ROOT=C:\Users\Abhiranjan\Downloads\flutter"
set "FLUTTER_BAT=%FLUTTER_ROOT%\bin\flutter.bat"
set "DART_BAT=%FLUTTER_ROOT%\bin\dart.bat"
cd /d C:\MySchool-Pro

echo === applying dart format === > step11_log.txt
call "%DART_BAT%" format . >> step11_log.txt 2>&1
echo format exit code %errorlevel% >> step11_log.txt

echo === verifying flutter analyze now passes === >> step11_log.txt
call "%FLUTTER_BAT%" analyze >> step11_log.txt 2>&1
echo analyze exit code %errorlevel% >> step11_log.txt

echo === git add/commit/push === >> step11_log.txt
call git add -A >> step11_log.txt 2>&1
call git commit -m "Fix CI: format all files and await fetchUserProfile" -m "dart format --set-exit-if-changed was failing CI because 138 files were not formatted to this Dart SDK's current style; ran dart format . to normalize them. flutter analyze was failing CI on one real warning (unawaited_return_in_try_block): FirebaseAuthRemoteDataSource.signInWithEmail returned _fetchUserProfile(firebaseUser) without await inside a try block, so an exception thrown while fetching the profile would not be caught by the surrounding catch. Added the missing await. Remaining analyzer output is informational only (deprecated_member_use notices from this Flutter SDK version, unnecessary_underscores style notes) and does not fail analyze." -m "Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01UhCLix1nsX46YCAwJXDDdx" >> step11_log.txt 2>&1
call git push origin main >> step11_log.txt 2>&1
echo git exit code %errorlevel% >> step11_log.txt
echo DONE >> step11_log.txt
