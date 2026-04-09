#!/bin/bash

# Function to stop both processes when the script is terminated
cleanup() {
    echo ""
    echo "Stopping backend and frontend processes..."
    # Killing the process groups to ensure all children are killed
    if [ ! -z "$BACKEND_PID" ]; then kill $BACKEND_PID 2>/dev/null; fi
    if [ ! -z "$FRONTEND_PID" ]; then kill $FRONTEND_PID 2>/dev/null; fi
    exit
}

# Trap SIGINT (Ctrl+C) and SIGTERM signals
trap cleanup SIGINT SIGTERM

echo "--- Starting Project Services ---"

# 1. Backend Setup & Start
echo "Starting Backend (FastAPI)..."
cd backed || exit

# Create venv if missing
if [ ! -d ".venv" ]; then
    echo "Creating virtual environment..."
    python -m venv .venv
fi

# Always check if we need to install dependencies (if curl_cffi or other key module is missing)
if ! .venv/bin/python -c "import curl_cffi, fastapi, asyncpg" 2>/dev/null; then
    echo "Dependencies missing or virtual environment empty. Installing now..."
    if command -v poetry &> /dev/null; then
        poetry lock --no-update
        poetry install
    else
        # Install from requirements or common list if missing
        if [ -f "requirements.txt" ]; then
            .venv/bin/pip install -r requirements.txt
        else
            .venv/bin/pip install curl-cffi fastapi uvicorn httpx beautifulsoup4 lxml python-dotenv asyncpg bcrypt PyJWT
        fi
    fi
fi

# Start Backend
if command -v poetry &> /dev/null; then
    poetry run uvicorn app.main:app --reload --port 8000 &
else
    if [ -f ".venv/bin/uvicorn" ]; then
        .venv/bin/uvicorn app.main:app --reload --port 8000 &
    else
        python -m uvicorn app.main:app --reload --port 8000 &
    fi
fi
BACKEND_PID=$!
cd ..

# 2. Frontend Setup & Start
echo "Starting Frontend (Vite)..."
cd frontend || exit

# Check if node_modules is missing
if [ ! -d "node_modules" ]; then
    echo "Installing frontend dependencies (this might take a moment)..."
    if [ -f "pnpm-lock.yaml" ]; then
        pnpm install
    elif [ -f "yarn.lock" ]; then
        yarn install
    else
        npm install
    fi
fi

# Start Frontend
if [ -f "pnpm-lock.yaml" ]; then
    pnpm dev &
elif [ -f "yarn.lock" ]; then
    yarn dev &
else
    npm run dev &
fi
FRONTEND_PID=$!
cd ..

echo ""
echo "--------------------------------------------------"
echo "Project is starting!"
echo "Backend: http://localhost:8000"
echo "Frontend: http://localhost:5173 (usually)"
echo "Press Ctrl+C to stop both."
echo "--------------------------------------------------"

# Wait for both processes to finish
wait $BACKEND_PID $FRONTEND_PID
