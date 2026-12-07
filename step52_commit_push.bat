@echo off
set "PATH=%PATH%;C:\flutter\bin"
cd /d C:\MySchool-Pro2.0
echo === git add/commit/push === > step52_log.txt
call git add -A >> step52_log.txt 2>&1
call git commit -m "Add real Razorpay checkout for the web build via checkout.js + dart:js_interop" -m "razorpay_flutter has no web implementation, so fee payment silently failed on web. This wires Razorpay's own checkout.js widget behind a platform-specific implementation chosen at compile time (dart.library.js_interop), leaving the native mobile path untouched." -m "Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01UhCLixtxsviVtCbYJQcn3o" >> step52_log.txt 2>&1
call git push >> step52_log.txt 2>&1
echo === DONE === >> step52_log.txt
