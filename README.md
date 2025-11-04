# Te9et Taarif - ID Card Recognition System

A full-stack application for Tunisian ID card detection and text extraction using computer vision and OCR.

## Project Structure

```
te9et_taarif-main/
├── te9et_taarif_backend/     # Django REST API backend
│   ├── inference/            # Main app with ID card detection logic
│   ├── media/                # Uploaded and processed images
│   ├── manage.py
│   └── requirements.txt
└── te9et_taarif_frontend/    # Vue.js frontend
    └── taarif-frontend/
        ├── src/
        └── package.json
```

## Tech Stack

### Backend

- **Django 5.1.2** - Web framework
- **Django REST Framework** - API
- **OpenCV** - Image processing
- **Pytesseract** - OCR
- **Roboflow Inference SDK** - ID card detection
- **SQLite** - Database

### Frontend

- **Vue.js 3** - Frontend framework
- **Vite** - Build tool
- **Tailwind CSS** - Styling
- **Axios** - HTTP client

## Prerequisites

Before running the project, ensure you have:

- **Python 3.12+** installed
- **Node.js 16+** and npm installed
- **Tesseract OCR** installed on your system:

  ```bash
  # Ubuntu/Debian
  sudo apt-get install tesseract-ocr

  # macOS
  brew install tesseract
  ```

## First Time Setup

### 1. Backend Setup

```bash
# Navigate to backend directory
cd te9et_taarif_backend

# Create virtual environment (if not exists)
python3 -m venv ../.venv

# Activate virtual environment
source ../.venv/bin/activate  # On Linux/Mac
# OR
..\.venv\Scripts\activate     # On Windows

# Install Python dependencies
pip install -r requirements.txt

# Run migrations
python manage.py migrate

# (Optional) Create superuser for admin access
python manage.py createsuperuser
```

### 2. Frontend Setup

```bash
# Navigate to frontend directory
cd te9et_taarif_frontend/taarif-frontend

# Install npm dependencies
npm install
```

## How to Start the Project

### Option 1: Manual Start (Two Terminals)

**Terminal 1 - Backend:**

```bash
cd te9et_taarif_backend
source ../.venv/bin/activate
python manage.py runserver
```

**Terminal 2 - Frontend:**

```bash
cd te9et_taarif_frontend/taarif-frontend
npm run dev
```

### Option 2: Quick Start Script

Use the provided startup script:

```bash
# Make script executable (first time only)
chmod +x start_project.sh

# Run the script
./start_project.sh
```

## Access the Application

Once both servers are running:

- **Frontend**: http://localhost:5173/
- **Backend API**: http://127.0.0.1:8000/
- **Django Admin**: http://127.0.0.1:8000/admin/

## API Endpoints

- `POST /api/predict/` - Upload ID card image for detection and OCR

## Environment Variables

The Roboflow API key is currently hardcoded in `inference/views.py`. For production, consider using environment variables:

```python
# .env file
ROBOFLOW_API_KEY=your_api_key_here
```

## Troubleshooting

### Backend Issues

1. **Import errors**: Make sure virtual environment is activated

   ```bash
   source ../.venv/bin/activate
   ```

2. **Database errors**: Run migrations

   ```bash
   python manage.py migrate
   ```

3. **Tesseract not found**: Install tesseract-ocr on your system

### Frontend Issues

1. **Module not found**: Reinstall dependencies

   ```bash
   npm install
   ```

2. **Port 5173 already in use**: Kill the process or change port in `vite.config.js`

3. **CORS errors**: Ensure backend CORS settings include `http://localhost:5173`

## Development

### Adding New Features

1. **Backend**: Add views in `inference/views.py` and routes in `inference/urls.py`
2. **Frontend**: Add components in `src/` directory

### Running Tests

```bash
# Backend
python manage.py test

# Frontend
npm run test
```

## Production Build

### Frontend

```bash
cd te9et_taarif_frontend/taarif-frontend
npm run build
```

### Backend

Configure proper settings for production:

- Set `DEBUG = False`
- Configure allowed hosts
- Use production database (PostgreSQL recommended)
- Set up proper static file serving

## Notes

- The media folder stores uploaded and processed images
- Cropped ID card sections are saved with `cropped_` prefix
- The Roboflow model ID is `full_cid/1`

## License

[Add your license here]

## Contributors

[Add contributors here]
