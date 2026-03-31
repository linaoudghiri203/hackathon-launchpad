@echo off
REM ==============================================================================
REM COMPLETE SETUP AND RUN SCRIPT FOR WINDOWS
REM ==============================================================================
REM
REM This script performs all three setup steps in one:
REM   1. Creates and configures the Python virtual environment
REM   2. Initializes the database schema
REM   3. Starts the FastAPI server
REM
REM WHEN TO USE THIS:
REM   - First time setting up the project from scratch
REM   - When you want a fresh start without running individual scripts
REM   - For quick onboarding or demonstrations
REM
REM ==============================================================================

setlocal enabledelayedexpansion

REM Change to backend directory
cd /d "%~dp0.." || exit /b 1

echo.
echo ====================================
echo STEP 1: ENVIRONMENT SETUP
echo ====================================
echo.

REM Check if venv already exists
if exist venv (
    echo Virtual environment already exists. Skipping creation...
) else (
    echo Creating virtual environment...
    python -m venv venv
    if !errorlevel! neq 0 (
        echo Error: Failed to create virtual environment
        exit /b 1
    )
)

echo Activating virtual environment...
call venv\Scripts\activate.bat

echo Upgrading pip, setuptools, and wheel...
python -m pip install --upgrade pip setuptools wheel

echo Installing dependencies from requirements.txt...
python -m pip install -r requirements.txt
if !errorlevel! neq 0 (
    echo Error: Failed to install dependencies
    exit /b 1
)

echo.
echo ====================================
echo STEP 2: DATABASE INITIALIZATION
echo ====================================
echo.

REM Initialize database schema
echo Initializing database schema...
python -m app.db.init_schema
if !errorlevel! neq 0 (
    echo Error: Failed to initialize database schema
    exit /b 1
)

echo.
echo ====================================
echo STEP 3: STARTING SERVER
echo ====================================
echo.

echo Starting FastAPI server on http://0.0.0.0:8000
echo Press Ctrl+C to stop the server
echo.

REM Start the FastAPI server
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
