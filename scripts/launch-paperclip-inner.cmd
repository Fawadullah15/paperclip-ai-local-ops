@echo off
cd /d E:\paperclip
set PAPERCLIP_HOME=E:\paperclip\data
set PORT=3100
"E:\paperclip\app\node_modules\.bin\paperclipai.cmd" run -d "E:\paperclip\data" > "E:\paperclip\data\instances\default\logs\server-console.log" 2>&1
