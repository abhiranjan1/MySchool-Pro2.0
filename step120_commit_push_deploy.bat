@echo off
cd /d C:\MySchool-Pro2.0
echo ===STATUS=== > step120_log.txt
git status >> step120_log.txt 2>&1
echo ===ADD=== >> step120_log.txt
git add -A >> step120_log.txt 2>&1
echo ===COMMIT=== >> step120_log.txt
git commit -m "Add proper Student ID Card PDF (photo, barcode, class/roll/admission no)" -m "The Certificates screen already listed an 'ID Card' template, but it silently reused the generic bonafide-certificate layout (same 'This is to certify that...' wording) with no photo, no class/roll/admission number, and no scannable code -- so it never actually produced a usable ID card." -m "- New PdfExport.buildStudentIdCard(): a real CR80 credit-card-sized badge with the student's photo (fetched from their profile photoUrl, with an initials fallback if offline/missing), name, class-section, roll number, admission number, blood group, a validity date, and a Code128 barcode of the admission number so the badge can be scanned later (e.g. library checkout, gate entry) with the existing BarcodeScannerPage." -m "- New PdfExport.buildCertificateOrIdCard() routes 'ID Card' to the new badge layout and every other template to the existing certificate layout unchanged." -m "- Certificates screen's download button now resolves the matching student from the already-loaded student list and awaits the new async builder." -m "- Added barcode and http as direct pubspec dependencies (barcode was already transitive via pdf; http is used to fetch the student's photo bytes cross-platform, including web)." -m "- Verified via flutter pub get + flutter analyze (0 errors) + flutter build web (success)." -m "Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01UhCLix1nsX46YCAwJXDDdx" >> step120_log.txt 2>&1
echo COMMIT_EXIT_%ERRORLEVEL% >> step120_log.txt
echo ===PUSH=== >> step120_log.txt
git push origin main >> step120_log.txt 2>&1
echo PUSH_EXIT_%ERRORLEVEL% >> step120_log.txt
echo ===DEPLOY=== >> step120_log.txt
call firebase deploy --only hosting >> step120_log.txt 2>&1
echo DEPLOY_EXIT_%ERRORLEVEL% >> step120_log.txt
echo DONE_ALL >> step120_log.txt
