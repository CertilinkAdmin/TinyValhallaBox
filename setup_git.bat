@echo off
echo Setting up Git repository for BTC Hackathon project...

REM Add Git to PATH for this session
set PATH=%PATH%;C:\Program Files\Git\bin

REM Check if Git is available
git --version
if %errorlevel% neq 0 (
    echo Git not found in PATH. Trying to find Git installation...
    if exist "C:\Program Files\Git\bin\git.exe" (
        echo Found Git at C:\Program Files\Git\bin\git.exe
        set GIT_CMD="C:\Program Files\Git\bin\git.exe"
    ) else (
        echo Git not found. Please install Git for Windows.
        pause
        exit /b 1
    )
) else (
    set GIT_CMD=git
)

REM Initialize Git repository
echo Initializing Git repository...
%GIT_CMD% init

REM Add all files
echo Adding files to repository...
%GIT_CMD% add .

REM Create initial commit
echo Creating initial commit...
%GIT_CMD% commit -m "Initial commit: BTC Hackathon project with CI/CD setup"

echo Git repository setup complete!
echo.
echo Next steps:
echo 1. Create a GitHub repository
echo 2. Add the remote origin: git remote add origin YOUR_REPO_URL
echo 3. Push to GitHub: git push -u origin main
echo.
pause
