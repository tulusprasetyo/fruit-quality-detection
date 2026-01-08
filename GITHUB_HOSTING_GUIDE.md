# 🚀 GITHUB HOSTING GUIDE - Complete Setup

**Panduan lengkap untuk push code ke GitHub + hosting dokumentasi**

---

## 📋 Table of Contents

1. [Prerequisites](#prerequisites)
2. [Setup GitHub Repository](#setup-github-repository)
3. [Push Code ke GitHub](#push-code-ke-github)
4. [GitHub Pages untuk Dokumentasi](#github-pages-untuk-dokumentasi)
5. [GitHub Actions untuk CI/CD](#github-actions-untuk-cicd)
6. [GitHub Secrets & Security](#github-secrets--security)
7. [Release Management](#release-management)
8. [Troubleshooting](#troubleshooting)

---

## ✅ Prerequisites

### Required

```
☐ Git installed: git --version (v2.0+)
☐ GitHub account: https://github.com (free)
☐ SSH key atau Personal Access Token (PAT)
☐ Code ready to push (sudah di local)
```

### Verify Git Installation

```bash
git --version
git config --global user.name
git config --global user.email
```

If not configured:

```bash
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

---

## 📱 Setup GitHub Repository

### Step 1: Create Repository on GitHub

1. Go to: **https://github.com/new**
2. Fill in:
   ```
   Repository name: roboflow
   Description: Fruit Quality Detection - Flutter + FastAPI
   Public / Private: Public (untuk dokumentasi accessible)
   Add .gitignore: Yes → Python + Dart
   Add README.md: No (kita sudah punya)
   License: MIT (atau sesuai preference)
   ```
3. Click: **Create repository**

### Step 2: Get Repository URL

After creation, copy URL:

```
HTTPS: https://github.com/your-username/roboflow.git
SSH:   git@github.com:your-username/roboflow.git
```

Choose **SSH** if already setup, otherwise **HTTPS**

### Step 3: Setup SSH Key (Recommended)

If using SSH:

```bash
# Generate SSH key (if not exists)
ssh-keygen -t ed25519 -C "your.email@example.com"

# Press Enter for default location
# Enter passphrase (optional)

# Copy public key
cat ~/.ssh/id_ed25519.pub
# Or Windows:
type %USERPROFILE%\.ssh\id_ed25519.pub | clip
```

Add to GitHub:

```
1. Go: https://github.com/settings/keys
2. Click: New SSH key
3. Paste public key
4. Click: Add SSH key
5. Test: ssh -T git@github.com
   Expected: Hi your-username! You've successfully authenticated.
```

### Step 4: Initialize Git Repository Locally

```bash
# Go to project directory
cd C:\flutter\project\roboflow

# Initialize Git
git init

# Add GitHub as remote
git remote add origin https://github.com/your-username/roboflow.git
# OR with SSH:
git remote add origin git@github.com:your-username/roboflow.git

# Verify
git remote -v
# Should show:
# origin  https://github.com/your-username/roboflow.git (fetch)
# origin  https://github.com/your-username/roboflow.git (push)
```

---

## 📤 Push Code ke GitHub

### Step 1: Create .gitignore (if not exists)

```bash
# Create .gitignore file
cat > .gitignore << 'EOF'
# Flutter
build/
ios/Flutter/Flutter.framework/
ios/Flutter/Flutter.podspec
ios/Pods/
.dart_tool/
.packages
*.iml
*.lock

# Android
android/.gradle/
android/app/debug/
android/app/release/
android/*.jks
android/*.keystore
android/local.properties
*.apk
*.aab

# Backend
backend/venv/
backend/.env
backend/__pycache__/
backend/.pytest_cache/
backend/*.egg-info/
backend/build/
backend/dist/

# IDE
.vscode/
.idea/
*.swp
*.swo
*~

# OS
.DS_Store
Thumbs.db

# Secrets
.env
.env.local
.env.*.local
secrets/

# Build outputs
build/
dist/
EOF
```

### Step 2: Stage & Commit Files

```bash
# Add all files
git add .

# Or add specific files
git add lib/
git add backend/
git add pubspec.yaml
git add requirements.txt
git add android/
git add ios/

# Check what's staged
git status

# Commit
git commit -m "Initial commit: Fruit Quality Detection App

- Flutter frontend with Riverpod state management
- FastAPI backend with Roboflow integration
- Production-ready deployment guides
- Comprehensive documentation"
```

### Step 3: Push to GitHub

```bash
# Push to main branch
git branch -M main
git push -u origin main

# Expected output:
# Counting objects: ...
# Compressing objects: ...
# Writing objects: ...
# To github.com:your-username/roboflow.git
#  * [new branch]      main -> main
# Branch 'main' set up to track remote tracking branch 'main' from 'origin'.
```

### Step 4: Verify on GitHub

```
1. Go: https://github.com/your-username/roboflow
2. Should see all your files
3. Check: README.md displays correctly
4. Check: All directories visible
```

---

## 📝 After Initial Push - Regular Workflow

### Daily Development

```bash
# Before starting work
git pull origin main

# Make changes to files
# Edit lib/...
# Edit backend/...

# Check changes
git status

# Stage changes
git add lib/
git add backend/
# Or: git add .

# Commit with meaningful message
git commit -m "Add camera permission handling for iOS"

# Push to GitHub
git push origin main
```

### Commit Message Best Practices

```
Format: <type>(<scope>): <subject>

Types:
- feat:  New feature
- fix:   Bug fix
- docs:  Documentation
- style: Code style (formatting, etc)
- refactor: Code refactoring
- perf:  Performance improvement
- test:  Add tests
- ci:    CI/CD changes
- chore: Build config, dependencies

Examples:
✓ feat(camera): Add camera permission handling
✓ fix(api): Increase timeout from 60s to 90s
✓ docs(deployment): Add Render deployment guide
✓ refactor(services): Simplify error handling
✗ fixed stuff
✗ update
```

### Branching Strategy (Optional)

For team development:

```bash
# Create feature branch
git checkout -b feat/camera-optimization

# Make changes
# ...

# Commit
git commit -m "feat(camera): Optimize image quality settings"

# Push
git push origin feat/camera-optimization

# Create Pull Request on GitHub
# - Go to GitHub
# - Click: Compare & pull request
# - Add description
# - Click: Create pull request

# After review & merge on GitHub
# Back to main locally
git checkout main
git pull origin main
```

---

## 📄 GitHub Pages - Host Documentation

GitHub Pages automatically hosts your documentation from repository.

### Option 1: Docs Folder (Simple)

```bash
# Create docs folder
mkdir -p docs

# Copy important documentation
cp README.md docs/index.md
cp PRODUCTION_DEPLOYMENT.md docs/
cp PRODUCTION_BUILD_GUIDE.md docs/
cp PRODUCTION_TESTING_CHECKLIST.md docs/
cp PRODUCTION_TROUBLESHOOTING.md docs/

# Or create docs/README.md that links to files
cat > docs/README.md << 'EOF'
# Fruit Quality Detection - Documentation

## 🚀 Deployment
- [Production Deployment](../PRODUCTION_DEPLOYMENT.md)
- [Build Guide](../PRODUCTION_BUILD_GUIDE.md)
- [Testing Checklist](../PRODUCTION_TESTING_CHECKLIST.md)

## 📖 Development
- [README](../README.md)
- [Implementation Guide](../IMPLEMENTATION_GUIDE.md)
- [Quick Start](../QUICK_START.md)

## 🔧 Troubleshooting
- [Production Troubleshooting](../PRODUCTION_TROUBLESHOOTING.md)
EOF

# Push to GitHub
git add docs/
git commit -m "docs: Add documentation to GitHub Pages"
git push origin main
```

### Option 2: Using GitHub Pages Theme

1. Go: **Settings → Pages**
2. Source: **Deploy from a branch**
3. Branch: **main** / Folder: **/docs**
4. Theme: Choose theme (optional)
5. Wait 1-2 minutes
6. Your docs available at: `https://your-username.github.io/roboflow`

### Option 3: Auto-generate with Jekyll (Advanced)

For nice documentation site:

```bash
# Install Jekyll locally (optional, for preview)
gem install jekyll bundler

# Create _config.yml
cat > docs/_config.yml << 'EOF'
title: Fruit Quality Detection
description: Flutter + FastAPI App with Roboflow AI
theme: jekyll-theme-minimal
EOF

# Push & GitHub auto-builds
git add docs/
git commit -m "docs: Setup GitHub Pages with Jekyll"
git push origin main
```

Visit: `https://your-username.github.io/roboflow`

---

## ⚙️ GitHub Actions - Automated Testing

### Setup Workflow (Optional but Recommended)

Create: `.github/workflows/flutter-tests.yml`

```yaml
name: Flutter Tests

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest

    steps:
      - uses: actions/checkout@v3

      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: "3.0.0"

      - name: Get dependencies
        run: flutter pub get

      - name: Analyze code
        run: flutter analyze

      - name: Run tests
        run: flutter test

      - name: Build APK
        run: flutter build apk --release

  backend-tests:
    runs-on: ubuntu-latest

    steps:
      - uses: actions/checkout@v3

      - name: Setup Python
        uses: actions/setup-python@v4
        with:
          python-version: "3.10"

      - name: Install dependencies
        run: |
          cd backend
          pip install -r requirements.txt

      - name: Run tests
        run: |
          cd backend
          pytest -v
```

Push this file:

```bash
mkdir -p .github/workflows
# Create file .github/workflows/flutter-tests.yml (copy content above)
git add .github/
git commit -m "ci: Add GitHub Actions workflow for testing"
git push origin main
```

After push, GitHub automatically:

```
1. Runs flutter tests
2. Runs backend tests
3. Shows results as badge
4. Blocks merge if tests fail (optional)
```

### Add Build Status Badge to README

Add to top of README.md:

```markdown
# 🍎 Fruit Quality Detection

[![Flutter Tests](https://github.com/your-username/roboflow/workflows/Flutter%20Tests/badge.svg)](https://github.com/your-username/roboflow/actions)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
```

---

## 🔐 GitHub Secrets - Secure Credentials

For production deployment via GitHub Actions:

### Add Secrets to Repository

```
1. Go: GitHub → Settings → Secrets and variables → Actions
2. Click: New repository secret
3. Add secrets:

   ROBOFLOW_API_KEY
   Value: your-actual-api-key

   RENDER_API_KEY
   Value: your-render-api-key

   PLAYSTORE_KEYSTORE_B64
   Value: (base64 encoded keystore file)
```

### Use Secrets in Workflow

```yaml
- name: Deploy to Render
  env:
    ROBOFLOW_API_KEY: ${{ secrets.ROBOFLOW_API_KEY }}
  run: |
    curl -X POST https://api.render.com/deploy \
      -H "Authorization: Bearer ${{ secrets.RENDER_API_KEY }}"
```

---

## 📦 Release Management

### Create GitHub Releases

```bash
# Tag your release
git tag -a v1.0.0 -m "Initial release: Production ready"

# Push tag
git push origin v1.0.0
```

On GitHub:

```
1. Go: Releases → Create release
2. Choose tag: v1.0.0
3. Add release notes:

   Release Notes:
   ## 🎉 Initial Release

   ### Features
   - Flutter app with camera integration
   - FastAPI backend with Roboflow
   - Production deployment ready

   ### Fixes
   - Camera permission handling
   - Timeout optimization

   ### Downloads
   - [APK](link-to-apk)
   - [Source code](zip)

4. Upload APK/AAB files
5. Publish release
```

Your users can download from: `https://github.com/your-username/roboflow/releases`

---

## 📊 Repository Structure on GitHub

After push, your repository akan terlihat seperti:

```
roboflow/
├── .github/
│   └── workflows/
│       └── flutter-tests.yml
├── android/
├── ios/
├── lib/
├── backend/
├── docs/
├── test/
├── assets/
├── .gitignore
├── README.md
├── pubspec.yaml
├── requirements.txt
├── PRODUCTION_DEPLOYMENT.md
├── PRODUCTION_BUILD_GUIDE.md
├── PRODUCTION_TESTING_CHECKLIST.md
├── PRODUCTION_TROUBLESHOOTING.md
└── ... (other docs)
```

---

## 🔗 Share Your Repository

After push, share with:

```
GitHub URL: https://github.com/your-username/roboflow
GitHub Pages Docs: https://your-username.github.io/roboflow

Social Media:
Check out my Fruit Quality Detection app on GitHub! 🍎
Combining Flutter, FastAPI, and Roboflow AI for production-ready fruit analysis.
#Flutter #FastAPI #AI #GitHub
```

---

## 🆘 Troubleshooting

### Issue 1: "Permission denied (publickey)"

```bash
# Solution: SSH key not set up correctly
# Either:

# Option 1: Use HTTPS instead
git remote set-url origin https://github.com/your-username/roboflow.git

# Option 2: Setup SSH correctly
ssh-keygen -t ed25519 -C "your.email@example.com"
# Add public key to GitHub Settings
ssh -T git@github.com  # Test

# Then try push again:
git push origin main
```

### Issue 2: "fatal: not a git repository"

```bash
# Solution: Initialize Git
git init
git remote add origin https://github.com/your-username/roboflow.git
```

### Issue 3: "rejected ... non-fast-forward"

```bash
# Solution: Local branch behind remote
git pull origin main --rebase

# Or force if you're sure:
git push origin main --force-with-lease  # Safer than --force
```

### Issue 4: Files not showing in GitHub

```bash
# Solution: May be in .gitignore
# Check: git status
# Verify: .gitignore entries

# To force add (remove from .gitignore if needed):
git add -f filename
```

### Issue 5: Large files rejected

```bash
# GitHub limits files to 100MB
# Solution: Use Git LFS for large files

# Install Git LFS:
# https://git-lfs.github.com

# Track large files:
git lfs track "*.apk"
git add .gitattributes
git add large-file.apk
git commit -m "Add large file with Git LFS"
git push origin main
```

---

## ✅ Quick Reference Commands

```bash
# Setup
git init
git remote add origin https://github.com/user/roboflow.git

# Initial push
git add .
git commit -m "Initial commit"
git branch -M main
git push -u origin main

# Daily workflow
git pull origin main
git add <files>
git commit -m "commit message"
git push origin main

# Create branch
git checkout -b feature-name
git push -u origin feature-name

# Create release
git tag -a v1.0.0 -m "Release notes"
git push origin v1.0.0

# Check status
git status
git log
git remote -v
```

---

## 🎯 Final Checklist

```
☐ GitHub account created
☐ Repository created
☐ SSH key setup (or HTTPS ready)
☐ Git initialized locally
☐ .gitignore created
☐ Initial commit done
☐ Code pushed to GitHub
☐ README visible on GitHub
☐ GitHub Pages setup (optional)
☐ GitHub Actions workflow setup (optional)
☐ Secrets configured (if needed)
☐ Release created (v1.0.0)
☐ Share link with team
```

---

## 📚 Useful Resources

```
GitHub Docs:
https://docs.github.com

Git Cheat Sheet:
https://github.github.com/training-kit/downloads/github-git-cheat-sheet.pdf

GitHub Pages:
https://pages.github.com

GitHub Actions:
https://docs.github.com/en/actions
```

---

**Status**: READY FOR GITHUB ✅

Your project is now ready to be pushed to GitHub with proper documentation and CI/CD setup!

Last Updated: January 8, 2026
