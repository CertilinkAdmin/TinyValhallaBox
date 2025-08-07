# Multi-Retro Engine: Bitcoin Lightning-Powered Game Launcher

A desktop multi-game launcher (Windows + Linux) built on Godot 4.3 that loads five classic-inspired game modules with Bitcoin Lightning micro-payments.

## 🎮 Game Modules

- **Zelda** - Top-down action-RPG
- **Mario** - Side-scroll platformer  
- **Paperboy** - Isometric delivery runner
- **Contra** - Run-and-gun shooter
- **Tekken** - 2½-D fighter (via Castagne plugin)

## ⚡ Lightning Payment Integration

- Real BTC "pay-to-play" with on-chain/Lightning receipts
- Self-hosted LNbits stack (REST + WebSocket callbacks)
- Comprehensive error handling and payment analytics
- Receipt generation with blockchain proof

## 🚀 Quick Start

### Prerequisites

**Essential:**
- [Docker Desktop](https://www.docker.com/products/docker-desktop/)
- [Git](https://git-scm.com/)

**Optional (for development):**
- [Godot 4.3](https://godotengine.org/download) - Only needed for editing/building

### Setup

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd BTC-Hackathon
   ```

2. **Start the Lightning development environment**
   ```bash
   docker-compose up -d
   ```

3. **Wait for services to be ready**
   - Bitcoin Core: http://localhost:8332
   - LND: http://localhost:8080  
   - LNbits: http://localhost:8888

4. **Configure environment variables**
   Create a `.env` file in the project root:
   ```env
   LNBITS_URL=http://localhost:8888
   LNBITS_ADMIN_KEY=your-admin-key-from-lnbits
   ```

5. **Access LNbits and get your admin key**
   - Open http://localhost:8888 in your browser
   - Create a wallet if needed
   - Copy the admin key for your `.env` file

## 🏗️ Development

### Project Structure
```
/multi-retro-engine
├── /scripts/bitcoin/          # Lightning integration
│   ├── lnbits_client.gd       # REST & WebSocket wrapper
│   ├── payment_gateway.gd     # Payment processing
│   ├── payment_analytics.gd   # Payment tracking
│   ├── receipt_system.gd      # Receipt generation
│   └── error_handler.gd       # Error handling
├── /modules/                  # Game modules
│   ├── zelda/
│   ├── mario/
│   ├── paperboy/
│   ├── contra/
│   └── tekken/
├── /scenes/                   # UI scenes
├── docker-compose.yml         # LNbits + Postgres + LND
└── project.godot             # Godot project file
```

### Running the Project

**Option 1: With Godot Editor**
```bash
# Open project.godot in Godot 4.3
# Press F5 to run
```

**Option 2: Headless (for testing)**
```bash
# If you have Godot installed
godot --headless --script test_task_11_payment_enhancements.gd
```

### Testing

The project includes comprehensive test suites:
- `test_task_11_payment_enhancements.gd` - Payment system tests
- `test_*_module.gd` - Individual game module tests
- `test_payment_gateway.gd` - Payment gateway tests

## 🔧 Development Environment

### Docker Services

- **Bitcoin Core (Regtest)** - Port 8332
- **LND (Lightning Network Daemon)** - Port 8080
- **LNbits** - Port 8888  
- **PostgreSQL** - Port 5432

### Environment Variables

Required for Lightning integration:
```env
LNBITS_URL=http://localhost:8888
LNBITS_ADMIN_KEY=your-admin-key-from-lnbits
```

## 📊 Current Status

### ✅ Completed Tasks
- [x] Task 1: Set up Godot 4.3 project structure
- [x] Task 2: Implement LNbits client with REST API integration
- [x] Task 3: Create basic launcher UI with game selection grid
- [x] Task 4: Build payment gateway with QR code generation
- [x] Task 5: Set up Docker Compose for local LNbits development environment
- [x] Task 6: Implement Mario module - side-scrolling platformer
- [x] Task 7: Implement Zelda module - top-down action-RPG
- [x] Task 8: Implement Paperboy module - isometric delivery runner
- [x] Task 9: Implement Contra module - run-and-gun shooter
- [x] Task 10: Implement Tekken module - 2½-D fighter with Castagne plugin
- [x] Task 11: Complete Lightning payment flow with error handling

### 🔄 Pending Tasks
- [ ] Task 12: Implement Ordinals inscription system for game assets
- [ ] Task 13: Create comprehensive testing suite with pytest-godot
- [ ] Task 14: Set up GitHub Actions CI/CD pipeline
- [ ] Task 15: Create production deployment documentation

## 🛠️ Troubleshooting

### Services won't start
```bash
# Check Docker Desktop is running
docker --version

# Check service status
docker-compose ps

# View logs
docker-compose logs -f lnbits
```

### LNbits connection issues
```bash
# Verify LND is healthy
docker-compose exec lnd lnd getinfo

# Restart services
docker-compose restart
```

### Bitcoin Core issues
```bash
# Generate blocks for development
docker-compose exec bitcoind bitcoin-cli -regtest generatetoaddress 101 $(docker-compose exec bitcoind bitcoin-cli -regtest getnewaddress)
```

## 🧹 Cleanup

To stop and remove all containers and volumes:
```bash
docker-compose down -v
```

## 📝 License

This project is part of the BTC Hackathon. See individual component licenses:
- Godot Engine: MIT
- Castagne Plugin: MPL-2.0
- LNbits: MIT 