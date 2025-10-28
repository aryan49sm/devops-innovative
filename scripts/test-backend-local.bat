@echo off
REM Test backend locally before Kubernetes deployment

cd D:\Projects\devops_research_paper_to_podcast_generation\devops-innovative\backend-service

echo ============================================
echo 🧪 TESTING BACKEND LOCALLY
echo ============================================

REM Check if venv exists
if not exist "venv" (
    echo Creating virtual environment...
    python -m venv venv
)

echo Activating virtual environment...
call venv\Scripts\activate.bat

echo Installing dependencies...
pip install -r requirements.txt

echo.
echo Setting environment variables...
for /f "tokens=1,2 delims==" %%a in ('findstr "GEMINI_API_KEY" ..\.env') do set GEMINI_API_KEY=%%b

if "%GEMINI_API_KEY%"=="" (
    echo ❌ GEMINI_API_KEY not found in .env file
    pause
    exit /b 1
)

echo ✅ GEMINI_API_KEY loaded
echo.
echo ============================================
echo 🚀 Starting Backend Service on port 8000
echo ============================================
echo.
echo Press Ctrl+C to stop
echo.

set PORT=8000
python app.py

pause
