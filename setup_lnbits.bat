@echo off
REM BTC Hackathon - LNbits Development Environment Setup
REM This script sets up the local LNbits environment for development

echo 🚀 Setting up BTC Hackathon LNbits Development Environment...

REM Check if Docker is installed
docker --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker is not installed. Please install Docker Desktop first.
    pause
    exit /b 1
)

REM Check if Docker Compose is installed
docker-compose --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker Compose is not installed. Please install Docker Compose first.
    pause
    exit /b 1
)

REM Create necessary directories
echo 📁 Creating directories...
if not exist "lnd" mkdir lnd
if not exist ".env" mkdir .env

REM Create .env file for environment variables
echo 🔧 Creating environment configuration...
(
echo # LNbits Configuration
echo LNBITS_URL=http://localhost:8888
echo LNBITS_ADMIN_KEY=your-admin-key-here
echo.
echo # Bitcoin Configuration ^(for development^)
echo BITCOIN_RPC_HOST=localhost
echo BITCOIN_RPC_PORT=8332
echo BITCOIN_RPC_USER=bitcoin
echo BITCOIN_RPC_PASS=bitcoin
echo.
echo # Development Settings
echo ENVIRONMENT=development
echo DEBUG=true
) > .env

echo ✅ Environment file created: .env

REM Start the Docker services
echo 🐳 Starting Docker services...
docker-compose up -d

echo.
echo ⏳ Services are starting up...
echo This may take a few minutes on first run...
echo.
echo 📋 Services will be available at:
echo    Bitcoin Core: http://localhost:8332
echo    LND: http://localhost:8080
echo    LNbits: http://localhost:8888
echo.
echo 🔑 Next steps:
echo    1. Wait for services to be ready ^(check with 'docker-compose ps'^)
echo    2. Visit http://localhost:8888 to access LNbits
echo    3. Create a wallet if needed
echo    4. Copy the admin key to your .env file
echo    5. Test the LNbits client in your Godot project
echo.
echo 🛠️  Useful commands:
echo    docker-compose logs -f lnbits    # View LNbits logs
echo    docker-compose logs -f lnd        # View LND logs
echo    docker-compose down              # Stop all services
echo    docker-compose up -d             # Start all services
echo.
echo 💡 For development, set these environment variables in your Godot project:
echo    LNBITS_URL=http://localhost:8888
echo    LNBITS_ADMIN_KEY=^<your-admin-key^>
echo.
pause 