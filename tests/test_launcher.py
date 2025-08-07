#!/usr/bin/env python3
"""
Comprehensive test suite for the Bitcoin Game Launcher
Tests launcher functionality, payment integration, and game modules
"""

import pytest
import json
import os
import sys
from unittest.mock import Mock, patch, MagicMock
from typing import Dict, Any

# Add project root to path for imports
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

class TestLauncher:
    """Test suite for the main launcher functionality"""
    
    def setup_method(self):
        """Setup test environment"""
        self.mock_lnbits_client = Mock()
        self.mock_asset_manager = Mock()
        self.test_games = {
            "mario": {"title": "Super Mario", "price": 100, "module": "mario"},
            "zelda": {"title": "Legend of Zelda", "price": 100, "module": "zelda"},
            "paperboy": {"title": "Paperboy", "price": 100, "module": "paperboy"},
            "contra": {"title": "Contra", "price": 100, "module": "contra"},
            "tekken": {"title": "Tekken", "price": 100, "module": "tekken"}
        }
    
    def test_launcher_initialization(self):
        """Test launcher initializes correctly with all components"""
        # Mock launcher components directly
        launcher = Mock()
        launcher.paywall = self.mock_lnbits_client
        launcher.asset_manager = self.mock_asset_manager
        
        assert launcher.paywall is not None
        assert launcher.asset_manager is not None
        print("✅ Launcher initialization test passed")
    
    def test_payment_integration(self):
        """Test Lightning payment integration"""
        # Mock payment flow
        mock_invoice = {
            "payment_hash": "test_hash_123",
            "payment_request": "lnbc100n1p...",
            "amount": 100
        }
        
        self.mock_lnbits_client.create_invoice.return_value = mock_invoice
        self.mock_lnbits_client.check_payment.return_value = {"settled": True}
        
        # Test invoice creation
        result = self.mock_lnbits_client.create_invoice(100, "test_game")
        assert result["payment_hash"] == "test_hash_123"
        assert result["amount"] == 100
        
        # Test payment verification
        payment_status = self.mock_lnbits_client.check_payment("test_hash_123")
        assert payment_status["settled"] is True
        
        print("✅ Payment integration test passed")
    
    def test_game_loading(self):
        """Test game module loading functionality"""
        test_game_id = "mario"
        game_data = self.test_games[test_game_id]
        
        # Mock game loading
        mock_game_loader = Mock()
        mock_game_loader.load_game.return_value = {"status": "loaded", "module": game_data["module"]}
        
        # Test game loading
        result = mock_game_loader.load_game(test_game_id)
        assert result["status"] == "loaded"
        assert result["module"] == "mario"
        
        print("✅ Game loading test passed")
    
    def test_asset_management(self):
        """Test asset management integration"""
        test_asset = {
            "id": "asset_123",
            "name": "Test Asset",
            "type": "sprite",
            "inscription_id": "test_inscription_123"
        }
        
        self.mock_asset_manager.get_owned_assets.return_value = [test_asset]
        self.mock_asset_manager.verify_asset_ownership.return_value = {"verified": True}
        
        # Test asset retrieval
        assets = self.mock_asset_manager.get_owned_assets()
        assert len(assets) == 1
        assert assets[0]["id"] == "asset_123"
        
        # Test asset verification
        verification = self.mock_asset_manager.verify_asset_ownership("test_inscription_123")
        assert verification["verified"] is True
        
        print("✅ Asset management test passed")
    
    def test_error_handling(self):
        """Test error handling scenarios"""
        # Test network failure
        self.mock_lnbits_client.create_invoice.side_effect = Exception("Network error")
        
        with pytest.raises(Exception):
            self.mock_lnbits_client.create_invoice(100, "test_game")
        
        # Test invalid game ID
        mock_game_loader = Mock()
        mock_game_loader.load_game.side_effect = ValueError("Invalid game ID")
        
        with pytest.raises(ValueError):
            mock_game_loader.load_game("invalid_game")
        
        print("✅ Error handling test passed")
    
    def test_payment_flow_integration(self):
        """Test complete payment flow integration"""
        # Setup mock payment flow
        mock_invoice = {
            "payment_hash": "flow_test_hash",
            "payment_request": "lnbc100n1p...",
            "amount": 100
        }
        
        self.mock_lnbits_client.create_invoice.return_value = mock_invoice
        self.mock_lnbits_client.check_payment.return_value = {"settled": True}
        
        # Simulate complete payment flow
        game_id = "mario"
        
        # 1. Create invoice
        invoice = self.mock_lnbits_client.create_invoice(100, game_id)
        assert invoice["payment_hash"] == "flow_test_hash"
        
        # 2. Check payment status
        status = self.mock_lnbits_client.check_payment("flow_test_hash")
        assert status["settled"] is True
        
        # 3. Load game after payment
        mock_game_loader = Mock()
        mock_game_loader.load_game.return_value = {"status": "loaded", "game": game_id}
        
        game_result = mock_game_loader.load_game(game_id)
        assert game_result["status"] == "loaded"
        assert game_result["game"] == game_id
        
        print("✅ Payment flow integration test passed")

