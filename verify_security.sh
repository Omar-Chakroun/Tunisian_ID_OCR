#!/bin/bash

# Security Verification Script
# Run this before pushing to public repository

echo "🔒 Security Verification Script"
echo "================================"
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

ERRORS=0
WARNINGS=0

# Change to project directory
cd /home/omar/dev/te9et_taarif-main

echo "📁 Checking .gitignore configuration..."

# Check if .env is ignored
if git check-ignore te9et_taarif_backend/.env > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} .env file is properly ignored"
else
    echo -e "${RED}✗${NC} .env file is NOT ignored!"
    ERRORS=$((ERRORS + 1))
fi

# Check if db.sqlite3 is ignored
if git check-ignore te9et_taarif_backend/db.sqlite3 > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} db.sqlite3 is properly ignored"
else
    echo -e "${RED}✗${NC} db.sqlite3 is NOT ignored!"
    ERRORS=$((ERRORS + 1))
fi

echo ""
echo "🔍 Scanning for hardcoded secrets..."

# Check for Roboflow API key in tracked files
if git ls-files | xargs grep -l "XVk0fnBjpc9ThXX1xCzW" 2>/dev/null; then
    echo -e "${RED}✗${NC} Roboflow API key found in tracked files!"
    ERRORS=$((ERRORS + 1))
else
    echo -e "${GREEN}✓${NC} No Roboflow API key in tracked files"
fi

# Check for Django secret key in tracked files
if git ls-files | xargs grep -l "django-insecure-id%0q" 2>/dev/null; then
    echo -e "${RED}✗${NC} Django SECRET_KEY found in tracked files!"
    ERRORS=$((ERRORS + 1))
else
    echo -e "${GREEN}✓${NC} No Django SECRET_KEY in tracked files"
fi

echo ""
echo "📄 Checking required files..."

# Check if .env exists
if [ -f "te9et_taarif_backend/.env" ]; then
    echo -e "${GREEN}✓${NC} .env file exists"
else
    echo -e "${YELLOW}⚠${NC} .env file does not exist (create from .env.example)"
    WARNINGS=$((WARNINGS + 1))
fi

# Check if .env.example exists
if [ -f "te9et_taarif_backend/.env.example" ]; then
    echo -e "${GREEN}✓${NC} .env.example file exists"
else
    echo -e "${RED}✗${NC} .env.example file missing!"
    ERRORS=$((ERRORS + 1))
fi

# Check if .gitignore exists
if [ -f ".gitignore" ]; then
    echo -e "${GREEN}✓${NC} .gitignore file exists"
else
    echo -e "${RED}✗${NC} .gitignore file missing!"
    ERRORS=$((ERRORS + 1))
fi

echo ""
echo "🔎 Checking for sensitive files in git..."

# Check if any test images are tracked
if git ls-files | grep -E "carte_ident|Scan\.jpg" > /dev/null 2>&1; then
    echo -e "${RED}✗${NC} Test images found in tracked files!"
    git ls-files | grep -E "carte_ident|Scan\.jpg"
    ERRORS=$((ERRORS + 1))
else
    echo -e "${GREEN}✓${NC} No test images in tracked files"
fi

# Check if media folder is tracked
if git ls-files | grep "^media/" > /dev/null 2>&1; then
    echo -e "${YELLOW}⚠${NC} Media files are tracked"
    WARNINGS=$((WARNINGS + 1))
else
    echo -e "${GREEN}✓${NC} Media folder is not tracked"
fi

echo ""
echo "✅ Verifying code uses environment variables..."

# Check if settings.py uses config
if grep -q "from decouple import config" te9et_taarif_backend/te9et_taarif_backend/settings.py; then
    echo -e "${GREEN}✓${NC} settings.py uses decouple"
else
    echo -e "${RED}✗${NC} settings.py doesn't use decouple!"
    ERRORS=$((ERRORS + 1))
fi

# Check if views.py uses config
if grep -q "from decouple import config" te9et_taarif_backend/inference/views.py; then
    echo -e "${GREEN}✓${NC} views.py uses decouple"
else
    echo -e "${RED}✗${NC} views.py doesn't use decouple!"
    ERRORS=$((ERRORS + 1))
fi

echo ""
echo "================================"
echo "📊 Summary"
echo "================================"

if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo -e "${GREEN}🎉 All checks passed! Repository is secure.${NC}"
    echo ""
    echo "✅ Safe to push to public repository!"
    exit 0
elif [ $ERRORS -eq 0 ]; then
    echo -e "${YELLOW}⚠ ${WARNINGS} warning(s) found${NC}"
    echo ""
    echo "Review warnings before pushing."
    exit 0
else
    echo -e "${RED}❌ ${ERRORS} error(s) found${NC}"
    if [ $WARNINGS -gt 0 ]; then
        echo -e "${YELLOW}⚠ ${WARNINGS} warning(s) found${NC}"
    fi
    echo ""
    echo "⛔ DO NOT push until errors are fixed!"
    exit 1
fi
