@echo off
REM Setup script for Windows
REM Creates virtual environment and installs dependencies

REM Change to backend directory (parent of scripts folder)
cd /d "%~dp0.."

if exist venv (
    echo Virtual environment already exists
) else (
    echo Creating virtual environment...
    python -m venv venv
)

echo Activating virtual environment...
call venv\Scripts\activate.bat

echo Upgrading pip, setuptools, and wheel...
python -m pip install --upgrade pip setuptools wheel

echo Installing dependencies...
pip install -r requirements.txt

echo.
echo Setup complete! Run 'run.bat' to start the server.
