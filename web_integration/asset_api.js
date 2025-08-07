/**
 * Web API for Ordinals asset integration
 * Integrates with jobu.world and the Godot game launcher
 * Now includes SpriteViewer for extracting sprites from Ordinal collections
 */

class OrdinalsAssetAPI {
    constructor() {
        this.baseUrl = 'https://jobu.world/api';
        this.ordinalsBotUrl = 'https://ordinalsbot.ln.sulu.sh';
        this.testnetUrl = 'https://testnet.ordinalsbot.ln.sulu.sh';
        this.currentNetwork = 'testnet';
        this.l402Enabled = true;
        
        // Initialize SpriteViewer for sprite extraction
        this.spriteViewer = new SpriteViewer();
    }

    async getOwnedAssets() {
        try {
            const response = await fetch(`${this.baseUrl}/assets`);
            return await response.json();
        } catch (error) {
            console.error('[ASSET_API] Error fetching owned assets:', error);
            return [];
        }
    }

    async inscribeAsset(assetFile, assetName, assetType = 'image/png') {
        try {
            const base64Data = await this.fileToBase64(assetFile);
            const assetHash = await this.generateAssetHash(base64Data);
            
            const inscriptionData = {
                asset: base64Data,
                name: assetName,
                type: assetType,
                hash: assetHash
            };

            const response = await fetch(`${this.baseUrl}/inscribe`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify(inscriptionData)
            });

            return await response.json();
        } catch (error) {
            console.error('[ASSET_API] Error inscribing asset:', error);
            throw error;
        }
    }

    async createL402Payment() {
        try {
            const response = await fetch(`${this.ordinalsBotUrl}/api/v1/inscribe`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' }
            });

            if (response.status === 402) {
                const authHeader = response.headers.get('www-authenticate');
                return this.parseL402Header(authHeader);
            }

            return await response.json();
        } catch (error) {
            console.error('[ASSET_API] Error creating L402 payment:', error);
            throw error;
        }
    }

    fileToBase64(file) {
        return new Promise((resolve, reject) => {
            const reader = new FileReader();
            reader.onload = () => resolve(reader.result.split(',')[1]);
            reader.onerror = reject;
            reader.readAsDataURL(file);
        });
    }

    async generateAssetHash(data) {
        const encoder = new TextEncoder();
        const dataBuffer = encoder.encode(data);
        const hashBuffer = await crypto.subtle.digest('SHA-256', dataBuffer);
        const hashArray = Array.from(new Uint8Array(hashBuffer));
        return hashArray.map(b => b.toString(16).padStart(2, '0')).join('');
    }

    parseL402Header(header) {
        // Parse L402 authentication header
        const parts = header.split(',');
        const auth = {};
        
        parts.forEach(part => {
            const [key, value] = part.split('=');
            if (key && value) {
                auth[key.trim()] = value.trim().replace(/"/g, '');
            }
        });
        
        return auth;
    }

    async verifyAssetOwnership(inscriptionId) {
        try {
            const response = await fetch(`${this.baseUrl}/verify/${inscriptionId}`);
            return await response.json();
        } catch (error) {
            console.error('[ASSET_API] Error verifying asset ownership:', error);
            return null;
        }
    }

    setNetwork(network) {
        this.currentNetwork = network;
        console.log('[ASSET_API] Network set to:', network);
    }

    setL402Enabled(enabled) {
        this.l402Enabled = enabled;
        console.log('[ASSET_API] L402 payments:', enabled ? 'enabled' : 'disabled');
    }

    // NEW: Sprite extraction methods
    async extractSpriteFromInscription(inscriptionId) {
        try {
            console.log('[ASSET_API] Extracting sprite from inscription:', inscriptionId);
            const spriteData = await this.spriteViewer.extractSpriteFromInscription(inscriptionId);
            
            // Convert to game skin format
            const skinData = this.spriteViewer.convertSpriteToSkin(spriteData.id);
            
            // Store in local storage for persistence
            this.saveSpriteToStorage(spriteData);
            
            return skinData;
        } catch (error) {
            console.error('[ASSET_API] Error extracting sprite:', error);
            throw error;
        }
    }

    async extractSpritesFromCollection(inscriptionIds) {
        try {
            console.log('[ASSET_API] Extracting sprites from collection:', inscriptionIds);
            const sprites = await this.spriteViewer.extractSpritesFromCollection(inscriptionIds);
            
            // Convert all sprites to game skins
            const skins = sprites.map(sprite => this.spriteViewer.convertSpriteToSkin(sprite.id));
            
            // Store all sprites in local storage
            sprites.forEach(sprite => this.saveSpriteToStorage(sprite));
            
            return skins;
        } catch (error) {
            console.error('[ASSET_API] Error extracting sprites from collection:', error);
            throw error;
        }
    }

    saveSpriteToStorage(spriteData) {
        try {
            const storedSprites = JSON.parse(localStorage.getItem('extractedSprites') || '{}');
            storedSprites[spriteData.id] = spriteData;
            localStorage.setItem('extractedSprites', JSON.stringify(storedSprites));
            console.log('[ASSET_API] Saved sprite to storage:', spriteData.id);
        } catch (error) {
            console.error('[ASSET_API] Error saving sprite to storage:', error);
        }
    }

    getStoredSprites() {
        try {
            const storedSprites = JSON.parse(localStorage.getItem('extractedSprites') || '{}');
            return Object.values(storedSprites);
        } catch (error) {
            console.error('[ASSET_API] Error getting stored sprites:', error);
            return [];
        }
    }

    exportSpriteForGame(spriteId) {
        return this.spriteViewer.exportSpriteData(spriteId);
    }

    getSpriteMetadata(spriteId) {
        return this.spriteViewer.getSpriteMetadata(spriteId);
    }

    clearExtractedSprites() {
        this.spriteViewer.clearSprites();
        localStorage.removeItem('extractedSprites');
        console.log('[ASSET_API] Cleared all extracted sprites');
    }
}