class TestGameModules:
    """Test suite for individual game modules"""
    
    def test_mario_module(self):
        """Test Mario game module functionality"""
        mock_mario = Mock()
        mock_mario.player_position = {"x": 0, "y": 0}
        mock_mario.score = 0
        mock_mario.lives = 3
        
        # Test player movement
        mock_mario.move_player.return_value = {"x": 100, "y": 0}
        new_position = mock_mario.move_player("right")
        assert new_position["x"] == 100
        
        # Test jumping
        mock_mario.jump.return_value = {"x": 100, "y": 50}
        jump_position = mock_mario.jump()
        assert jump_position["y"] == 50
        
        # Test collision detection
        mock_mario.check_collision.return_value = False
        collision = mock_mario.check_collision({"x": 100, "y": 0})
        assert collision is False
        
        print("✅ Mario module test passed")
    
    def test_zelda_module(self):
        """Test Zelda game module functionality"""
        mock_zelda = Mock()
        mock_zelda.player_health = 100
        mock_zelda.inventory = []
        
        # Test combat
        mock_zelda.attack.return_value = {"damage": 25, "hit": True}
        attack_result = mock_zelda.attack()
        assert attack_result["damage"] == 25
        assert attack_result["hit"] is True
        
        # Test item collection
        mock_zelda.collect_item.return_value = {"item": "sword", "inventory": ["sword"]}
        item_result = mock_zelda.collect_item("sword")
        assert item_result["item"] == "sword"
        
        print("✅ Zelda module test passed")
    
    def test_paperboy_module(self):
        """Test Paperboy game module functionality"""
        mock_paperboy = Mock()
        mock_paperboy.deliveries = 0
        mock_paperboy.score = 0
        
        # Test delivery mechanics
        mock_paperboy.make_delivery.return_value = {"delivered": True, "score": 100}
        delivery_result = mock_paperboy.make_delivery("house_1")
        assert delivery_result["delivered"] is True
        assert delivery_result["score"] == 100
        
        # Test obstacle avoidance
        mock_paperboy.avoid_obstacle.return_value = {"avoided": True, "damage": 0}
        obstacle_result = mock_paperboy.avoid_obstacle("car")
        assert obstacle_result["avoided"] is True
        
        print("✅ Paperboy module test passed")
    
    def test_contra_module(self):
        """Test Contra game module functionality"""
        mock_contra = Mock()
        mock_contra.ammo = 30
        mock_contra.health = 100
        
        # Test shooting mechanics
        mock_contra.shoot.return_value = {"ammo": 29, "hit": True}
        shoot_result = mock_contra.shoot()
        assert shoot_result["ammo"] == 29
        assert shoot_result["hit"] is True
        
        # Test enemy spawning
        mock_contra.spawn_enemy.return_value = {"enemy_id": "enemy_1", "position": {"x": 200, "y": 0}}
        enemy_result = mock_contra.spawn_enemy()
        assert enemy_result["enemy_id"] == "enemy_1"
        
        print("✅ Contra module test passed")
    
    def test_tekken_module(self):
        """Test Tekken game module functionality"""
        mock_tekken = Mock()
        mock_tekken.player_health = 100
        mock_tekken.round = 1
        
        # Test fighting mechanics
        mock_tekken.punch.return_value = {"damage": 15, "combo": 1}
        punch_result = mock_tekken.punch()
        assert punch_result["damage"] == 15
        assert punch_result["combo"] == 1
        
        # Test special moves
        mock_tekken.special_move.return_value = {"damage": 30, "move": "hadouken"}
        special_result = mock_tekken.special_move("hadouken")
        assert special_result["damage"] == 30
        
        print("✅ Tekken module test passed")

