#!/bin/bash

# BTC Hackathon - LNbits Development Environment Setup
# This script sets up the local LNbits environment for development

set -e

echo "🚀 Setting up BTC Hackathon LNbits Development Environment..."

# Check if Docker and Docker Compose are installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first."
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose is not installed. Please install Docker Compose first."
    exit 1
fi

# Create necessary directories
echo "📁 Creating directories..."
mkdir -p lnd
mkdir -p .env

# Create .env file for environment variables
echo "🔧 Creating environment configuration..."
cat > .env << EOF
# LNbits Configuration
LNBITS_URL=http://localhost:8888
LNBITS_ADMIN_KEY=your-admin-key-here

# Bitcoin Configuration (for development)
BITCOIN_RPC_HOST=localhost
BITCOIN_RPC_PORT=8332
BITCOIN_RPC_USER=bitcoin
BITCOIN_RPC_PASS=bitcoin

# Development Settings
ENVIRONMENT=development
DEBUG=true
EOF

echo "✅ Environment file created: .env"

# Start the Docker services
echo "🐳 Starting Docker services..."
docker-compose up -d

# Wait for services to be healthy
echo "⏳ Waiting for services to be ready..."
echo "This may take a few minutes on first run..."

# Wait for Bitcoin Core
echo "⏳ Waiting for Bitcoin Core..."
until docker-compose exec bitcoind bitcoin-cli -regtest -rpcuser=bitcoin -rpcpassword=bitcoin getblockchaininfo &> /dev/null; do
    echo "   Bitcoin Core starting..."
    sleep 10
done
echo "✅ Bitcoin Core is ready"

# Generate some blocks for regtest
echo "⛏️  Generating initial blocks..."
docker-compose exec bitcoind bitcoin-cli -regtest -rpcuser=bitcoin -rpcpassword=bitcoin generatetoaddress 101 $(docker-compose exec bitcoind bitcoin-cli -regtest -rpcuser=bitcoin -rpcpassword=bitcoin getnewaddress)
echo "✅ Generated 101 blocks"

# Wait for LND
echo "⏳ Waiting for LND..."
until docker-compose exec lnd lnd --network=regtest --no-macaroons getinfo &> /dev/null; do
    echo "   LND starting..."
    sleep 10
done
echo "✅ LND is ready"

# Copy LND certificates
echo "🔐 Copying LND certificates..."
docker-compose exec lnd cat /data/tls.cert > lnd/tls.cert
docker-compose exec lnd cat /data/admin.macaroon > lnd/admin.macaroon
echo "✅ LND certificates copied"

# Wait for LNbits
echo "⏳ Waiting for LNbits..."
until curl -f http://localhost:8888/api/v1/health &> /dev/null; do
    echo "   LNbits starting..."
    sleep 10
done
echo "✅ LNbits is ready"

# Get admin key from LNbits
echo "🔑 Getting admin key from LNbits..."
ADMIN_KEY=$(curl -s http://localhost:8888/api/v1/wallet | jq -r '.admin_key // empty')
if [ -n "$ADMIN_KEY" ]; then
    echo "✅ Admin key retrieved: $ADMIN_KEY"
    # Update .env file with the actual admin key
    sed -i "s/your-admin-key-here/$ADMIN_KEY/" .env
    echo "✅ Updated .env file with admin key"
else
    echo "⚠️  Could not retrieve admin key automatically"
    echo "   Please check http://localhost:8888 and copy the admin key manually"
fi

echo ""
echo "🎉 Setup complete!"
echo ""
echo "📋 Services Status:"
echo "   Bitcoin Core: http://localhost:8332"
echo "   LND: http://localhost:8080"
echo "   LNbits: http://localhost:8888"
echo ""
echo "🔑 Next steps:"
echo "   1. Visit http://localhost:8888 to access LNbits"
echo "   2. Create a wallet if needed"
echo "   3. Copy the admin key to your .env file"
echo "   4. Test the LNbits client in your Godot project"
echo ""
echo "🛠️  Useful commands:"
echo "   docker-compose logs -f lnbits    # View LNbits logs"
echo "   docker-compose logs -f lnd        # View LND logs"
echo "   docker-compose down              # Stop all services"
echo "   docker-compose up -d             # Start all services"
echo ""
echo "💡 For development, set these environment variables in your Godot project:"
echo "   LNBITS_URL=http://localhost:8888"
echo "   LNBITS_ADMIN_KEY=<your-admin-key>" 