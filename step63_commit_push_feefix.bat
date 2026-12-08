@echo off
set "PATH=%PATH%;C:\flutter\bin"
cd /d C:\MySchool-Pro2.0
echo === git status === > step63_log.txt
call git status >> step63_log.txt 2>&1
echo === git add === >> step63_log.txt
call git add lib\domain\repositories\fee_repository.dart lib\data\repositories\fee_repository_impl.dart lib\presentation\providers\fee_provider.dart >> step63_log.txt 2>&1
echo === git commit === >> step63_log.txt
call git commit -m "Fix fee queries to satisfy Firestore tenant-isolation rules" -m "getFeesByStudent only filtered by studentId, but the /fees security rule reads resource.data.schoolId. Firestore rejects a list query outright (permission-denied) unless every field the rule reads from resource.data is also constrained by an equality filter in the query itself - so this failed for every real (non-demo) user once Firestore went live, even though the underlying documents were all correctly scoped. Added schoolId as a required query parameter so the Firestore query includes it directly, and sort fee results client-side (dropping the orderBy) to avoid needing a new 3-field composite index." >> step63_log.txt 2>&1
echo === git push === >> step63_log.txt
call git push origin HEAD >> step63_log.txt 2>&1
echo === DONE === >> step63_log.txt
