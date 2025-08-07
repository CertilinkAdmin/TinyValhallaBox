/**
 * Sprite Viewer for Ordinal collections
 * Implements OOAPI bridge to extract sprites for game skins
 * Based on tinyapi_index.html functionality
 */

class SpriteViewer {
    constructor() {
        this.ooapiId = '3bbeb3898b9c0223d03e6f4fc0227c4308d7eda20a81fb899f2e5d4caf44d358i0';
        this.ordinalsBaseUrl = 'https://ordinals.com/content/';
        this.extractedSprites = new Map();
        this.currentCollection = '';
        this.bridgeClient = null;
        this.iframe = null;
    }

    /**
     * Extract sprite from a specific Ordinal inscription
     * @param {string} inscriptionId - The Ordinal inscription ID
     * @returns {Promise<Object>} - Sprite data object
     */
    async extractSpriteFromInscription(inscriptionId) {
        console.log('[SPRITE_VIEWER] Extracting sprite from inscription:', inscriptionId);
        
        try {
            // Create hidden iframe for the inscription
            this.iframe = this.createHiddenIframe(inscriptionId);
            document.body.appendChild(this.iframe);

            // Load OOAPI bridge
            await this.loadOOAPIBridge();

            // Wait for iframe and bridge to load
            await Promise.all([
                this.waitForIframeLoad(),
                this.waitForBridgeLoad()
            ]);

            // Create bridge client
            this.bridgeClient = new window.ooAPI.OOAPIBridgeClient(this.iframe);

            // Extract sprite data
            const spriteData = await this.extractSpriteData();
            
            // Clean up
            this.cleanup();
            
            return spriteData;
        } catch (error) {
            console.error('[SPRITE_VIEWER] Error extracting sprite:', error);
            this.cleanup();
            throw error;
        }
    }

    /**
     * Extract sprites from a collection of inscriptions
     * @param {Array<string>} inscriptionIds - Array of Ordinal inscription IDs
     * @returns {Promise<Array>} - Array of sprite data objects
     */
    async extractSpritesFromCollection(inscriptionIds) {
        console.log('[SPRITE_VIEWER] Extracting sprites from collection with', inscriptionIds.length, 'inscriptions');
        
        this.currentCollection = 'collection_' + Date.now();
        const sprites = [];

        for (const inscriptionId of inscriptionIds) {
            try {
                const spriteData = await this.extractSpriteFromInscription(inscriptionId);
                sprites.push(spriteData);
                this.extractedSprites.set(spriteData.id, spriteData);
            } catch (error) {
                console.error('[SPRITE_VIEWER] Failed to extract sprite from', inscriptionId, error);
            }
        }

        return sprites;
    }

    /**
     * Create hidden iframe for Ordinal content
     * @param {string} inscriptionId - The Ordinal inscription ID
     * @returns {HTMLIFrameElement} - The created iframe
     */
    createHiddenIframe(inscriptionId) {
        const iframe = document.createElement('iframe');
        iframe.id = 'ordinalViewer';
        iframe.src = `${this.ordinalsBaseUrl}${inscriptionId}`;
        iframe.className = 'hidden-iframe';
        iframe.allow = 'accelerometer; gyroscope; fullscreen';
        iframe.style.cssText = `
            position: absolute;
            width: 1px;
            height: 1px;
            opacity: 0;
            pointer-events: none;
            border: none;
        `;
        return iframe;
    }

    /**
     * Load OOAPI bridge script
     * @returns {Promise} - Promise that resolves when bridge is loaded
     */
    loadOOAPIBridge() {
        return new Promise((resolve, reject) => {
            const script = document.createElement('script');
            script.type = 'module';
            script.src = `${this.ordinalsBaseUrl}${this.ooapiId}`;
            
            script.onload = () => {
                console.log('[SPRITE_VIEWER] OOAPI bridge loaded');
                resolve();
            };
            
            script.onerror = () => {
                reject(new Error('Failed to load OOAPI bridge'));
            };
            
            document.head.appendChild(script);
        });
    }

