@echo off
cd /d C:\MySchool-Pro2.0
echo ===COMMIT_PUSH=== > step114_log.txt
git add -A >> step114_log.txt 2>&1
git commit -m "Add optional profile photo picker to Add Student/Teacher/Staff/Parent" -m "Every admin 'add person' form (Admission's student + parent sections, Add Teacher, Add Staff, Add Parent) now has an optional photo picker next to the name field, using the OS gallery picker. The photo, if any, uploads to schools/{schoolId}/avatars/{userId}/avatar.jpg once the person's real uid exists (Storage is keyed by uid, so it can only happen after CloudFunctionsService.createSchoolUser returns one) and is stored on the new entity's photoUrl." -m "StorageService gains pickImage() (open the picker, no upload) and uploadAvatarFile() (upload an already-picked XFile) so the pick-before-uid-exists flow is possible; pickAndUploadAvatar (the existing self-service 'change my own photo' flow) is refactored to compose the two, unchanged in behavior." -m "New reusable AvatarPickerField widget (circular preview + Add photo/Change/Remove) is shared by all four forms. StaffEntity/StaffModel gain a photoUrl field to match Student/Teacher/Parent, which already had one. List tiles for students, teachers, staff and parents, plus the student detail screen, now render photoUrl as the avatar image instead of always showing initials." -m "" -m "Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01UhCLix1nsX46YCAwJXDDdx" >> step114_log.txt 2>&1
echo COMMIT_EXIT_%ERRORLEVEL% >> step114_log.txt
git push origin main >> step114_log.txt 2>&1
echo PUSH_EXIT_%ERRORLEVEL% >> step114_log.txt
echo DONE_ALL >> step114_log.txt
