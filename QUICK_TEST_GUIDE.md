# 🎮 Quick Testing Guide

## Prerequisites
1. Install Docker Desktop: https://www.docker.com/products/docker-desktop/
2. Install Git: https://git-scm.com/

## Step 1: Start Lightning Environment
```bash
cd "D:\BTC Hackathon"
docker-compose up -d
```

## Step 2: Configure Environment
Create `.env` file in project root:
```env
LNBITS_URL=http://localhost:8888
LNBITS_ADMIN_KEY=your-admin-key-from-lnbits
```

## Step 3: Get LNbits Admin Key
1. Open http://localhost:8888 in browser
2. Create wallet and copy admin key
3. Update `.env` file with your key

## Step 4: Test Lightning Setup
```bash
godot --headless --script test_lightning_setup.gd
```

## Step 5: Test All Components
```bash
# Payment system
godot --headless --script test_payment_gateway.gd

# Game modules
godot --headless --script test_mario_module.gd
godot --headless --script test_zelda_module.gd
godot --headless --script test_paperboy_module.gd
godot --headless --script test_contra_module.gd
godot --headless --script test_tekken_module.gd

# Enhanced payment system
godot --headless --script test_task_11_payment_enhancements.gd
```

## Step 6: Manual Testing (With Godot Editor)
1. Open project.godot in Godot 4.3
2. Press F5 to run
3. Test each game with Lightning payments

## Game Controls
- **Mario**: A/D (move), Space (jump)
- **Zelda**: WASD (move), Space (attack)
- **Paperboy**: WASD (move), Space (throw)
- **Contra**: WASD (move), Space (shoot), Shift (jump)
- **Tekken**: WASD (move), Space (punch), Shift (kick)

## Troubleshooting
- **Docker issues**: Restart Docker Desktop
- **Payment timeout**: Generate Bitcoin blocks
- **Game not loading**: Check module files exist 