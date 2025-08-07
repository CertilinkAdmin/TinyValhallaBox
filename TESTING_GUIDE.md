# 🎮 Complete Testing Guide

This guide will walk you through testing all game implementations and the Lightning payment system.

## 🚀 Quick Start Testing

### Step 1: Environment Setup

1. **Install Docker Desktop**
   - Download from: https://www.docker.com/products/docker-desktop/
   - Install and restart your computer

2. **Start Lightning Services**
   ```bash
   cd "D:\BTC Hackathon"
   docker-compose up -d
   ```

3. **Configure Environment**
   - Create `.env` file in project root:
   ```env
   LNBITS_URL=http://localhost:8888
   LNBITS_ADMIN_KEY=your-admin-key-from-lnbits
   ```

4. **Get LNbits Admin Key**
   - Open http://localhost:8888 in browser
   - Create wallet and copy admin key
   - Update `.env` file with your key

### Step 2: Test Lightning Setup

Run the Lightning setup test:
```bash
# If you have Godot installed
godot --headless --script test_lightning_setup.gd
```

### Step 3: Test Individual Components

#### Test 1: Payment Gateway
```bash
godot --headless --script test_payment_gateway.gd
```

#### Test 2: Mario Module
```bash
godot --headless --script test_mario_module.gd
```

#### Test 3: Zelda Module
```bash
godot --headless --script test_zelda_module.gd
```

#### Test 4: Paperboy Module
```bash
godot --headless --script test_paperboy_module.gd
```

#### Test 5: Contra Module
```bash
godot --headless --script test_contra_module.gd
```

#### Test 6: Tekken Module
```bash
godot --headless --script test_tekken_module.gd
```

#### Test 7: Launcher UI
```bash
godot --headless --script test_launcher_ui.gd
```

### Step 4: Test Enhanced Payment System (Task 11)

```bash
godot --headless --script test_task_11_payment_enhancements.gd
```

## 🎯 Manual Testing (With Godot Editor)

### Option 1: Full Game Testing

1. **Open Godot 4.3**
2. **Open project.godot**
3. **Press F5 to run**
4. **Test each game module:**

#### Mario Testing
- Navigate to Mario in launcher
- Click "Play Mario" (100 sats)
- Scan QR code with Lightning wallet
- Verify payment completion
- Test jumping (Space), movement (A/D)

#### Zelda Testing
- Navigate to Zelda in launcher
- Click "Play Zelda" (100 sats)
- Complete payment
- Test movement (WASD), attack (Space)

#### Paperboy Testing
- Navigate to Paperboy in launcher
- Click "Play Paperboy" (100 sats)
- Complete payment
- Test delivery mechanics

#### Contra Testing
- Navigate to Contra in launcher
- Click "Play Contra" (100 sats)
- Complete payment
- Test shooting mechanics

#### Tekken Testing
- Navigate to Tekken in launcher
- Click "Play Tekken" (100 sats)
- Complete payment
- Test fighting mechanics

### Option 2: Individual Module Testing

You can test each module individually by running their main scenes:

1. **Mario**: `res://modules/mario/Main.tscn`
2. **Zelda**: `res://modules/zelda/Main.tscn`
3. **Paperboy**: `res://modules/paperboy/Main.tscn`
4. **Contra**: `res://modules/contra/Main.tscn`
5. **Tekken**: `res://modules/tekken/Main.tscn`

## 🔧 Troubleshooting

### Docker Issues
```bash
# Check Docker status
docker --version
docker-compose --version

# Restart services
docker-compose down
docker-compose up -d

# Check service logs
docker-compose logs -f lnbits
```

### Lightning Payment Issues
```bash
# Generate Bitcoin blocks (for development)
docker-compose exec bitcoind bitcoin-cli -regtest generatetoaddress 101 $(docker-compose exec bitcoind bitcoin-cli -regtest getnewaddress)

# Check LND status
docker-compose exec lnd lnd getinfo
```

### Godot Issues
- Make sure you're using Godot 4.3
- Check that all scripts are in the correct locations
- Verify project.godot is properly configured

## 📊 Expected Test Results

### Payment System Tests
- ✅ Invoice creation successful
- ✅ QR code generation working
- ✅ Payment callback handling
- ✅ Receipt generation with blockchain proof
- ✅ Error handling and retry mechanisms
- ✅ Payment analytics tracking

### Game Module Tests
- ✅ Mario: Jumping, movement, collision detection
- ✅ Zelda: Movement, combat, exploration
- ✅ Paperboy: Delivery mechanics, obstacle avoidance
- ✅ Contra: Shooting, enemy AI, scrolling
- ✅ Tekken: Fighting mechanics, character selection

### Integration Tests
- ✅ Launcher UI displays all games
- ✅ Payment flow works for each game
- ✅ Game transitions after payment
- ✅ Error handling for failed payments
- ✅ Analytics tracking across all games

## 🎮 Game Controls Reference

### Mario
- **Movement**: A (left), D (right)
- **Jump**: Space

### Zelda
- **Movement**: W (up), A (left), S (down), D (right)
- **Attack**: Space

### Paperboy
- **Movement**: WASD
- **Throw**: Space

### Contra
- **Movement**: WASD
- **Shoot**: Space
- **Jump**: Shift

### Tekken
- **Movement**: WASD
- **Punch**: Space
- **Kick**: Shift

## 🏆 Success Criteria

Your setup is working correctly when:

1. ✅ Docker services are running (Bitcoin Core, LND, LNbits, PostgreSQL)
2. ✅ Environment variables are configured
3. ✅ Lightning payments work for all games
4. ✅ All game modules load and play correctly
5. ✅ Payment analytics and receipts are generated
6. ✅ Error handling works for failed payments

## 🚨 Common Issues & Solutions

### Issue: "Docker not found"
**Solution**: Install Docker Desktop and restart computer

### Issue: "LNbits connection failed"
**Solution**: 
1. Check Docker is running
2. Run `docker-compose up -d`
3. Wait 2-3 minutes for services to start
4. Check http://localhost:8888

### Issue: "Payment timeout"
**Solution**:
1. Generate Bitcoin blocks: `docker-compose exec bitcoind bitcoin-cli -regtest generatetoaddress 101 $(docker-compose exec bitcoind bitcoin-cli -regtest getnewaddress)`
2. Check LND is healthy: `docker-compose exec lnd lnd getinfo`

### Issue: "Game module not loading"
**Solution**:
1. Check module files exist in `/modules/`
2. Verify Main.tscn files are present
3. Check for script errors in Godot console

## 🎯 Next Steps

Once testing is complete:

1. **Task 12**: Implement Ordinals inscription system
2. **Task 13**: Create comprehensive testing suite
3. **Task 14**: Set up CI/CD pipeline
4. **Task 15**: Production deployment documentation

Happy testing! 🎮⚡ 