@echo off
setlocal

echo --- Starting Project Services ---

:: 1. Backend Start
echo Starting Backend (FastAPI)...
start "Backend" cmd /c "cd backed && .venv\Scripts\activate.bat && uvicorn app.main:app --reload --port 8000"

:: 2. Frontend Start
echo Starting Frontend (Vite)...
start "Frontend" cmd /c "cd frontend && npm run dev"

echo.
echo --------------------------------------------------
echo Project is starting!
echo Backend: http://localhost:8000
echo Frontend: http://localhost:5173 (usually)
echo.
echo Close the separate windows to stop the processes.
echo --------------------------------------------------

pause
