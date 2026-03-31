#!/bin/bash
# Run script for macOS/Linux
# Starts the FastAPI server

# Change to backend directory (parent of scripts folder)
cd "$(dirname "$0")/.." || exit 1

if [ ! -d "venv" ]; then
    echo "Virtual environment not found. Please run ./scripts/setup.sh first."
    exit 1
fi

source venv/bin/activate
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
