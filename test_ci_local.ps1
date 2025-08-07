# Local CI/CD Testing Script
Write-Host "Testing CI/CD Components Locally" -ForegroundColor Green

# Test 1: Python Environment
Write-Host "`n1. Testing Python Environment..." -ForegroundColor Yellow
try {
    python --version
    pip --version
    Write-Host "✅ Python environment OK" -ForegroundColor Green
} catch {
    Write-Host "❌ Python environment failed" -ForegroundColor Red
}

# Test 2: pytest Installation
Write-Host "`n2. Testing pytest installation..." -ForegroundColor Yellow
try {
    pip install pytest
    python -m pytest --version
    Write-Host "✅ pytest installation OK" -ForegroundColor Green
} catch {
    Write-Host "❌ pytest installation failed" -ForegroundColor Red
}

# Test 3: Python Tests
Write-Host "`n3. Testing Python tests..." -ForegroundColor Yellow
if (Test-Path "tests") {
    try {
        python -m pytest tests/ -v
        Write-Host "✅ Python tests OK" -ForegroundColor Green
    } catch {
        Write-Host "❌ Python tests failed" -ForegroundColor Red
    }
} else {
    Write-Host "⚠️ No tests directory found" -ForegroundColor Yellow
}

# Test 4: Godot Setup (Windows)
Write-Host "`n4. Testing Godot setup..." -ForegroundColor Yellow
try {
    & ".github/scripts/setup-godot.ps1"
    if (Test-Path "godot/godot.exe") {
        Write-Host "✅ Godot setup OK" -ForegroundColor Green
    } else {
        Write-Host "⚠️ Godot not available, using fallback" -ForegroundColor Yellow
    }
} catch {
    Write-Host "❌ Godot setup failed" -ForegroundColor Red
}

# Test 5: Docker Compose
Write-Host "`n5. Testing Docker Compose..." -ForegroundColor Yellow
try {
    docker-compose --version
    Write-Host "✅ Docker Compose available" -ForegroundColor Green
} catch {
    Write-Host "❌ Docker Compose not available" -ForegroundColor Red
}

# Test 6: Project Structure
Write-Host "`n6. Testing project structure..." -ForegroundColor Yellow
$requiredFiles = @(
    "project.godot",
    "scenes/Launcher.tscn",
    "scripts/Launcher.gd",
    "modules/",
    ".github/workflows/ci.yml"
)

foreach ($file in $requiredFiles) {
    if (Test-Path $file) {
        Write-Host "✅ $file exists" -ForegroundColor Green
    } else {
        Write-Host "❌ $file missing" -ForegroundColor Red
    }
}

Write-Host "`nLocal CI/CD testing complete!" -ForegroundColor Green
Read-Host "Press Enter to continue"
