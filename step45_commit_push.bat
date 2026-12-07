@echo off
set "PATH=%PATH%;C:\flutter\bin"
cd /d C:\MySchool-Pro2.0
echo === git commit and push (QA fixes) === > step45_log.txt
git add lib\core\widgets\stat_card.dart lib\core\router\app_router.dart lib\core\services\payment_service.dart lib\core\utils\extensions.dart lib\presentation\screens\parent\parent_sub_screens.dart lib\presentation\screens\teacher\homework_screen.dart lib\presentation\screens\student\student_sub_screens.dart lib\presentation\screens\librarian\librarian_screens.dart >> step45_log.txt 2>&1
echo --- git status --- >> step45_log.txt
git status >> step45_log.txt 2>&1
echo --- git commit --- >> step45_log.txt
git commit -m "Fix E2E QA issues: StatCard overflow, 404 dead-end, web payment hang, raw subject IDs, dropdown overflow" -m "- stat_card.dart: wrap content in FittedBox to prevent RenderFlex overflow across Dashboard/Transport/Analytics/Inventory stat cards" -m "- app_router.dart: add errorBuilder so unknown/bad routes show a recoverable Page Not Found screen instead of a dead-end" -m "- payment_service.dart: short-circuit with a clear failure message on web, since razorpay_flutter throws an uncatchable async MissingPluginException there, leaving Pay button stuck forever" -m "- extensions.dart + 3 screens: add prettifySubject to show Science/Math/English instead of raw subject_xxx ids in Parent/Teacher/Student homework lists" -m "- librarian_screens.dart: isExpanded:true on Issue screen dropdowns to stop long book/student labels overflowing the field" -m "" -m "Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01UhCLixtxsviVtCbYJQcn3o" >> step45_log.txt 2>&1
echo --- git push --- >> step45_log.txt
git push origin main >> step45_log.txt 2>&1
echo === DONE === >> step45_log.txt
