# Setup Git repository for BTC Hackathon project
Write-Host "Setting up Git repository for BTC Hackathon project..." -ForegroundColor Green

# Add Git to PATH for this session
$env:PATH += ";C:\Program Files\Git\bin"

# Check if Git is available
try {
    $gitVersion = & git --version 2>$null
    if ($gitVersion) {
        Write-Host "Git found: $gitVersion" -ForegroundColor Green
        $gitCmd = "git"
    } else {
        throw "Git not found in PATH"
    }
} catch {
    Write-Host "Git not found in PATH. Trying to find Git installation..." -ForegroundColor Yellow
    if (Test-Path "C:\Program Files\Git\bin\git.exe") {
        Write-Host "Found Git at C:\Program Files\Git\bin\git.exe" -ForegroundColor Green
        $gitCmd = "C:\Program Files\Git\bin\git.exe"
    } else {
        Write-Host "Git not found. Please install Git for Windows." -ForegroundColor Red
        Read-Host "Press Enter to exit"
        exit 1
    }
}

# Initialize Git repository
Write-Host "Initializing Git repository..." -ForegroundColor Green
& $gitCmd init

# Add all files
Write-Host "Adding files to repository..." -ForegroundColor Green
& $gitCmd add .

# Create initial commit
Write-Host "Creating initial commit..." -ForegroundColor Green
& $gitCmd commit -m "Initial commit: BTC Hackathon project with CI/CD setup"

Write-Host "Git repository setup complete!" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "1. Create a GitHub repository" -ForegroundColor White
Write-Host "2. Add the remote origin: git remote add origin YOUR_REPO_URL" -ForegroundColor White
Write-Host "3. Push to GitHub: git push -u origin main" -ForegroundColor White
Write-Host ""
Read-Host "Press Enter to continue"
