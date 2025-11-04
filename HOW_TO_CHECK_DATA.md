# How to Check Stored Data

## 📊 Current Data Storage

Your application currently stores data in two ways:

### 1. **Uploaded Images** (File Storage)

- **Location**: `/te9et_taarif_backend/media/`
- **Types of files**:
  - Original uploaded images
  - Processed images with bounding boxes (`output_*.jpg`)
  - Cropped field images (`cropped_*.jpg`)

### 2. **Database** (SQLite)

- **Location**: `/te9et_taarif_backend/db.sqlite3`
- **Currently**: No models defined (no structured data stored)

---

## 🔍 Methods to Check Data

### Method 1: Browse Media Files (Uploaded Images)

#### Via File Manager:

```bash
# Navigate to media folder
cd /home/omar/dev/te9et_taarif-main/te9et_taarif_backend/media

# List all files
ls -lh

# Count files by type
ls -1 | wc -l  # Total files
ls -1 cropped_* | wc -l  # Cropped images
ls -1 output_* | wc -l  # Processed images
```

#### Via Web Browser:

1. Start the backend server
2. Access: `http://127.0.0.1:8000/media/`
3. View individual files: `http://127.0.0.1:8000/media/filename.jpg`

#### Check Media Folder Size:

```bash
# Check total size of media folder
du -sh /home/omar/dev/te9et_taarif-main/te9et_taarif_backend/media

# List files with sizes
ls -lh /home/omar/dev/te9et_taarif-main/te9et_taarif_backend/media
```

---

### Method 2: Django Admin Panel (Recommended)

#### Step 1: Create Superuser (First Time Only)

```bash
cd /home/omar/dev/te9et_taarif-main/te9et_taarif_backend
source /home/omar/dev/te9et_taarif-main/.venv/bin/activate
python manage.py createsuperuser
```

You'll be prompted for:

- Username
- Email (optional)
- Password

#### Step 2: Access Admin Panel

1. Start the server
2. Go to: `http://127.0.0.1:8000/admin/`
3. Log in with your superuser credentials
4. Browse data (users, sessions, etc.)

---

### Method 3: Django Shell (For Advanced Users)

#### Access Django Shell:

```bash
cd /home/omar/dev/te9et_taarif-main/te9et_taarif_backend
source /home/omar/dev/te9et_taarif-main/.venv/bin/activate
python manage.py shell
```

#### Check Users:

```python
from django.contrib.auth.models import User

# List all users
users = User.objects.all()
for user in users:
    print(f"Username: {user.username}, Email: {user.email}")

# Count users
print(f"Total users: {User.objects.count()}")
```

#### Check Sessions:

```python
from django.contrib.sessions.models import Session

# List all sessions
sessions = Session.objects.all()
print(f"Active sessions: {sessions.count()}")
```

#### Exit Shell:

```python
exit()
```

---

### Method 4: Database Browser (SQLite)

#### Using SQLite Command Line:

```bash
cd /home/omar/dev/te9et_taarif-main/te9et_taarif_backend

# Open database
sqlite3 db.sqlite3

# List all tables
.tables

# View table structure
.schema auth_user

# Query data
SELECT * FROM auth_user;

# Exit
.quit
```

#### Using DB Browser for SQLite (GUI):

```bash
# Install DB Browser
sudo apt-get install sqlitebrowser

# Open database
sqlitebrowser /home/omar/dev/te9et_taarif-main/te9et_taarif_backend/db.sqlite3
```

---

### Method 5: Check API Response Data

The API returns JSON data that isn't stored in database but can be logged:

#### View in Terminal (Backend Logs):

The backend terminal shows requests:

```
[04/Nov/2025 10:36:51] "POST /api/predict/ HTTP/1.1" 200 804
```

#### View in Browser DevTools:

1. Open browser DevTools (F12)
2. Go to Network tab
3. Upload an ID card
4. Click on the `predict/` request
5. View Response tab to see JSON data

---

## 📁 What's Currently Stored

Based on your media folder, you have:

### File Types:

1. **Original uploads**: `carte_ident.jpeg`, `Scan.jpg`, etc.
2. **Processed images**: `output_carte_ident.jpeg`, etc.
3. **Cropped fields**: `cropped_1_carte_ident.jpeg`, etc.

### Storage Breakdown:

```bash
# Run this to see breakdown:
cd /home/omar/dev/te9et_taarif-main/te9et_taarif_backend/media

echo "Original images:"
ls -1 | grep -v "^output_" | grep -v "^cropped_" | wc -l

echo "Processed images (with bounding boxes):"
ls -1 output_* | wc -l

echo "Cropped field images:"
ls -1 cropped_* | wc -l
```

---

## 🗄️ Adding Database Models (Optional)

If you want to save detection results in the database:

### Create a Model:

Edit `te9et_taarif_backend/inference/models.py`:

```python
from django.db import models

class IDCardScan(models.Model):
    uploaded_at = models.DateTimeField(auto_now_add=True)
    original_image = models.ImageField(upload_to='uploads/')
    processed_image = models.ImageField(upload_to='processed/')

    class Meta:
        ordering = ['-uploaded_at']

    def __str__(self):
        return f"Scan {self.id} - {self.uploaded_at}"

class DetectedField(models.Model):
    scan = models.ForeignKey(IDCardScan, on_delete=models.CASCADE, related_name='fields')
    field_name = models.CharField(max_length=100)
    confidence = models.FloatField()
    cropped_image = models.ImageField(upload_to='cropped/')
    x = models.IntegerField()
    y = models.IntegerField()
    width = models.IntegerField()
    height = models.IntegerField()

    def __str__(self):
        return f"{self.field_name} ({self.confidence:.2%})"
```

### Run Migrations:

```bash
python manage.py makemigrations
python manage.py migrate
```

### Register in Admin:

Edit `te9et_taarif_backend/inference/admin.py`:

```python
from django.contrib import admin
from .models import IDCardScan, DetectedField

@admin.register(IDCardScan)
class IDCardScanAdmin(admin.ModelAdmin):
    list_display = ('id', 'uploaded_at')
    list_filter = ('uploaded_at',)

@admin.register(DetectedField)
class DetectedFieldAdmin(admin.ModelAdmin):
    list_display = ('scan', 'field_name', 'confidence')
    list_filter = ('field_name', 'confidence')
```

---

## 📊 Monitoring & Analytics

### Create a Data Viewer Script:

Save as `check_data.sh`:

```bash
#!/bin/bash

echo "📊 Te9et Taarif - Data Summary"
echo "=============================="
echo ""

MEDIA_PATH="/home/omar/dev/te9et_taarif-main/te9et_taarif_backend/media"
DB_PATH="/home/omar/dev/te9et_taarif-main/te9et_taarif_backend/db.sqlite3"

echo "📁 Media Storage:"
echo "  Total size: $(du -sh $MEDIA_PATH | cut -f1)"
echo "  Total files: $(ls -1 $MEDIA_PATH | wc -l)"
echo ""

echo "  Breakdown:"
echo "  - Original uploads: $(ls -1 $MEDIA_PATH | grep -v '^output_' | grep -v '^cropped_' | wc -l)"
echo "  - Processed images: $(ls -1 $MEDIA_PATH/output_* 2>/dev/null | wc -l)"
echo "  - Cropped fields: $(ls -1 $MEDIA_PATH/cropped_* 2>/dev/null | wc -l)"
echo ""

echo "🗄️ Database:"
if [ -f "$DB_PATH" ]; then
    echo "  Size: $(du -sh $DB_PATH | cut -f1)"
    echo "  Tables: $(sqlite3 $DB_PATH ".tables" | wc -w)"
else
    echo "  Database not found"
fi
echo ""

echo "🕐 Recent Uploads (Last 5):"
ls -lt $MEDIA_PATH | grep -v '^output_' | grep -v '^cropped_' | head -6 | tail -5 | awk '{print "  - " $9 " (" $6 " " $7 " " $8 ")"}'
```

Make it executable:

```bash
chmod +x check_data.sh
./check_data.sh
```

---

## 🧹 Clean Up Old Data

### Remove Old Media Files:

```bash
# BE CAREFUL - This deletes files!

# Remove all processed images
rm /home/omar/dev/te9et_taarif-main/te9et_taarif_backend/media/output_*

# Remove all cropped images
rm /home/omar/dev/te9et_taarif-main/te9et_taarif_backend/media/cropped_*

# Remove specific file
rm /home/omar/dev/te9et_taarif-main/te9et_taarif_backend/media/filename.jpg
```

### Clear Database (Keep structure):

```bash
python manage.py flush
```

---

## 📈 Summary

| Method         | What You Can See               | Difficulty |
| -------------- | ------------------------------ | ---------- |
| File Manager   | Uploaded images                | Easy       |
| Django Admin   | Users, models, structured data | Easy       |
| Django Shell   | All data programmatically      | Medium     |
| SQLite Browser | Raw database tables            | Medium     |
| Media URL      | Images via browser             | Easy       |

---

## 🔧 Quick Commands

```bash
# View media folder
nautilus /home/omar/dev/te9et_taarif-main/te9et_taarif_backend/media

# Check database
sqlite3 /home/omar/dev/te9et_taarif-main/te9et_taarif_backend/db.sqlite3 ".tables"

# Access admin panel (after creating superuser)
# Go to: http://127.0.0.1:8000/admin/

# Django shell
cd /home/omar/dev/te9et_taarif-main/te9et_taarif_backend
source /home/omar/dev/te9et_taarif-main/.venv/bin/activate
python manage.py shell
```

---

**Choose the method that best fits your needs!** 🚀
