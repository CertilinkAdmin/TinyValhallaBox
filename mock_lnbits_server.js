const express = require('express');
const cors = require('cors');
const crypto = require('crypto');

const app = express();
const PORT = 8888;

// Middleware
app.use(cors());
app.use(express.json());

// Mock data storage
const invoices = new Map();
const payments = new Map();

// Generate mock admin key
const ADMIN_KEY = 'mock-admin-key-12345';

// Helper function to generate mock payment requests
function generateMockPaymentRequest(amount, memo) {
    const paymentHash = crypto.randomBytes(32).toString('hex');
    const paymentRequest = `lnbc${amount}1p${crypto.randomBytes(20).toString('hex')}...`;
    
    return {
        payment_hash: paymentHash,
        payment_request: paymentRequest,
        checking_id: crypto.randomBytes(16).toString('hex'),
        amount: amount,
        memo: memo,
        time: Math.floor(Date.now() / 1000),
        expires: Math.floor(Date.now() / 1000) + 3600, // 1 hour
        settled: false
    };
}

// Health check endpoint
app.get('/api/v1/health', (req, res) => {
    res.json({
        status: 'OK',
        message: 'Mock LNbits server running',
        version: '0.1.0'
    });
});

// Create invoice endpoint
app.post('/api/v1/payments', (req, res) => {
    const { amount, memo, unit = 'sat' } = req.body;
    
    if (!amount || !memo) {
        return res.status(400).json({
            error: 'Missing required fields: amount, memo'
        });
    }
    
    const invoice = generateMockPaymentRequest(amount, memo);
    invoices.set(invoice.checking_id, invoice);
    
    console.log(`[MOCK] Created invoice: ${invoice.checking_id} for ${amount} sats`);
    
    res.json(invoice);
});

// Get invoice status
app.get('/api/v1/payments/:checking_id', (req, res) => {
    const { checking_id } = req.params;
    const invoice = invoices.get(checking_id);
    
    if (!invoice) {
        return res.status(404).json({
            error: 'Invoice not found'
        });
    }
    
    res.json(invoice);
});

// Mock payment settlement (for testing)
app.post('/api/v1/payments/:checking_id/settle', (req, res) => {
    const { checking_id } = req.params;
    const invoice = invoices.get(checking_id);
    
    if (!invoice) {
        return res.status(404).json({
            error: 'Invoice not found'
        });
    }
    
    invoice.settled = true;
    invoice.settled_at = Math.floor(Date.now() / 1000);
    
    console.log(`[MOCK] Settled payment: ${checking_id}`);
    
    res.json({
        success: true,
        message: 'Payment settled',
        payment_hash: invoice.payment_hash
    });
});

// WebSocket simulation endpoint (for compatibility)
app.get('/api/v1/ws', (req, res) => {
    res.json({
        message: 'WebSocket endpoint (mock)',
        note: 'Use polling for payment status in development'
    });
});

// Admin endpoints
app.get('/api/v1/wallet', (req, res) => {
    res.json({
        id: 'mock-wallet-id',
        name: 'BTC Hackathon Wallet',
        balance: 1000000, // 1M sats
        currency: 'sat'
    });
});

// Start server
app.listen(PORT, () => {
    console.log(`🚀 Mock LNbits server running on http://localhost:${PORT}`);
    console.log(`📋 Available endpoints:`);
    console.log(`   GET  /api/v1/health`);
    console.log(`   POST /api/v1/payments`);
    console.log(`   GET  /api/v1/payments/:checking_id`);
    console.log(`   POST /api/v1/payments/:checking_id/settle (for testing)`);
    console.log(`   GET  /api/v1/wallet`);
    console.log(``);
    console.log(`🔑 Admin Key: ${ADMIN_KEY}`);
    console.log(`💡 For testing payments, use the settle endpoint`);
    console.log(`🌐 Open http://localhost:${PORT}/api/v1/health to test`);
});

// Graceful shutdown
process.on('SIGINT', () => {
    console.log('\n🛑 Shutting down mock LNbits server...');
    process.exit(0);
}); 