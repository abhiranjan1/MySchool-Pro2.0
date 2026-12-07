@echo off
set "PATH=%PATH%;C:\flutter\bin;C:\Users\Abhiranjan\AppData\Local\Pub\Cache\bin"
cd /d C:\MySchool-Pro2.0
echo === flutterfire configure === > step47_log.txt
call flutterfire configure --project=educonnect-pro-8e4ce --platforms=android,ios,web --yes >> step47_log.txt 2>&1
echo === DONE === >> step47_log.txt
