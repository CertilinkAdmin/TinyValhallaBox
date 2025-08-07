# BTC Hackathon - LNbits Development Environment

This directory contains the Docker Compose configuration for the local LNbits development environment used in the BTC Hackathon multi-retro game launcher.

## Quick Start

1. **Prerequisites**
   - Docker Desktop installed
   - Docker Compose installed

2. **Start the environment**
   ```bash
   docker-compose up -d
   ```

3. **Wait for services to be ready**
   - Bitcoin Core: http://localhost:8332
   - LND: http://localhost:8080  
   - LNbits: http://localhost:8888

4. **Access LNbits**
   - Open http://localhost:8888 in your browser
   - Create a wallet if needed
   - Copy the admin key for your Godot project

## Services

### Bitcoin Core (Regtest)
- **Port**: 8332
- **Purpose**: Provides the Bitcoin blockchain for Lightning Network
- **Network**: Regtest (development)

### LND (Lightning Network Daemon)
- **Port**: 8080 (REST API), 10009 (gRPC), 9735 (P2P)
- **Purpose**: Lightning Network node for payment processing
- **Backend**: Bitcoin Core

### LNbits
- **Port**: 8888
- **Purpose**: Lightning payment management and API
- **Backend**: LND
- **Database**: PostgreSQL

### PostgreSQL
- **Port**: 5432
- **Purpose**: Database for LNbits payment tracking

## Environment Variables

Create a `.env` file in your Godot project root:

```env
LNBITS_URL=http://localhost:8888
LNBITS_ADMIN_KEY=your-admin-key-from-lnbits
```

## Testing the Setup

1. **Check service health**
   ```bash
   docker-compose ps
   ```

2. **View logs**
   ```bash
   docker-compose logs -f lnbits
   docker-compose logs -f lnd
   ```

3. **Test LNbits API**
   ```bash
   curl http://localhost:8888/api/v1/health
   ```

## Development Workflow

1. Start the Docker environment
2. Configure environment variables in your Godot project
3. Test the LNbitsClient.gd implementation
4. Develop and test payment flows
5. Stop services when done: `docker-compose down`

## Troubleshooting

### Services won't start
- Check Docker Desktop is running
- Ensure ports 8332, 8080, 8888 are available
- Check logs: `docker-compose logs`

### LNbits connection issues
- Verify LND is healthy: `docker-compose exec lnd lnd getinfo`
- Check certificates in `./lnd/` directory
- Restart services: `docker-compose restart`

### Bitcoin Core issues
- Generate blocks: `docker-compose exec bitcoind bitcoin-cli -regtest generatetoaddress 101 $(docker-compose exec bitcoind bitcoin-cli -regtest getnewaddress)`

## Cleanup

To stop and remove all containers and volumes:
```bash
docker-compose down -v
```

This will remove all data. For development, this is usually fine as we're using regtest. 