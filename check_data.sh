#!/bin/bash

# Data Summary Script for Te9et Taarif

echo "📊 Te9et Taarif - Data Summary"
echo "=============================="
echo ""

MEDIA_PATH="/home/omar/dev/te9et_taarif-main/te9et_taarif_backend/media"
DB_PATH="/home/omar/dev/te9et_taarif-main/te9et_taarif_backend/db.sqlite3"

# Colors
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}📁 Media Storage:${NC}"
if [ -d "$MEDIA_PATH" ]; then
    echo "  Total size: $(du -sh $MEDIA_PATH | cut -f1)"
    echo "  Total files: $(ls -1 $MEDIA_PATH 2>/dev/null | wc -l)"
    echo ""
    
    echo "  Breakdown:"
    ORIGINAL=$(ls -1 $MEDIA_PATH 2>/dev/null | grep -v '^output_' | grep -v '^cropped_' | wc -l)
    PROCESSED=$(ls -1 $MEDIA_PATH/output_* 2>/dev/null | wc -l)
    CROPPED=$(ls -1 $MEDIA_PATH/cropped_* 2>/dev/null | wc -l)
    
    echo "  - Original uploads: $ORIGINAL"
    echo "  - Processed images (with boxes): $PROCESSED"
    echo "  - Cropped field images: $CROPPED"
else
    echo "  Media folder not found"
fi
echo ""

echo -e "${BLUE}🗄️ Database:${NC}"
if [ -f "$DB_PATH" ]; then
    echo "  Location: $DB_PATH"
    echo "  Size: $(du -sh $DB_PATH | cut -f1)"
    TABLE_COUNT=$(sqlite3 $DB_PATH ".tables" 2>/dev/null | wc -w)
    echo "  Tables: $TABLE_COUNT"
    
    # Check for users
    USER_COUNT=$(sqlite3 $DB_PATH "SELECT COUNT(*) FROM auth_user" 2>/dev/null)
    if [ ! -z "$USER_COUNT" ]; then
        echo "  Admin users: $USER_COUNT"
    fi
else
    echo "  Database not found"
fi
echo ""

echo -e "${BLUE}🕐 Recent Activity:${NC}"
if [ -d "$MEDIA_PATH" ]; then
    echo "  Last 5 uploads:"
    ls -lt $MEDIA_PATH 2>/dev/null | grep -v '^d' | grep -v '^output_' | grep -v '^cropped_' | head -5 | awk '{print "  - " $9 " (" $6 " " $7 " " $8 ")"}'
else
    echo "  No recent uploads"
fi
echo ""

echo -e "${BLUE}💾 Disk Usage:${NC}"
echo "  Media folder: $(du -sh $MEDIA_PATH 2>/dev/null | cut -f1 || echo '0')"
echo "  Database: $(du -sh $DB_PATH 2>/dev/null | cut -f1 || echo '0')"
echo ""

echo -e "${GREEN}✅ Data check complete!${NC}"
echo ""
echo "To view:"
echo "  - Media files: nautilus $MEDIA_PATH"
echo "  - Admin panel: http://127.0.0.1:8000/admin/"
echo "  - Database: sqlite3 $DB_PATH"
