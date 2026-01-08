# GITHUB HOSTING - QUICK REFERENCE

## 🚀 5-Minute Setup

### Option A: Automated (Recommended)

**Windows (PowerShell):**

```powershell
.\github-setup.ps1 -RepositoryUrl "https://github.com/your-username/roboflow.git"
```

**Mac/Linux (Bash):**

```bash
bash github-setup.sh https://github.com/your-username/roboflow.git
```

---

## 🔧 Manual Setup (Step by Step)

### 1️⃣ Create GitHub Repository

1. Go: **https://github.com/new**
2. Set:
   - **Name**: `roboflow`
   - **Description**: `Fruit Quality Detection - Flutter + FastAPI`
   - **Public**: Yes (untuk dokumentasi accessible)
3. **Create repository**

### 2️⃣ Copy Repository URL

```
HTTPS: https://github.com/your-username/roboflow.git
SSH:   git@github.com:your-username/roboflow.git
```

### 3️⃣ Setup Git Locally

```powershell
# Configure git (one-time)
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"

# Go to project
cd C:\flutter\project\roboflow

# Initialize
git init

# Add remote
git remote add origin https://github.com/your-username/roboflow.git

# Verify
git remote -v
```

### 4️⃣ Create .gitignore

Already provided in repo. If missing:

```bash
# Copy the .gitignore from GITHUB_HOSTING_GUIDE.md
# Or use: echo "build/" >> .gitignore
```

### 5️⃣ Commit & Push

```bash
# Add all files
git add .

# Commit
git commit -m "Initial commit: Fruit Quality Detection App"

# Setup main branch
git branch -M main

# Push
git push -u origin main
```

Done! ✅

---

## 📚 Daily Commands

```bash
# Check status
git status

# View changes
git diff

# Stage changes
git add lib/
git add backend/

# Commit
git commit -m "fix(api): Increase timeout"

# Push
git push origin main

# Pull latest
git pull origin main

# View history
git log --oneline
```

---

## 🔀 Branching (Team Development)

```bash
# Create feature branch
git checkout -b feat/camera-optimization

# Make changes & commit
git commit -m "feat(camera): Improve quality"

# Push branch
git push origin feat/camera-optimization

# Create Pull Request on GitHub (UI)
# → Merge when approved
# → Delete branch

# Back to main
git checkout main
git pull origin main
```

---

## 🏠 GitHub Pages (Documentation)

```bash
# Create docs folder
mkdir docs

# Copy important docs
cp PRODUCTION_DEPLOYMENT.md docs/
cp README.md docs/index.md

# Push
git add docs/
git commit -m "docs: Add documentation"
git push origin main
```

**Enable on GitHub:**

1. Settings → Pages
2. Source: **main** / Folder: **/docs**
3. Wait 1-2 minutes
4. Visit: `https://your-username.github.io/roboflow`

---

## 🔐 Authentication

### SSH (Recommended)

```bash
# Generate key (if needed)
ssh-keygen -t ed25519 -C "your.email@example.com"

# Add to GitHub: Settings → SSH Keys
# Test: ssh -T git@github.com

# Use SSH URL:
git remote set-url origin git@github.com:your-username/roboflow.git
```

### HTTPS (Personal Access Token)

1. GitHub → Settings → Developer settings → Personal access tokens
2. Create token with `repo` permission
3. Use as password when pushing

---

## 🎯 Common Issues & Fixes

| Issue                           | Fix                                               |
| ------------------------------- | ------------------------------------------------- |
| `Permission denied (publickey)` | Setup SSH key or use HTTPS PAT                    |
| `fatal: not a git repository`   | Run: `git init`                                   |
| `rejected ... non-fast-forward` | Run: `git pull origin main --rebase`              |
| `.env` file in repo             | Add to `.gitignore`, then: `git rm --cached .env` |
| Large files rejected            | Use Git LFS: `git lfs track "*.apk"`              |

---

## 📦 Release Management

```bash
# Create tag
git tag -a v1.0.0 -m "Initial release"

# Push tag
git push origin v1.0.0

# On GitHub:
# → Releases → Create release from tag
# → Add release notes
# → Upload APK/AAB
# → Publish
```

---

## 📊 Repository Status Check

```bash
# See current remote
git remote -v

# See current branch
git branch

# See unpushed commits
git log origin/main..main

# See status
git status -s
```

---

## 🚀 Full Automation (CI/CD)

Create: `.github/workflows/flutter-tests.yml`

```yaml
name: Flutter Tests
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: flutter test
      - run: flutter build apk --release
```

Push workflow:

```bash
git add .github/
git commit -m "ci: Add Flutter tests workflow"
git push origin main
```

GitHub automatically runs tests on every push! 🤖

---

## ✅ Verification Checklist

```
☐ GitHub account created
☐ Repository created (roboflow)
☐ Git configured locally (name + email)
☐ .gitignore created
☐ Initial commit done
☐ Code pushed to GitHub
☐ README visible on GitHub
☐ GitHub Pages enabled (optional)
☐ GitHub Actions setup (optional)
☐ Release created (v1.0.0)
```

---

## 🔗 Useful Links

- **GitHub Docs**: https://docs.github.com
- **Git Cheat Sheet**: https://github.github.com/training-kit
- **GitHub Pages**: https://pages.github.com
- **GitHub Actions**: https://docs.github.com/actions

---

## 🆘 Get Help

```bash
# Git help
git help <command>

# Example:
git help push
git help commit

# Check git version
git --version

# Check GitHub SSH
ssh -T git@github.com
```

---

## 💡 Pro Tips

1. **Commit often**: Small, logical commits are better
2. **Use branches**: Keep main stable, develop on feature branches
3. **Write good messages**: "fix(api): ..." not "update"
4. **Review before push**: `git diff` before committing
5. **Tag releases**: `git tag v1.0.0` for versions
6. **Document everything**: README + guides = better project

---

**Status**: Ready to Push to GitHub ✅

Created: January 8, 2026
Last Updated: January 8, 2026
