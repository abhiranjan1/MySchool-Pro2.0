@echo off
cd /d C:\MySchool-Pro2.0
echo === starting node static server on :8099 === > step59_log.txt
start "web-serve-node" cmd /k node static_server.js
echo === SERVER LAUNCHED === >> step59_log.txt
