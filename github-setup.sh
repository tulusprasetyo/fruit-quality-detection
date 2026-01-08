#!/bin/bash
# GitHub Hosting Automation Script
# Usage: bash github-setup.sh <repository-url>

set -e

REPO_URL="${1:-}"
PROJECT_DIR="$(pwd)"

echo "🚀 GitHub Hosting Setup - Automated"
echo "===================================="

# Validate
if [ -z "$REPO_URL" ]; then
    echo "❌ Usage: bash github-setup.sh <repository-url>"
    echo "   Example: bash github-setup.sh https://github.com/your-username/roboflow.git"
    exit 1
fi

# Step 1: Verify Git
echo ""
echo "📦 Step 1: Verifying Git installation..."
if ! command -v git &> /dev/null; then
    echo "❌ Git not found. Install from: https://git-scm.com"
    exit 1
fi
echo "✅ Git installed: $(git --version)"

# Step 2: Configure Git (if needed)
echo ""
echo "👤 Step 2: Configuring Git user..."
if [ -z "$(git config --global user.name)" ]; then
    read -p "Enter your name: " GIT_NAME
    read -p "Enter your email: " GIT_EMAIL
    git config --global user.name "$GIT_NAME"
    git config --global user.email "$GIT_EMAIL"
    echo "✅ Git user configured"
else
    echo "✅ Git user already configured: $(git config --global user.name)"
fi

# Step 3: Initialize repository
echo ""
echo "📂 Step 3: Initializing repository..."
if [ -d ".git" ]; then
    echo "⚠️  .git directory already exists"
    read -p "Continue with existing repository? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
else
    git init
    echo "✅ Repository initialized"
fi

# Step 4: Add remote
echo ""
echo "🔗 Step 4: Setting up remote..."
if git remote get-url origin &>/dev/null; then
    echo "⚠️  Remote 'origin' already exists"
    EXISTING_URL=$(git remote get-url origin)
    echo "   Current: $EXISTING_URL"
    if [ "$EXISTING_URL" != "$REPO_URL" ]; then
        read -p "Update to new URL? (y/n) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            git remote set-url origin "$REPO_URL"
            echo "✅ Remote updated"
        fi
    else
        echo "✅ Remote already correct"
    fi
else
    git remote add origin "$REPO_URL"
    echo "✅ Remote added: $REPO_URL"
fi

# Step 5: Create .gitignore if missing
echo ""
echo "🚫 Step 5: Checking .gitignore..."
if [ ! -f ".gitignore" ]; then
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
    echo "✅ .gitignore created"
else
    echo "✅ .gitignore already exists"
fi

# Step 6: Check git status
echo ""
echo "📊 Step 6: Checking status..."
echo ""
git status
echo ""

# Step 7: Add and commit
echo ""
echo "💾 Step 7: Staging files..."
CHANGES=$(git status --short | wc -l)
if [ $CHANGES -gt 0 ]; then
    git add .
    STAGED=$(git status --short | wc -l)
    echo "✅ $STAGED file(s) staged"
    
    echo ""
    echo "📝 Step 8: Creating initial commit..."
    if ! git diff --cached --exit-code >/dev/null; then
        git commit -m "Initial commit: Fruit Quality Detection App

- Flutter frontend with Riverpod state management
- FastAPI backend with Roboflow integration
- Production-ready deployment guides
- Comprehensive documentation"
        echo "✅ Commit created"
    else
        echo "⚠️  No changes to commit"
    fi
else
    echo "⚠️  No changes to stage"
fi

# Step 9: Set main branch
echo ""
echo "🔀 Step 9: Setting up main branch..."
CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
if [ "$CURRENT_BRANCH" != "main" ]; then
    git branch -M main
    echo "✅ Branch renamed to 'main'"
else
    echo "✅ Already on 'main' branch"
fi

# Step 10: Push
echo ""
echo "⬆️  Step 10: Pushing to GitHub..."
echo "This may prompt for authentication..."
echo ""

if git push -u origin main 2>/dev/null; then
    echo ""
    echo "✅ Successfully pushed to GitHub!"
    echo ""
    echo "🎉 Your repository is now online!"
    echo ""
    echo "Repository URL: $REPO_URL"
    echo "GitHub URL: $(echo $REPO_URL | sed 's/.git$//')"
    echo ""
else
    echo "❌ Push failed. Possible issues:"
    echo "   1. Check internet connection"
    echo "   2. Verify SSH key or Personal Access Token"
    echo "   3. Check repository URL is correct"
    echo ""
    echo "Try manually: git push -u origin main"
    exit 1
fi

echo ""
echo "✅ GitHub Setup Complete!"
echo ""
echo "Next steps:"
echo "1. Visit your GitHub repository"
echo "2. Setup GitHub Pages (Settings → Pages)"
echo "3. Create releases and tags"
echo "4. Configure GitHub Actions (optional)"
echo ""
echo "Documentation: GITHUB_HOSTING_GUIDE.md"