    /**
     * Wait for iframe to load
     * @returns {Promise} - Promise that resolves when iframe is loaded
     */
    waitForIframeLoad() {
        return new Promise((resolve) => {
            if (this.iframe.contentDocument && this.iframe.contentDocument.readyState === 'complete') {
                resolve();
            } else {
                this.iframe.onload = resolve;
            }
        });
    }

    /**
     * Wait for bridge to be available
     * @returns {Promise} - Promise that resolves when bridge is ready
     */
    waitForBridgeLoad() {
        return new Promise((resolve) => {
            const checkBridge = () => {
                if (window.ooAPI) {
                    resolve();
                } else {
                    setTimeout(checkBridge, 100);
                }
            };
            checkBridge();
        });
    }

    /**
     * Extract sprite data using OOAPI bridge
     * @returns {Promise<Object>} - Sprite data object
     */
    async extractSpriteData() {
        // Poll getAssets() until ready
        let assets;
        for (let i = 0; i < 10; i++) {
            try {
                assets = await this.bridgeClient.getAssets();
                break;
            } catch (err) {
                console.warn('[SPRITE_VIEWER] getAssets() not ready, retrying...', err);
                await this.delay(200);
            }
        }

        if (!assets) {
            throw new Error('Failed to fetch assets after retries');
        }

        // Find sprite asset
        const sprite = assets.find(a => a.type === window.ooAPI.OrdinalType.SPRITE);
        if (!sprite) {
            throw new Error('No SPRITE asset found');
        }

        // Export sprite data
        let spriteB64;
        for (let i = 0; i < 10; i++) {
            try {
                spriteB64 = await this.bridgeClient.exportAsset(sprite.id);
                break;
            } catch (err) {
                console.warn('[SPRITE_VIEWER] exportAsset() not ready, retrying...', err);
                await this.delay(200);
            }
        }

        if (!spriteB64) {
            throw new Error('Failed to export asset after retries');
        }

        // Create sprite data object
        const spriteData = {
            id: 'sprite_' + Date.now(),
            type: 'sprite',
            spriteData: sprite.data,
            spriteImage: spriteB64,
            width: sprite.data?.width || 32,
            height: sprite.data?.height || 32,
            format: 'png',
            extractedAt: Date.now()
        };

        return spriteData;
    }

    /**
     * Convert sprite to game skin format
     * @param {string} spriteId - The sprite ID
     * @returns {Object} - Game skin data
     */
    convertSpriteToSkin(spriteId) {
        const spriteData = this.extractedSprites.get(spriteId);
        if (!spriteData) {
            return null;
        }

        return {
            id: spriteId,
            name: `Skin from ${spriteId}`,
            spriteData: spriteData,
            type: 'player_skin',
            createdAt: Date.now()
        };
    }

    /**
     * Get all extracted sprites
     * @returns {Map} - Map of extracted sprites
     */
    getExtractedSprites() {
        return this.extractedSprites;
    }

    /**
     * Clear extracted sprites
     */
    clearSprites() {
        this.extractedSprites.clear();
        console.log('[SPRITE_VIEWER] Cleared all extracted sprites');
    }

    /**
     * Export sprite data for use in games
     * @param {string} spriteId - The sprite ID
     * @returns {string} - Sprite data as base64
     */
    exportSpriteData(spriteId) {
        const spriteData = this.extractedSprites.get(spriteId);
        return spriteData ? spriteData.spriteImage : '';
    }

    /**
     * Get sprite metadata
     * @param {string} spriteId - The sprite ID
     * @returns {Object} - Sprite metadata
     */
    getSpriteMetadata(spriteId) {
        return this.extractedSprites.get(spriteId) || {};
    }

    /**
     * Clean up resources
     */
    cleanup() {
        if (this.iframe) {
            document.body.removeChild(this.iframe);
            this.iframe = null;
        }
        this.bridgeClient = null;
    }

    /**
     * Utility function for delays
     * @param {number} ms - Milliseconds to delay
     * @returns {Promise} - Promise that resolves after delay
     */
    delay(ms) {
        return new Promise(resolve => setTimeout(resolve, ms));
    }
}

// Export for use in other modules
window.SpriteViewer = SpriteViewer; 