@echo off
cd /d C:\MySchool-Pro2.0
echo ===STATUS=== > C:\MySchool-Pro2.0\step94_log.txt
call git add -A >> C:\MySchool-Pro2.0\step94_log.txt 2>&1
call git commit -m "Add role label, admin password reset/enable-disable, self-service change password, and MSG91 SMS credential delivery" -m "- Show the signed-in user's role under their name in the account menu." -m "- New resetUserPassword/setUserDisabled Cloud Functions (admin/principal/superAdmin only, scoped to caller's own school) wired into Teachers, Students, Parents, and Staff admin screens via a shared AdminLoginActions menu." -m "- Self-service Change Password available to every role from the account menu (Firebase re-auth + updatePassword)." -m "- MSG91 SMS integration (functions/src/sms.ts): texts login credentials on account creation and on password reset once MSG91_AUTH_KEY/MSG91_TEMPLATE_ID/MSG91_SENDER_ID are configured; safely no-ops (logs only) until then." -m "" -m "Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01UhCLixtxsviVtCbYJQcn3o" >> C:\MySchool-Pro2.0\step94_log.txt 2>&1
echo COMMIT_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step94_log.txt
call git push origin main >> C:\MySchool-Pro2.0\step94_log.txt 2>&1
echo PUSH_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step94_log.txt
echo DONE_ALL >> C:\MySchool-Pro2.0\step94_log.txt
