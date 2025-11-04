# Security Setup Guide

## 🔒 Protecting Sensitive Information

This guide explains how to secure your application before pushing to a public repository.

## Sensitive Information Identified

The following sensitive data has been moved to environment variables:

1. **Django SECRET_KEY** - Used for cryptographic signing
2. **Roboflow API Key** - Access key for ID card detection service
3. **DEBUG mode** - Should be False in production
4. **ALLOWED_HOSTS** - Production domain configuration

## Setup Instructions

### 1. Environment Variables Configuration

#### For Development:

1. Copy the example environment file:

   ```bash
   cp te9et_taarif_backend/.env.example te9et_taarif_backend/.env
   ```

2. Edit `.env` file and add your actual credentials:

   ```bash
   # te9et_taarif_backend/.env
   SECRET_KEY=your-actual-secret-key-here
   ROBOFLOW_API_KEY=your-roboflow-api-key-here
   DEBUG=True
   ALLOWED_HOSTS=localhost,127.0.0.1
   ```

3. **NEVER commit the `.env` file to version control!** It's already in `.gitignore`.

#### Generate a New Django SECRET_KEY:

```python
# Run in Python shell
from django.core.management.utils import get_random_secret_key
print(get_random_secret_key())
```

Or use this command:

```bash
python -c "from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())"
```

### 2. Get Your Roboflow API Key

1. Go to [Roboflow](https://roboflow.com/)
2. Sign up or log in
3. Navigate to your workspace settings
4. Copy your API key
5. Add it to your `.env` file

### 3. Files That Are Ignored

The `.gitignore` file now excludes:

**Sensitive:**

- `.env` - Environment variables with secrets
- `db.sqlite3` - Database with potentially sensitive data
- `*.log` - Log files that may contain sensitive info

**Development:**

- `__pycache__/` - Python cache
- `.venv/` - Virtual environment
- `.vscode/` - IDE settings
- `media/` - Uploaded files

**Personal files:**

- Test images (carte_ident.jpeg, etc.)
- Test scripts (text_code.py, test_ident.py)

### 4. For Production Deployment

Update your `.env` file for production:

```bash
SECRET_KEY=your-strong-production-secret-key
DEBUG=False
ALLOWED_HOSTS=yourdomain.com,www.yourdomain.com
ROBOFLOW_API_KEY=your-roboflow-api-key
```

**Important Production Settings:**

- Set `DEBUG=False`
- Use a strong, unique `SECRET_KEY`
- Set proper `ALLOWED_HOSTS`
- Use environment-specific `.env` files
- Use PostgreSQL instead of SQLite
- Serve static files properly
- Enable HTTPS

### 5. Environment Variables on Server

For production servers, set environment variables using:

**Heroku:**

```bash
heroku config:set SECRET_KEY=your-secret-key
heroku config:set ROBOFLOW_API_KEY=your-api-key
```

**Docker:**
Add to `docker-compose.yml`:

```yaml
environment:
  - SECRET_KEY=${SECRET_KEY}
  - ROBOFLOW_API_KEY=${ROBOFLOW_API_KEY}
```

**Linux Server:**
Add to `.bashrc` or use systemd environment files:

```bash
export SECRET_KEY=your-secret-key
export ROBOFLOW_API_KEY=your-api-key
```

## Verification Checklist

Before pushing to public repository:

- [ ] `.env` file is in `.gitignore`
- [ ] `.env.example` contains only placeholder values
- [ ] No hardcoded API keys in code
- [ ] No hardcoded SECRET_KEY in settings.py
- [ ] Test images/files are in `.gitignore`
- [ ] `db.sqlite3` is in `.gitignore`
- [ ] Media folder is in `.gitignore`
- [ ] All sensitive data uses environment variables

## Testing Security

1. Check what will be committed:

   ```bash
   git status
   ```

2. Search for potential secrets:

   ```bash
   # Check for common patterns
   grep -r "api_key" --exclude-dir=.venv --exclude-dir=node_modules
   grep -r "secret" --exclude-dir=.venv --exclude-dir=node_modules
   grep -r "password" --exclude-dir=.venv --exclude-dir=node_modules
   ```

3. Verify `.env` is ignored:
   ```bash
   git check-ignore .env
   # Should output: .env
   ```

## If Secrets Were Already Committed

If you accidentally committed secrets to git history:

1. **Remove from history** (use with caution):

   ```bash
   git filter-branch --force --index-filter \
   "git rm --cached --ignore-unmatch te9et_taarif_backend/.env" \
   --prune-empty --tag-name-filter cat -- --all
   ```

2. **Rotate all secrets immediately**:

   - Generate new Django SECRET_KEY
   - Regenerate Roboflow API key
   - Update `.env` file

3. **Force push** (if repo is already public):
   ```bash
   git push origin --force --all
   ```

## Additional Security Measures

1. **Add pre-commit hooks** to prevent committing secrets
2. **Use tools like `detect-secrets`** to scan for credentials
3. **Enable GitHub secret scanning** if using GitHub
4. **Regularly rotate API keys and secrets**
5. **Use different keys for development and production**

## Support

If you accidentally expose credentials:

1. Immediately rotate/regenerate them
2. Check Roboflow dashboard for unauthorized usage
3. Update `.env` with new credentials
4. Clear git history if needed

## Resources

- [Django Security Checklist](https://docs.djangoproject.com/en/stable/howto/deployment/checklist/)
- [Python Decouple Documentation](https://pypi.org/project/python-decouple/)
- [OWASP API Security](https://owasp.org/www-project-api-security/)
