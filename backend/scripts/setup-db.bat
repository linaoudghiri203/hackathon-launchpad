@echo off
REM Database schema initialization script for Windows
REM This script activates the virtual environment and initializes the database schema

cd /d "%~dp0.." || exit /b 1

echo ====================================
echo Database Schema Initialization (Windows)
echo ====================================
echo.

REM Check if venv exists
if not exist "venv" (
    echo Error: Virtual environment not found
    echo Please run setup.bat first
    exit /b 1
)

REM Activate virtual environment
echo Activating virtual environment...
call venv\Scripts\activate.bat
if %errorlevel% neq 0 (
    echo Error: Failed to activate virtual environment
    exit /b 1
)

echo.
echo Initializing database schema...
echo.

REM Change to backend directory and run the schema initialization script
cd /d "%~dp0.."
python -m app.db.init_schema
if %errorlevel% neq 0 (
    echo Error: Schema initialization failed
    exit /b 1
)

echo.
echo Done!
pause
