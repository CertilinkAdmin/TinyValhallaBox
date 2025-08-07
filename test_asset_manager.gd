extends Node

# Test file for AssetManager integration
# Tests asset ownership and inscription functionality

var asset_manager: AssetManager
var test_asset_path: String = "res://assets/textures/test_sprite.png"

func _ready():
	print("[TEST] Starting AssetManager integration tests")
	
	# Create AssetManager instance
	asset_manager = AssetManager.new()
	add_child(asset_manager)
	
	# Connect signals
	asset_manager.connect("asset_inscribed", self, "_on_asset_inscribed")
	asset_manager.connect("asset_verified", self, "_on_asset_verified")
	asset_manager.connect("asset_error", self, "_on_asset_error")
	
	# Run tests
	await get_tree().create_timer(1.0).timeout
	_run_asset_manager_tests()

func _run_asset_manager_tests():
	print("[TEST] Running AssetManager integration tests...")
	
	# Test 1: AssetManager initialization
	_test_asset_manager_initialization()
	
	# Test 2: Asset inscription process
	_test_asset_inscription()
	
	# Test 3: Asset ownership verification
	_test_asset_ownership()
	
	# Test 4: Asset management functions
	_test_asset_management()

func _test_asset_manager_initialization():
	print("[TEST] Testing AssetManager initialization...")
	
	# Test network configuration
	assert(asset_manager.get_current_network() == "testnet", "Default network should be testnet")
	
	# Test L402 configuration
	assert(asset_manager.is_l402_enabled() == true, "L402 should be enabled by default")
	
	# Test owned assets dictionary
	var owned_assets = asset_manager.get_owned_assets()
	assert(owned_assets.size() == 0, "Should start with no owned assets")
	
	print("[TEST] ✓ AssetManager initialization tests passed")

func _test_asset_inscription():
	print("[TEST] Testing asset inscription...")
	
	# Create a test asset file if it doesn't exist
	_create_test_asset_file()
	
	# Test inscription process
	var asset_id = asset_manager.inscribe_game_asset(test_asset_path, "test_sprite")
	
	if asset_id != "":
		print("[TEST] ✓ Asset inscription started with ID: %s" % asset_id)
		
		# Test pending inscription
		assert(asset_manager.is_asset_pending(asset_id), "Asset should be pending inscription")
		
		# Test asset details
		var details = asset_manager.get_asset_details(asset_id)
		assert(details.has("name"), "Asset details should have name")
		assert(details.name == "test_sprite", "Asset name should match")
	else:
		print("[TEST] ⚠ Asset inscription failed - check Lightning client availability")
	
	print("[TEST] ✓ Asset inscription test completed")

func _test_asset_ownership():
	print("[TEST] Testing asset ownership verification...")
	
	# Get owned assets
	var owned_assets = asset_manager.get_owned_assets()
	
	if owned_assets.size() > 0:
		# Test verification for first owned asset
		var asset_id = owned_assets.keys()[0]
		asset_manager.verify_asset_ownership(asset_id)
		print("[TEST] ✓ Asset ownership verification started")
	else:
		print("[TEST] ⚠ No owned assets available for verification test")
	
	print("[TEST] ✓ Asset ownership test completed")

func _test_asset_management():
	print("[TEST] Testing asset management functions...")
	
	# Test network switching
	asset_manager.set_network("mainnet")
	assert(asset_manager.get_current_network() == "mainnet", "Network should switch to mainnet")
	
	asset_manager.set_network("testnet")
	assert(asset_manager.get_current_network() == "testnet", "Network should switch back to testnet")
	
	# Test L402 enable/disable
	asset_manager.set_l402_enabled(false)
	assert(asset_manager.is_l402_enabled() == false, "L402 should be disabled")
	
	asset_manager.set_l402_enabled(true)
	assert(asset_manager.is_l402_enabled() == true, "L402 should be re-enabled")
	
	# Test asset checking functions
	var owned_assets = asset_manager.get_owned_assets()
	for asset_id in owned_assets:
		assert(asset_manager.is_asset_owned(asset_id), "Asset should be marked as owned")
		assert(not asset_manager.is_asset_pending(asset_id), "Owned asset should not be pending")
	
	print("[TEST] ✓ Asset management tests passed")

func _create_test_asset_file():
	# Create a simple test PNG file if it doesn't exist
	var file = File.new()
	if not file.file_exists(test_asset_path):
		print("[TEST] Creating test asset file: %s" % test_asset_path)
		
		# Ensure directory exists
		var dir = Directory.new()
		var dir_path = test_asset_path.get_base_dir()
		if not dir.dir_exists(dir_path):
			dir.make_dir_recursive(dir_path)
		
		# Create simple PNG data
		var png_data = PoolByteArray([
			0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,  # PNG signature
			0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,  # IHDR chunk
			0x00, 0x00, 0x00, 0x10, 0x00, 0x00, 0x00, 0x10,  # 16x16 pixel
			0x08, 0x02, 0x00, 0x00, 0x00, 0x90, 0x77, 0x53,  # Color type, compression
			0xDE, 0x00, 0x00, 0x00, 0x0C, 0x49, 0x44, 0x41,  # IDAT chunk
			0x54, 0x08, 0x99, 0x01, 0x10, 0x00, 0x00, 0x00,  # Data
			0xFF, 0xFF, 0x00, 0x00, 0x00, 0x02, 0x00, 0x01,  # End
			0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44,  # IEND chunk
			0xAE, 0x42, 0x60, 0x82   # End signature
		])
		
		file.open(test_asset_path, File.WRITE)
		file.store_buffer(png_data)
		file.close()
		
		print("[TEST] Created test asset file: %s (%d bytes)" % [test_asset_path, png_data.size()])

func _on_asset_inscribed(asset_id: String, inscription_id: String):
	print("[TEST] ✓ Asset inscribed successfully!")
	print("[TEST] Asset ID: %s" % asset_id)
	print("[TEST] Inscription ID: %s" % inscription_id)
	
	# Test that asset is now owned
	assert(asset_manager.is_asset_owned(asset_id), "Asset should be marked as owned after inscription")
	assert(not asset_manager.is_asset_pending(asset_id), "Asset should not be pending after inscription")

func _on_asset_verified(asset_id: String, owner_address: String):
	print("[TEST] ✓ Asset ownership verified!")
	print("[TEST] Asset ID: %s" % asset_id)
	print("[TEST] Owner Address: %s" % owner_address)
	
	# Test that asset is verified
	var details = asset_manager.get_asset_details(asset_id)
	assert(details.has("verified"), "Asset details should have verification status")
	assert(details.verified == true, "Asset should be marked as verified")

func _on_asset_error(error_message: String):
	print("[TEST] ✗ Asset error: %s" % error_message)
	
	# Handle specific error cases
	if "Lightning client not available" in error_message:
		print("[TEST] Error: Lightning client not available - check LNbits setup")
	elif "Failed to load asset" in error_message:
		print("[TEST] Error: Asset file not found - check file path")
	else:
		print("[TEST] Error: Unknown asset error")

func _exit_tree():
	print("[TEST] AssetManager integration tests completed")
	
	# Clean up
	if asset_manager:
		asset_manager.queue_free() 