@echo off
cd /d C:\MySchool-Pro2.0\functions
(
echo ANTHROPIC_MODEL=claude-3-5-sonnet-latest
echo MSG91_TEMPLATE_ID=
echo MSG91_SENDER_ID=
) > .env
cd /d C:\MySchool-Pro2.0
echo ===ENV_WRITTEN=== > C:\MySchool-Pro2.0\step96_log.txt
type functions\.env >> C:\MySchool-Pro2.0\step96_log.txt
echo ===DEPLOY_FUNCTIONS=== >> C:\MySchool-Pro2.0\step96_log.txt
call firebase deploy --only functions >> C:\MySchool-Pro2.0\step96_log.txt 2>&1
echo FUNCTIONS_EXIT_%ERRORLEVEL% >> C:\MySchool-Pro2.0\step96_log.txt
echo DONE_ALL >> C:\MySchool-Pro2.0\step96_log.txt
