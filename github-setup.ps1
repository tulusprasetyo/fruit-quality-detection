# GitHub Hosting Setup - PowerShell Script
# Usage: .\github-setup.ps1 -RepositoryUrl "https://github.com/your-username/roboflow.git"

param(
    [string]$RepositoryUrl = ""
)

# Colors
$Green = "Green"
$Red = "Red"
$Yellow = "Yellow"
$Cyan = "Cyan"

function Write-Success {
    param([string]$Message)
    Write-Host "✅ $Message" -ForegroundColor $Green
}

function Write-Error-Custom {
    param([string]$Message)
    Write-Host "❌ $Message" -ForegroundColor $Red
}

function Write-Warning-Custom {
    param([string]$Message)
    Write-Host "⚠️  $Message" -ForegroundColor $Yellow
}

function Write-Info {
    param([string]$Message)
    Write-Host "ℹ️  $Message" -ForegroundColor $Cyan
}

# Start
Write-Host ""
Write-Host "🚀 GitHub Hosting Setup - PowerShell" -ForegroundColor $Cyan
Write-Host "====================================" -ForegroundColor $Cyan

# Validate
if ([string]::IsNullOrEmpty($RepositoryUrl)) {
    Write-Error-Custom "Missing repository URL"
    Write-Host ""
    Write-Host "Usage: .\github-setup.ps1 -RepositoryUrl `"https://github.com/your-username/roboflow.git`""
    Write-Host ""
    Write-Host "Example:"
    Write-Host "  .\github-setup.ps1 -RepositoryUrl `"https://github.com/john/roboflow.git`""
    exit 1
}

# Step 1: Verify Git
Write-Host ""
Write-Host "📦 Step 1: Verifying Git installation..." -ForegroundColor $Cyan
try {
    $GitVersion = (git --version) 2>&1
    Write-Success "Git installed: $GitVersion"
} catch {
    Write-Error-Custom "Git not found. Install from: https://git-scm.com"
    exit 1
}

# Step 2: Configure Git User
Write-Host ""
Write-Host "👤 Step 2: Configuring Git user..." -ForegroundColor $Cyan
$GitName = git config --global user.name
$GitEmail = git config --global user.email

if ([string]::IsNullOrEmpty($GitName)) {
    Write-Host "Enter your name: " -NoNewline
    $GitName = Read-Host
    git config --global user.name "$GitName"
}

if ([string]::IsNullOrEmpty($GitEmail)) {
    Write-Host "Enter your email: " -NoNewline
    $GitEmail = Read-Host
    git config --global user.email "$GitEmail"
}

Write-Success "Git user configured: $GitName <$GitEmail>"

# Step 3: Initialize Repository
Write-Host ""
Write-Host "📂 Step 3: Initializing repository..." -ForegroundColor $Cyan
if (Test-Path ".git" -PathType Container) {
    Write-Warning-Custom ".git directory already exists"
    $Continue = Read-Host "Continue with existing repository? (y/n)"
    if ($Continue -ne "y") {
        exit 0
    }
} else {
    git init | Out-Null
    Write-Success "Repository initialized"
}

# Step 4: Setup Remote
Write-Host ""
Write-Host "🔗 Step 4: Setting up remote..." -ForegroundColor $Cyan
try {
    $ExistingUrl = git remote get-url origin 2>&1
    if ($ExistingUrl -and $ExistingUrl -ne $RepositoryUrl) {
        Write-Warning-Custom "Remote 'origin' already exists: $ExistingUrl"
        $Update = Read-Host "Update to new URL? (y/n)"
        if ($Update -eq "y") {
            git remote set-url origin "$RepositoryUrl"
            Write-Success "Remote updated"
        }
    } else {
        Write-Success "Remote is correct: $RepositoryUrl"
    }
} catch {
    git remote add origin "$RepositoryUrl" | Out-Null
    Write-Success "Remote added: $RepositoryUrl"
}

# Step 5: Create .gitignore
Write-Host ""
Write-Host "🚫 Step 5: Checking .gitignore..." -ForegroundColor $Cyan
if (-not (Test-Path ".gitignore")) {
    $GitignoreContent = @"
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
"@

    Set-Content -Path ".gitignore" -Value $GitignoreContent -Encoding UTF8
    Write-Success ".gitignore created"
} else {
    Write-Success ".gitignore already exists"
}

# Step 6: Check Status
Write-Host ""
Write-Host "📊 Step 6: Checking status..." -ForegroundColor $Cyan
Write-Host ""
git status
Write-Host ""

# Step 7: Add Files
Write-Host ""
Write-Host "💾 Step 7: Staging files..." -ForegroundColor $Cyan
git add . | Out-Null
$Status = git status --short
$Changes = @($Status | Where-Object {$_}).Count

if ($Changes -gt 0) {
    Write-Success "$Changes file(s) staged"
    
    # Step 8: Commit
    Write-Host ""
    Write-Host "📝 Step 8: Creating initial commit..." -ForegroundColor $Cyan
    $CommitMessage = @"
Initial commit: Fruit Quality Detection App

- Flutter frontend with Riverpod state management
- FastAPI backend with Roboflow integration
- Production-ready deployment guides
- Comprehensive documentation
"@

    git commit -m $CommitMessage | Out-Null
    Write-Success "Initial commit created"
} else {
    Write-Warning-Custom "No changes to commit"
}

# Step 9: Setup Main Branch
Write-Host ""
Write-Host "🔀 Step 9: Setting up main branch..." -ForegroundColor $Cyan
$CurrentBranch = git rev-parse --abbrev-ref HEAD
if ($CurrentBranch -ne "main") {
    git branch -M main | Out-Null
    Write-Success "Branch renamed to 'main'"
} else {
    Write-Success "Already on 'main' branch"
}

# Step 10: Push
Write-Host ""
Write-Host "⬆️  Step 10: Pushing to GitHub..." -ForegroundColor $Cyan
Write-Host "This may prompt for authentication..." -ForegroundColor $Yellow
Write-Host ""

try {
    git push -u origin main 2>&1 | ForEach-Object {
        Write-Host $_
    }
    
    Write-Host ""
    Write-Success "Successfully pushed to GitHub!"
    Write-Host ""
    Write-Host "🎉 Your repository is now online!" -ForegroundColor $Cyan
    Write-Host ""
    Write-Host "Repository URL: $RepositoryUrl"
    Write-Host "GitHub URL: $($RepositoryUrl.Replace('.git', ''))"
    Write-Host ""
    
} catch {
    Write-Error-Custom "Push failed!"
    Write-Host ""
    Write-Host "Possible issues:" -ForegroundColor $Yellow
    Write-Host "1. Check internet connection"
    Write-Host "2. Verify GitHub Personal Access Token (if using HTTPS)"
    Write-Host "3. Verify SSH key setup (if using SSH)"
    Write-Host "4. Check repository URL is correct"
    Write-Host ""
    Write-Host "Try manually:"
    Write-Host "  git push -u origin main"
    exit 1
}

Write-Host ""
Write-Success "GitHub Setup Complete!"
Write-Host ""
Write-Host "Next steps:" -ForegroundColor $Cyan
Write-Host "1. Visit your GitHub repository"
Write-Host "2. Setup GitHub Pages (Settings → Pages)"
Write-Host "3. Create releases and tags"
Write-Host "4. Configure GitHub Actions (optional)"
Write-Host ""
Write-Host "Documentation: GITHUB_HOSTING_GUIDE.md" -ForegroundColor $Green
