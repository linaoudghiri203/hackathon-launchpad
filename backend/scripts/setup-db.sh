#!/bin/bash
# Database schema initialization script for macOS/Linux
# This script activates the virtual environment and initializes the database schema

# Change to backend directory (parent of scripts folder)
cd "$(dirname "$0")/.." || exit 1

echo "===================================="
echo "Database Schema Initialization"
echo "===================================="
echo ""

# Check if venv exists
if [ ! -d "venv" ]; then
    echo "Error: Virtual environment not found"
    echo "Please run ./setup.sh first"
    exit 1
fi

# Activate virtual environment
echo "Activating virtual environment..."
source venv/bin/activate

if [ $? -ne 0 ]; then
    echo "Error: Failed to activate virtual environment"
    exit 1
fi

echo ""
echo "Initializing database schema..."
echo ""

# Run the schema initialization script as a module
python -m app.db.init_schema

if [ $? -ne 0 ]; then
    echo "Error: Schema initialization failed"
    exit 1
fi

echo ""
echo "Done!"