/**
 * Web UI for displaying assets on jobu.world
 * Now includes sprite extraction functionality
 */
class AssetDisplayUI {
    constructor(containerId) {
        this.container = document.getElementById(containerId);
        this.assetAPI = new OrdinalsAssetAPI();
        this.currentSprites = [];
        this.isExtracting = false;
    }

    async init() {
        await this.loadAssets();
        this.setupEventListeners();
        this.renderSpriteExtractionUI();
    }

    async loadAssets() {
        try {
            const assets = await this.assetAPI.getOwnedAssets();
            const storedSprites = this.assetAPI.getStoredSprites();
            
            this.renderAssets([...assets, ...storedSprites]);
        } catch (error) {
            console.error('[ASSET_DISPLAY] Error loading assets:', error);
            this.showError('Failed to load assets');
        }
    }

    renderAssets(assetsData) {
        if (!assetsData || assetsData.length === 0) {
            this.container.innerHTML = `
                <div class="no-assets">
                    <h3>No assets found</h3>
                    <p>Upload an asset or extract sprites from Ordinal collections to get started.</p>
                </div>
            `;
            return;
        }

        this.renderAssetCards(assetsData);
    }

    renderAssetCards(assets) {
        const cardsHtml = assets.map(asset => this.createAssetCard(asset)).join('');
        this.container.innerHTML = `
            <div class="assets-grid">
                ${cardsHtml}
            </div>
        `;
    }

    createAssetCard(asset) {
        const isSprite = asset.type === 'sprite' || asset.spriteData;
        const assetType = isSprite ? 'Sprite' : 'Asset';
        const assetName = asset.name || asset.id || 'Unknown Asset';
        
        return `
            <div class="asset-card ${isSprite ? 'sprite-card' : ''}" data-asset-id="${asset.id}">
                <div class="asset-preview">
                    ${isSprite ? this.createSpritePreview(asset) : this.createAssetPreview(asset)}
                </div>
                <div class="asset-info">
                    <h4>${assetName}</h4>
                    <p class="asset-type">${assetType}</p>
                    ${asset.inscription_id ? `<p class="inscription-id">${asset.inscription_id}</p>` : ''}
                    ${isSprite ? `<p class="sprite-dimensions">${asset.width || 32}x${asset.height || 32}</p>` : ''}
                </div>
                <div class="asset-actions">
                    ${isSprite ? `
                        <button onclick="assetDisplay.exportSpriteForGame('${asset.id}')" class="btn-export">
                            Export for Game
                        </button>
                    ` : ''}
                    <button onclick="assetDisplay.viewOnExplorer('${asset.inscription_id || asset.id}')" class="btn-view">
                        View on Explorer
                    </button>
                </div>
            </div>
        `;
    }

    createSpritePreview(asset) {
        if (asset.spriteImage) {
            return `<img src="data:image/png;base64,${asset.spriteImage}" alt="Sprite" class="sprite-preview">`;
        }
        return `<div class="sprite-placeholder">Sprite Data</div>`;
    }

    createAssetPreview(asset) {
        if (asset.preview_url) {
            return `<img src="${asset.preview_url}" alt="Asset" class="asset-preview">`;
        }
        return `<div class="asset-placeholder">Asset</div>`;
    }

    renderSpriteExtractionUI() {
        const extractionHtml = `
            <div class="sprite-extraction-section">
                <h3>Extract Sprites from Ordinal Collections</h3>
                <div class="extraction-controls">
                    <div class="input-group">
                        <input type="text" id="singleInscriptionId" placeholder="Enter single inscription ID">
                        <button onclick="assetDisplay.extractSingleSprite()" class="btn-extract">
                            Extract Sprite
                        </button>
                    </div>
                    <div class="input-group">
                        <textarea id="collectionInscriptionIds" placeholder="Enter inscription IDs (one per line)"></textarea>
                        <button onclick="assetDisplay.extractCollectionSprites()" class="btn-extract">
                            Extract Collection
                        </button>
                    </div>
                </div>
                <div id="extractionStatus" class="extraction-status"></div>
            </div>
        `;
        
        this.container.insertAdjacentHTML('beforeend', extractionHtml);
    }

