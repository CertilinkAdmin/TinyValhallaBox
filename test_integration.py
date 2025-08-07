#!/usr/bin/env python3
"""
Test script for OrdinalsBot integration
Tests the core logic without requiring Godot
"""

import json
import base64
import hashlib
import requests
from typing import Dict, Any

class MockOrdinalsClient:
    """Mock version of OrdinalsClient for testing"""
    
    def __init__(self):
        self.base_url = "https://ordinalsbot.ln.sulu.sh"
        self.testnet_url = "https://testnet.ordinalsbot.ln.sulu.sh"
        self.current_network = "testnet"
        self.l402_enabled = True
        
    def inscribe_game_asset(self, asset_data: bytes, asset_name: str, asset_type: str = "image/png") -> Dict[str, Any]:
        """Mock inscription process"""
        print(f"[TEST] Creating inscription for asset: {asset_name}")
        
        # Convert to base64
        base64_data = base64.b64encode(asset_data).decode('utf-8')
        data_url = f"data:{asset_type};base64,{base64_data}"
        
        inscription_data = {
            "files": [{
                "size": len(asset_data),
                "type": asset_type,
                "name": asset_name,
                "dataURL": data_url
            }],
            "lowPostage": True,
            "receiveAddress": "",
            "fee": 11
        }
        
        print(f"[TEST] Inscription data prepared: {len(asset_data)} bytes")
        return inscription_data
    
    def set_network(self, network: str) -> None:
        if network in ["testnet", "mainnet", "signet"]:
            self.current_network = network
            print(f"[TEST] Network set to: {self.current_network}")
        else:
            print(f"[TEST] Invalid network: {network}")
    
    def set_l402_enabled(self, enabled: bool) -> None:
        self.l402_enabled = enabled
        print(f"[TEST] L402 payments {'enabled' if enabled else 'disabled'}")

class MockAssetManager:
    """Mock version of AssetManager for testing"""
    
    def __init__(self):
        self.ordinals_client = MockOrdinalsClient()
        self.owned_assets = {}
        self.pending_inscriptions = {}
        
    def inscribe_game_asset(self, asset_path: str, asset_name: str) -> str:
        """Mock asset inscription"""
        print(f"[TEST] Inscribing game asset: {asset_name}")
        
        # Simulate loading asset data
        asset_data = self._load_asset_data(asset_path)
        if len(asset_data) == 0:
            print(f"[TEST] Error: Failed to load asset: {asset_path}")
            return ""
        
        # Generate unique asset ID
        asset_id = self._generate_asset_id(asset_name, asset_data)
        
        # Determine MIME type
        mime_type = self._get_mime_type(asset_path)
        
        # Store pending inscription
        self.pending_inscriptions[asset_id] = {
            "name": asset_name,
            "path": asset_path,
            "mime_type": mime_type,
            "data": asset_data
        }
        
        # Start inscription process
        inscription_data = self.ordinals_client.inscribe_game_asset(asset_data, asset_name, mime_type)
        
        print(f"[TEST] Asset inscription started with ID: {asset_id}")
        return asset_id
    
    def _load_asset_data(self, asset_path: str) -> bytes:
        """Mock asset loading"""
        # Create simple test data
        test_data = b'\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR\x00\x00\x00\x10\x00\x00\x00\x10\x08\x02\x00\x00\x00\x90wS\xde\x00\x00\x00\x0cIDATx\x08\x99\x01\x10\x00\x00\x00\xff\xff\x00\x00\x00\x02\x00\x01\x00\x00\x00\x00IEND\xaeB`\x82'
        print(f"[TEST] Loaded asset: {asset_path} ({len(test_data)} bytes)")
        return test_data
    
    def _generate_asset_id(self, asset_name: str, asset_data: bytes) -> str:
        """Generate unique asset ID"""
        hash_obj = hashlib.sha256(asset_data)
        hash_result = hash_obj.digest()
        hex_string = hash_result.hex()
        
        asset_id = asset_name.replace(" ", "_").lower() + "_" + hex_string[:8]
        return asset_id
    
    def _get_mime_type(self, file_path: str) -> str:
        """Get MIME type based on file extension"""
        extension = file_path.split('.')[-1].lower()
        
        mime_types = {
            "png": "image/png",
            "jpg": "image/jpeg",
            "jpeg": "image/jpeg",
            "gif": "image/gif",
            "webp": "image/webp",
            "mp3": "audio/mpeg",
            "wav": "audio/wav",
            "ogg": "audio/ogg",
            "json": "application/json",
            "txt": "text/plain"
        }
        
        return mime_types.get(extension, "application/octet-stream")
    
    def get_owned_assets(self) -> Dict[str, Any]:
        return self.owned_assets
    
    def is_asset_owned(self, asset_id: str) -> bool:
        return asset_id in self.owned_assets
    
    def is_asset_pending(self, asset_id: str) -> bool:
        return asset_id in self.pending_inscriptions

def test_ordinals_integration():
    """Test the OrdinalsBot integration"""
    print("=" * 50)
    print("TESTING ORDINALSBOT INTEGRATION")
    print("=" * 50)
    
    # Create mock asset manager
    asset_manager = MockAssetManager()
    
    # Test 1: Network configuration
    print("\n[TEST] Testing network configuration...")
    asset_manager.ordinals_client.set_network("testnet")
    assert asset_manager.ordinals_client.current_network == "testnet"
    
    asset_manager.ordinals_client.set_network("mainnet")
    assert asset_manager.ordinals_client.current_network == "mainnet"
    
    asset_manager.ordinals_client.set_network("testnet")
    print("✓ Network configuration tests passed")
    
    # Test 2: L402 configuration
    print("\n[TEST] Testing L402 configuration...")
    asset_manager.ordinals_client.set_l402_enabled(True)
    assert asset_manager.ordinals_client.l402_enabled == True
    
    asset_manager.ordinals_client.set_l402_enabled(False)
    assert asset_manager.ordinals_client.l402_enabled == False
    
    asset_manager.ordinals_client.set_l402_enabled(True)
    print("✓ L402 configuration tests passed")
    
    # Test 3: Asset inscription
    print("\n[TEST] Testing asset inscription...")
    asset_id = asset_manager.inscribe_game_asset("test_sprite.png", "test_sprite")
    
    assert asset_id != "", "Asset ID should not be empty"
    assert asset_manager.is_asset_pending(asset_id), "Asset should be pending inscription"
    print("✓ Asset inscription test passed")
    
    # Test 4: Asset management
    print("\n[TEST] Testing asset management...")
    owned_assets = asset_manager.get_owned_assets()
    assert len(owned_assets) == 0, "Should start with no owned assets"
    
    assert asset_manager.is_asset_pending(asset_id), "Asset should be pending"
    assert not asset_manager.is_asset_owned(asset_id), "Asset should not be owned yet"
    print("✓ Asset management tests passed")
    
    print("\n" + "=" * 50)
    print("ALL TESTS PASSED! ✅")
    print("=" * 50)
    
    return asset_manager

if __name__ == "__main__":
    test_ordinals_integration() 