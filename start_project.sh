#!/bin/bash

# Te9et Taarif - Quick Start Script
# This script starts both backend and frontend servers

echo "🚀 Starting Te9et Taarif Project..."
echo ""

# Get the directory where the script is located
PROJECT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if virtual environment exists
if [ ! -d "$PROJECT_DIR/.venv" ]; then
    echo -e "${YELLOW}⚠️  Virtual environment not found. Creating one...${NC}"
    python3 -m venv "$PROJECT_DIR/.venv"
    echo -e "${GREEN}✅ Virtual environment created${NC}"
    echo ""
fi

# Check if backend dependencies are installed
if [ ! -f "$PROJECT_DIR/.venv/bin/django-admin" ]; then
    echo -e "${YELLOW}⚠️  Backend dependencies not found. Installing...${NC}"
    source "$PROJECT_DIR/.venv/bin/activate"
    pip install -r "$PROJECT_DIR/te9et_taarif_backend/requirements.txt"
    echo -e "${GREEN}✅ Backend dependencies installed${NC}"
    echo ""
fi

# Check if frontend dependencies are installed
if [ ! -d "$PROJECT_DIR/te9et_taarif_frontend/taarif-frontend/node_modules" ]; then
    echo -e "${YELLOW}⚠️  Frontend dependencies not found. Installing...${NC}"
    cd "$PROJECT_DIR/te9et_taarif_frontend/taarif-frontend"
    npm install
    echo -e "${GREEN}✅ Frontend dependencies installed${NC}"
    echo ""
fi

# Function to cleanup on exit
cleanup() {
    echo ""
    echo -e "${YELLOW}🛑 Shutting down servers...${NC}"
    kill $BACKEND_PID $FRONTEND_PID 2>/dev/null
    echo -e "${GREEN}✅ Servers stopped${NC}"
    exit 0
}

# Trap SIGINT and SIGTERM
trap cleanup SIGINT SIGTERM

# Start Backend Server
echo -e "${BLUE}📦 Starting Django Backend Server...${NC}"
cd "$PROJECT_DIR/te9et_taarif_backend"
source "$PROJECT_DIR/.venv/bin/activate"
python manage.py runserver > /tmp/django_output.log 2>&1 &
BACKEND_PID=$!

# Wait a moment for backend to start
sleep 3

# Check if backend started successfully
if ps -p $BACKEND_PID > /dev/null; then
    echo -e "${GREEN}✅ Backend running on http://127.0.0.1:8000/${NC}"
else
    echo -e "${YELLOW}⚠️  Backend failed to start. Check /tmp/django_output.log${NC}"
fi

echo ""

# Start Frontend Server
echo -e "${BLUE}🎨 Starting Vue.js Frontend Server...${NC}"
cd "$PROJECT_DIR/te9et_taarif_frontend/taarif-frontend"
npm run dev > /tmp/vite_output.log 2>&1 &
FRONTEND_PID=$!

# Wait a moment for frontend to start
sleep 3

# Check if frontend started successfully
if ps -p $FRONTEND_PID > /dev/null; then
    echo -e "${GREEN}✅ Frontend running on http://localhost:5173/${NC}"
else
    echo -e "${YELLOW}⚠️  Frontend failed to start. Check /tmp/vite_output.log${NC}"
fi

echo ""
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}🎉 Project is running!${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "  ${BLUE}Frontend:${NC} http://localhost:5173/"
echo -e "  ${BLUE}Backend:${NC}  http://127.0.0.1:8000/"
echo -e "  ${BLUE}Admin:${NC}    http://127.0.0.1:8000/admin/"
echo ""
echo -e "${YELLOW}Press Ctrl+C to stop both servers${NC}"
echo ""

# Wait for user to press Ctrl+C
wait
