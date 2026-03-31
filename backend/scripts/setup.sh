#!/bin/bash
# Setup script for macOS/Linux
# Creates virtual environment and installs dependencies

# Change to backend directory (parent of scripts folder)
cd "$(dirname "$0")/.." || exit 1

if [ -d "venv" ]; then
    echo "Virtual environment already exists"
else
    echo "Creating virtual environment..."
    python3 -m venv venv
fi

echo "Activating virtual environment..."
source venv/bin/activate

echo "Upgrading pip, setuptools, and wheel..."
python -m pip install --upgrade pip setuptools wheel

echo "Installing dependencies..."
pip install -r requirements.txt

echo ""
echo "Setup complete! Run './run.sh' to start the server."