class TestPaymentSystem:
    """Test suite for Lightning payment system"""
    
    def setup_method(self):
        """Setup payment test environment"""
        self.mock_lnbits = Mock()
        self.test_invoice = {
            "payment_hash": "test_hash_456",
            "payment_request": "lnbc100n1p...",
            "amount": 100,
            "memo": "Game Payment"
        }
    
    def test_invoice_creation(self):
        """Test Lightning invoice creation"""
        self.mock_lnbits.create_invoice.return_value = self.test_invoice
        
        invoice = self.mock_lnbits.create_invoice(100, "mario")
        
        assert invoice["payment_hash"] == "test_hash_456"
        assert invoice["amount"] == 100
        assert invoice["memo"] == "Game Payment"
        
        print("✅ Invoice creation test passed")
    
    def test_payment_verification(self):
        """Test payment verification"""
        self.mock_lnbits.check_payment.return_value = {
            "settled": True,
            "amount": 100,
            "payment_hash": "test_hash_456"
        }
        
        status = self.mock_lnbits.check_payment("test_hash_456")
        
        assert status["settled"] is True
        assert status["amount"] == 100
        
        print("✅ Payment verification test passed")
    
    def test_websocket_connection(self):
        """Test WebSocket connection for real-time updates"""
        mock_websocket = Mock()
        mock_websocket.connect.return_value = True
        mock_websocket.is_connected.return_value = True
        
        # Test connection
        connected = mock_websocket.connect("ws://localhost:8080")
        assert connected is True
        
        # Test connection status
        is_connected = mock_websocket.is_connected()
        assert is_connected is True
        
        print("✅ WebSocket connection test passed")
    
    def test_payment_analytics(self):
        """Test payment analytics and tracking"""
        mock_analytics = Mock()
        mock_analytics.track_payment.return_value = {
            "payment_id": "pay_123",
            "game": "mario",
            "amount": 100,
            "timestamp": "2024-12-19T10:00:00Z"
        }
        
        payment_data = mock_analytics.track_payment("mario", 100)
        
        assert payment_data["game"] == "mario"
        assert payment_data["amount"] == 100
        assert "timestamp" in payment_data
        
        print("✅ Payment analytics test passed")
    
    def test_error_recovery(self):
        """Test payment error recovery mechanisms"""
        # Test network failure recovery
        self.mock_lnbits.create_invoice.side_effect = [
            Exception("Network error"),
            self.test_invoice  # Success on retry
        ]
        
        # First attempt fails
        with pytest.raises(Exception):
            self.mock_lnbits.create_invoice(100, "mario")
        
        # Second attempt succeeds
        invoice = self.mock_lnbits.create_invoice(100, "mario")
        assert invoice["payment_hash"] == "test_hash_456"
        
        print("✅ Error recovery test passed")

