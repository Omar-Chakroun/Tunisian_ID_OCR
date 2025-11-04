# Quick Start Guide - Te9et Taarif

## How to Start the Project in the Future

### Option 1: Using the Quick Start Script (Recommended) 🚀

```bash
# Navigate to project directory
cd /home/omar/dev/te9et_taarif-main

# Run the startup script
./start_project.sh
```

This script will:

- ✅ Check and create virtual environment if needed
- ✅ Install missing dependencies automatically
- ✅ Start both backend and frontend servers
- ✅ Show you the URLs to access
- Press `Ctrl+C` to stop both servers

---

### Option 2: Manual Start (Two Terminals)

#### Terminal 1 - Django Backend:

```bash
cd /home/omar/dev/te9et_taarif-main/te9et_taarif_backend
source /home/omar/dev/te9et_taarif-main/.venv/bin/activate
python manage.py runserver
```

#### Terminal 2 - Vue Frontend:

```bash
cd /home/omar/dev/te9et_taarif-main/te9et_taarif_frontend/taarif-frontend
npm run dev
```

---

## Access URLs

Once running, open your browser:

- **Frontend**: http://localhost:5173/
- **Backend API**: http://127.0.0.1:8000/
- **Admin Panel**: http://127.0.0.1:8000/admin/

---

## Troubleshooting

### If dependencies are missing:

**Backend:**

```bash
source /home/omar/dev/te9et_taarif-main/.venv/bin/activate
pip install -r te9et_taarif_backend/requirements.txt
```

**Frontend:**

```bash
cd te9et_taarif_frontend/taarif-frontend
npm install
```

### If port is already in use:

```bash
# Kill process on port 8000 (backend)
sudo lsof -t -i:8000 | xargs kill -9

# Kill process on port 5173 (frontend)
sudo lsof -t -i:5173 | xargs kill -9
```

### If Tesseract is not found:

```bash
sudo apt-get install tesseract-ocr tesseract-ocr-ara
```

---

## Project Structure

```
te9et_taarif-main/
├── start_project.sh          # Quick startup script
├── README.md                  # Full documentation
├── te9et_taarif_backend/     # Django backend
│   ├── manage.py
│   ├── requirements.txt
│   └── inference/            # Main app
└── te9et_taarif_frontend/    # Vue.js frontend
    └── taarif-frontend/
        └── package.json
```

---

## Common Tasks

### Run migrations:

```bash
cd te9et_taarif_backend
source /home/omar/dev/te9et_taarif-main/.venv/bin/activate
python manage.py migrate
```

### Create admin user:

```bash
cd te9et_taarif_backend
source /home/omar/dev/te9et_taarif-main/.venv/bin/activate
python manage.py createsuperuser
```

### Build frontend for production:

```bash
cd te9et_taarif_frontend/taarif-frontend
npm run build
```

---

## Notes

- The backend uses Roboflow API for ID card detection
- Currently, pytesseract is imported but not actively used for OCR
- Cropped images are saved in `media/` folder with `cropped_` prefix
