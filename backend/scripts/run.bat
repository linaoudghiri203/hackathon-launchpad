@echo off
REM Run script for Windows
REM Starts the FastAPI server

REM Change to backend directory (parent of scripts folder)
cd /d "%~dp0.."

if not exist venv (
    echo Virtual environment not found. Please run scripts\setup.bat first.
    exit /b 1
)

call venv\Scripts\activate.bat
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