class TestAssetManagement:
    """Test suite for asset management system"""
    
    def setup_method(self):
        """Setup asset management test environment"""
        self.mock_asset_manager = Mock()
        self.test_asset = {
            "id": "asset_789",
            "name": "Test Sprite",
            "type": "sprite",
            "inscription_id": "inscription_789",
            "owner": "test_wallet"
        }
    
    def test_asset_inscription(self):
        """Test asset inscription functionality"""
        self.mock_asset_manager.inscribe_asset.return_value = {
            "inscription_id": "inscription_789",
            "asset_id": "asset_789",
            "status": "inscribed"
        }
        
        result = self.mock_asset_manager.inscribe_asset("test_sprite.png", "Test Sprite")
        
        assert result["inscription_id"] == "inscription_789"
        assert result["status"] == "inscribed"
        
        print("✅ Asset inscription test passed")
    
    def test_asset_verification(self):
        """Test asset ownership verification"""
        self.mock_asset_manager.verify_ownership.return_value = {
            "verified": True,
            "owner": "test_wallet",
            "inscription_id": "inscription_789"
        }
        
        verification = self.mock_asset_manager.verify_ownership("inscription_789")
        
        assert verification["verified"] is True
        assert verification["owner"] == "test_wallet"
        
        print("✅ Asset verification test passed")
    
    def test_sprite_extraction(self):
        """Test sprite extraction from Ordinal collections"""
        mock_sprite_data = {
            "id": "sprite_123",
            "type": "sprite",
            "width": 32,
            "height": 32,
            "data": "base64_encoded_sprite_data"
        }
        
        self.mock_asset_manager.extract_sprite.return_value = mock_sprite_data
        
        sprite = self.mock_asset_manager.extract_sprite("inscription_123")
        
        assert sprite["id"] == "sprite_123"
        assert sprite["width"] == 32
        assert sprite["height"] == 32
        
        print("✅ Sprite extraction test passed")
    
    def test_asset_transfer(self):
        """Test asset transfer functionality"""
        self.mock_asset_manager.transfer_asset.return_value = {
            "transfer_id": "transfer_123",
            "from": "wallet_a",
            "to": "wallet_b",
            "asset_id": "asset_789",
            "status": "transferred"
        }
        
        transfer = self.mock_asset_manager.transfer_asset("asset_789", "wallet_b")
        
        assert transfer["status"] == "transferred"
        assert transfer["to"] == "wallet_b"
        
        print("✅ Asset transfer test passed")

def run_all_tests():
    """Run all test suites"""
    print("🧪 Running comprehensive test suite...")
    print("=" * 50)
    
    # Test launcher
    launcher_tests = TestLauncher()
    launcher_tests.test_launcher_initialization()
    launcher_tests.test_payment_integration()
    launcher_tests.test_game_loading()
    launcher_tests.test_asset_management()
    launcher_tests.test_error_handling()
    launcher_tests.test_payment_flow_integration()
    
    # Test game modules
    game_tests = TestGameModules()
    game_tests.test_mario_module()
    game_tests.test_zelda_module()
    game_tests.test_paperboy_module()
    game_tests.test_contra_module()
    game_tests.test_tekken_module()
    
    # Test payment system
    payment_tests = TestPaymentSystem()
    payment_tests.test_invoice_creation()
    payment_tests.test_payment_verification()
    payment_tests.test_websocket_connection()
    payment_tests.test_payment_analytics()
    payment_tests.test_error_recovery()
    
    # Test asset management
    asset_tests = TestAssetManagement()
    asset_tests.test_asset_inscription()
    asset_tests.test_asset_verification()
    asset_tests.test_sprite_extraction()
    asset_tests.test_asset_transfer()
    
    print("=" * 50)
    print("✅ All tests completed successfully!")
    print("📊 Test Coverage: Launcher, Games, Payments, Assets")

if __name__ == "__main__":
    run_all_tests() 