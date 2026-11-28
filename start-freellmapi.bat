@echo off
title FreeLLMAPI Gateway
echo Starting FreeLLMAPI on http://localhost:3001 ...
cd /d "D:\Projects\Automation\freellmapi"
set "PATH=C:\Users\karan\AppData\Local\nvm\v24.12.0;%PATH%"
call npm run dev
pause
