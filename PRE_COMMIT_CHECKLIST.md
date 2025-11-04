# Pre-Commit Security Checklist ✓

Before pushing to GitHub, verify:

## Files & Folders

- [ ] `.env` file exists and is in `.gitignore`
- [ ] `.env.example` contains only placeholders (no real keys)
- [ ] No `db.sqlite3` will be committed
- [ ] No test images (carte_ident\*.jpeg, Scan.jpg) will be committed
- [ ] No personal test files (text_code.py, test_ident.py) will be committed
- [ ] Virtual environment folder (`.venv/`) is ignored

## Code Security

- [ ] No hardcoded API keys in `views.py`
- [ ] No hardcoded SECRET_KEY in `settings.py`
- [ ] All secrets use environment variables via `config()`
- [ ] DEBUG is set via environment variable
- [ ] ALLOWED_HOSTS uses environment variable

## Git Check Commands

Run these before committing:

```bash
# 1. Check git status
git status

# 2. Verify .env is ignored
git check-ignore te9et_taarif_backend/.env
# Should output: te9et_taarif_backend/.env

# 3. Check what files will be committed
git diff --cached --name-only

# 4. Search for potential secrets in staged files
git diff --cached | grep -i "api_key\|secret_key\|password"

# 5. Verify no sensitive files are tracked
git ls-files | grep -E "\.env$|db\.sqlite3|carte_ident"
# Should return nothing
```

## Quick Security Scan

```bash
# Search for hardcoded secrets (from project root)
cd /home/omar/dev/te9et_taarif-main

# Check for API keys
grep -r "XVk0fnBjpc9ThXX1xCzW" --exclude-dir=.venv --exclude-dir=node_modules --exclude-dir=.git

# Check for Django secret key
grep -r "django-insecure-id%0q" --exclude-dir=.venv --exclude-dir=node_modules --exclude-dir=.git

# Should only appear in .env file (which is gitignored)
```

## Safe to Commit

These files are SAFE and SHOULD be committed:

- ✅ `.gitignore`
- ✅ `.env.example` (with placeholders only)
- ✅ `requirements.txt`
- ✅ `settings.py` (using environment variables)
- ✅ `views.py` (using environment variables)
- ✅ `SECURITY_SETUP.md`
- ✅ `README.md`
- ✅ All frontend code
- ✅ Django models, urls, apps

## NEVER Commit

These should NEVER be committed:

- ❌ `.env` (contains real secrets)
- ❌ `db.sqlite3` (may contain sensitive data)
- ❌ `media/` folder (uploaded images)
- ❌ Personal test files
- ❌ API keys or passwords in code
- ❌ Log files

## First-Time Setup for Collaborators

Share this with team members:

1. Clone the repository
2. Copy `.env.example` to `.env`
3. Ask project admin for API keys
4. Fill in `.env` with provided credentials
5. Run `pip install -r requirements.txt`
6. Run `npm install` in frontend folder

## Emergency: If Secrets Were Exposed

1. **Immediately** rotate all credentials:
   - Generate new Django SECRET_KEY
   - Regenerate Roboflow API key
2. Update `.env` with new values

3. If already pushed to GitHub:
   - Remove from git history
   - Force push
   - Notify team of new credentials

## Final Check Before Push

```bash
# Review what you're about to commit
git diff --cached

# Check commit message is descriptive
git log -1

# Push only if everything looks good
git push origin master
```

---

**Remember:** When in doubt, don't commit! Ask for review first.
