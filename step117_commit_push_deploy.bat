@echo off
cd /d C:\MySchool-Pro2.0
echo ===STATUS=== > step117_log.txt
git status >> step117_log.txt 2>&1
echo ===ADD=== >> step117_log.txt
git add -A >> step117_log.txt 2>&1
echo ===COMMIT=== >> step117_log.txt
git commit -m "Add library barcode scanning (Add Book + Issue Book scan-to-select)" -m "- New generic BarcodeScannerPage reusable widget (mobile_scanner) for scanning any barcode/ISBN and returning the raw value to the caller." -m "- Add Book: new UI (previously missing entirely, in both admin and librarian views) exposing the already-existing createBook backend method, with Title/Author/Category/Copies fields and a scan-to-fill ISBN button. Reused as a shared FAB action from both LibraryAdminScreen and the librarian BooksScreen." -m "- Issue Book: new Scan Barcode button that matches a scanned code against a catalogued book's ISBN and auto-selects it, fulfilling the librarian dashboard's existing 'Scan barcode to process' promise which previously had no implementation behind it." -m "- Verified via flutter analyze (0 errors) and flutter build web (success)." -m "Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01UhCLix1nsX46YCAwJXDDdx" >> step117_log.txt 2>&1
echo COMMIT_EXIT_%ERRORLEVEL% >> step117_log.txt
echo ===PUSH=== >> step117_log.txt
git push origin main >> step117_log.txt 2>&1
echo PUSH_EXIT_%ERRORLEVEL% >> step117_log.txt
echo ===DEPLOY=== >> step117_log.txt
call firebase deploy --only hosting >> step117_log.txt 2>&1
echo DEPLOY_EXIT_%ERRORLEVEL% >> step117_log.txt
echo DONE_ALL >> step117_log.txt
