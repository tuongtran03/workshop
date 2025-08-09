@echo off
echo 🚀 Starting Hugo Workshop Server...
cd /d "C:\Users\Tuong\Desktop\Workshop-template"

REM Kill any process using port 1313
for /f "tokens=5" %%a in ('netstat -aon ^| findstr ":1313" ^| findstr "LISTENING"') do (
    echo Killing process %%a on port 1313...
    taskkill /f /pid %%a >nul 2>&1
)

echo 🌐 Starting Hugo server on http://localhost:1313
hugo server --port 1313 --bind 127.0.0.1
pause