    async extractSingleSprite() {
        const inscriptionId = document.getElementById('singleInscriptionId').value.trim();
        if (!inscriptionId) {
            this.showError('Please enter an inscription ID');
            return;
        }

        this.setExtractionStatus('Extracting sprite...', 'loading');
        this.isExtracting = true;

        try {
            const skinData = await this.assetAPI.extractSpriteFromInscription(inscriptionId);
            this.currentSprites.push(skinData);
            this.setExtractionStatus(`Successfully extracted sprite: ${skinData.name}`, 'success');
            await this.loadAssets(); // Refresh the display
        } catch (error) {
            this.setExtractionStatus(`Failed to extract sprite: ${error.message}`, 'error');
        } finally {
            this.isExtracting = false;
        }
    }

    async extractCollectionSprites() {
        const inscriptionIdsText = document.getElementById('collectionInscriptionIds').value.trim();
        if (!inscriptionIdsText) {
            this.showError('Please enter inscription IDs');
            return;
        }

        const inscriptionIds = inscriptionIdsText.split('\n').map(id => id.trim()).filter(id => id);
        if (inscriptionIds.length === 0) {
            this.showError('No valid inscription IDs found');
            return;
        }

        this.setExtractionStatus(`Extracting ${inscriptionIds.length} sprites...`, 'loading');
        this.isExtracting = true;

        try {
            const skins = await this.assetAPI.extractSpritesFromCollection(inscriptionIds);
            this.currentSprites.push(...skins);
            this.setExtractionStatus(`Successfully extracted ${skins.length} sprites`, 'success');
            await this.loadAssets(); // Refresh the display
        } catch (error) {
            this.setExtractionStatus(`Failed to extract sprites: ${error.message}`, 'error');
        } finally {
            this.isExtracting = false;
        }
    }

    setExtractionStatus(message, type) {
        const statusElement = document.getElementById('extractionStatus');
        statusElement.innerHTML = `<div class="status-${type}">${message}</div>`;
    }

    exportSpriteForGame(spriteId) {
        const spriteData = this.assetAPI.exportSpriteForGame(spriteId);
        if (spriteData) {
            // Create download link
            const blob = this.base64ToBlob(spriteData, 'image/png');
            const url = URL.createObjectURL(blob);
            const a = document.createElement('a');
            a.href = url;
            a.download = `sprite_${spriteId}.png`;
            a.click();
            URL.revokeObjectURL(url);
            
            this.showSuccess(`Sprite ${spriteId} exported for game use`);
        } else {
            this.showError(`Failed to export sprite ${spriteId}`);
        }
    }

    base64ToBlob(base64, mimeType) {
        const byteCharacters = atob(base64);
        const byteNumbers = new Array(byteCharacters.length);
        for (let i = 0; i < byteCharacters.length; i++) {
            byteNumbers[i] = byteCharacters.charCodeAt(i);
        }
        const byteArray = new Uint8Array(byteNumbers);
        return new Blob([byteArray], { type: mimeType });
    }

    async uploadAsset() {
        const fileInput = document.createElement('input');
        fileInput.type = 'file';
        fileInput.accept = 'image/*';
        
        fileInput.onchange = async (event) => {
            const file = event.target.files[0];
            if (file) {
                try {
                    const result = await this.assetAPI.inscribeAsset(file, file.name);
                    this.showSuccess('Asset inscribed successfully');
                    await this.loadAssets();
                } catch (error) {
                    this.showError('Failed to inscribe asset: ' + error.message);
                }
            }
        };
        
        fileInput.click();
    }

    async verifyAsset(assetId) {
        try {
            const result = await this.assetAPI.verifyAssetOwnership(assetId);
            if (result.verified) {
                this.showSuccess('Asset ownership verified');
            } else {
                this.showError('Asset ownership verification failed');
            }
        } catch (error) {
            this.showError('Verification error: ' + error.message);
        }
    }

    viewOnExplorer(inscriptionId) {
        if (inscriptionId) {
            window.open(`https://ordinals.com/inscription/${inscriptionId}`, '_blank');
        }
    }

    showSuccess(message) {
        console.log('[ASSET_DISPLAY] Success:', message);
        // You can implement a toast notification here
    }

    showError(message) {
        console.error('[ASSET_DISPLAY] Error:', message);
        // You can implement a toast notification here
    }

    setupEventListeners() {
        // Add any additional event listeners here
    }
}

let assetDisplay;
document.addEventListener('DOMContentLoaded', () => {
    assetDisplay = new AssetDisplayUI('asset-container');
});

window.OrdinalsAssetAPI = OrdinalsAssetAPI;
window.AssetDisplayUI = AssetDisplayUI; 