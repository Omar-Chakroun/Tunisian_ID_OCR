# Quick Data Access Commands

## 📊 Check Data Summary

```bash
# Run the data summary script
./check_data.sh
```

**Current Status:**

- 📁 **Total files**: 185
- 📷 **Original uploads**: 18
- 🖼️ **Processed images**: 18
- ✂️ **Cropped fields**: 149
- 💾 **Storage used**: 8.0 MB

---

## 🔍 Quick Access Methods

### 1. Browse Media Files (Easiest)

```bash
# Open media folder in file manager
nautilus /home/omar/dev/te9et_taarif-main/te9et_taarif_backend/media

# Or list files in terminal
ls -lh /home/omar/dev/te9et_taarif-main/te9et_taarif_backend/media
```

### 2. View Via Web Browser

```bash
# Start server first, then access:
# http://127.0.0.1:8000/media/filename.jpg
```

### 3. Django Admin Panel (Recommended)

```bash
# First time only - create superuser:
cd te9et_taarif_backend
source /home/omar/dev/te9et_taarif-main/.venv/bin/activate
python manage.py createsuperuser

# Then access:
# http://127.0.0.1:8000/admin/
```

### 4. Django Shell (Advanced)

```bash
cd te9et_taarif_backend
source /home/omar/dev/te9et_taarif-main/.venv/bin/activate
python manage.py shell

# Then in Python shell:
from django.contrib.auth.models import User
User.objects.all()  # View users
```

### 5. SQLite Database

```bash
# Command line
sqlite3 te9et_taarif_backend/db.sqlite3
.tables  # List tables
SELECT * FROM auth_user;  # View users

# GUI (install first: sudo apt-get install sqlitebrowser)
sqlitebrowser te9et_taarif_backend/db.sqlite3
```

---

## 📋 Common Tasks

### Count Files by Type

```bash
cd te9et_taarif_backend/media

# Original images
ls -1 | grep -v '^output_' | grep -v '^cropped_' | wc -l

# Processed images
ls -1 output_* | wc -l

# Cropped images
ls -1 cropped_* | wc -l
```

### Find Latest Upload

```bash
ls -lt te9et_taarif_backend/media | head -10
```

### Check Storage Size

```bash
# Media folder size
du -sh te9et_taarif_backend/media

# Database size
du -sh te9et_taarif_backend/db.sqlite3
```

### View Recent API Activity

Check the backend terminal output for requests like:

```
[04/Nov/2025 12:03:45] "POST /api/predict/ HTTP/1.1" 200 2136
```

---

## 🧹 Cleanup Commands

### Remove All Processed Images

```bash
# BE CAREFUL - This deletes files permanently!
rm te9et_taarif_backend/media/output_*
```

### Remove All Cropped Images

```bash
rm te9et_taarif_backend/media/cropped_*
```

### Remove Specific File

```bash
rm te9et_taarif_backend/media/filename.jpg
```

### Clear All Media (DANGEROUS!)

```bash
# Only if you want to start fresh
rm -rf te9et_taarif_backend/media/*
```

---

## 🔐 Database Operations

### Create Admin User

```bash
cd te9et_taarif_backend
source /home/omar/dev/te9et_taarif-main/.venv/bin/activate
python manage.py createsuperuser
```

### View Database Tables

```bash
sqlite3 te9et_taarif_backend/db.sqlite3 ".tables"
```

### Backup Database

```bash
cp te9et_taarif_backend/db.sqlite3 te9et_taarif_backend/db.sqlite3.backup
```

### Reset Database (Keep Structure)

```bash
cd te9et_taarif_backend
python manage.py flush
```

---

## 📊 Statistics

### Your Current Data:

- **Media Folder**: 8.0 MB
- **Database**: 128 KB
- **Total Images**: 185 files
  - Original: 18
  - Processed: 18
  - Cropped fields: 149

### Average Per Upload:

- Images generated: ~10 files (1 original + 1 processed + ~8 cropped)
- Storage per upload: ~444 KB

---

## 🚀 Quick Reference

| What               | Command                                   |
| ------------------ | ----------------------------------------- |
| Check data summary | `./check_data.sh`                         |
| Open media folder  | `nautilus te9et_taarif_backend/media`     |
| Django admin       | `http://127.0.0.1:8000/admin/`            |
| Media via browser  | `http://127.0.0.1:8000/media/`            |
| Django shell       | `python manage.py shell`                  |
| DB browser         | `sqlite3 te9et_taarif_backend/db.sqlite3` |

---

**For detailed guide, see: `HOW_TO_CHECK_DATA.md`**
