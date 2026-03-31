#!/bin/bash
###############################################################################
# COMPLETE SETUP AND RUN SCRIPT FOR UNIX/LINUX/MAC
###############################################################################
#
# This script performs all three setup steps in one:
#   1. Creates and configures the Python virtual environment
#   2. Initializes the database schema
#   3. Starts the FastAPI server
#
# WHEN TO USE THIS:
#   - First time setting up the project from scratch
#   - When you want a fresh start without running individual scripts
#   - For quick onboarding or demonstrations
#
###############################################################################

set -e  # Exit on error

# Get the directory where the script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$(dirname "$SCRIPT_DIR")"

cd "$BACKEND_DIR"

echo ""
echo "===================================="
echo "STEP 1: ENVIRONMENT SETUP"
echo "===================================="
echo ""

# Check if venv already exists
if [ -d "venv" ]; then
    echo "Virtual environment already exists. Skipping creation..."
else
    echo "Creating virtual environment..."
    python3 -m venv venv
fi

echo "Activating virtual environment..."
source venv/bin/activate

echo "Upgrading pip, setuptools, and wheel..."
python -m pip install --upgrade pip setuptools wheel

echo "Installing dependencies from requirements.txt..."
python -m pip install -r requirements.txt

echo ""
echo "===================================="
echo "STEP 2: DATABASE INITIALIZATION"
echo "===================================="
echo ""

# Initialize database schema
echo "Initializing database schema..."
python -m app.db.init_schema

echo ""
echo "===================================="
echo "STEP 3: STARTING SERVER"
echo "===================================="
echo ""

echo "Starting FastAPI server on http://0.0.0.0:8000"
echo "Press Ctrl+C to stop the server"
echo ""

# Start the FastAPI server
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
