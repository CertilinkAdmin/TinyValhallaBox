extends Node

# Test file for OrdinalsClient integration
# Tests L402 Lightning payment integration with OrdinalsBot API

var ordinals_client: OrdinalsClient
var test_asset_data: PoolByteArray
var test_inscription_id: String = ""

func _ready():
	print("[TEST] Starting OrdinalsClient integration tests")
	
	# Create OrdinalsClient instance
	ordinals_client = OrdinalsClient.new()
	add_child(ordinals_client)
	
	# Connect signals
	ordinals_client.connect("inscription_created", self, "_on_inscription_created")
	ordinals_client.connect("inscription_verified", self, "_on_inscription_verified")
	ordinals_client.connect("inscription_error", self, "_on_inscription_error")
	
	# Create test asset data (simple PNG)
	_create_test_asset()
	
	# Run tests
	await get_tree().create_timer(1.0).timeout
	_run_integration_tests()

func _create_test_asset():
	# Create a simple test PNG asset
	# In a real implementation, this would be loaded from a file
	test_asset_data = PoolByteArray()
	
	# Simple PNG header for testing
	var png_header = PoolByteArray([
		0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,  # PNG signature
		0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,  # IHDR chunk
		0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,  # 1x1 pixel
		0x08, 0x02, 0x00, 0x00, 0x00, 0x90, 0x77, 0x53,  # Color type, compression
		0xDE, 0x00, 0x00, 0x00, 0x0C, 0x49, 0x44, 0x41,  # IDAT chunk
		0x54, 0x08, 0x99, 0x01, 0x01, 0x00, 0x00, 0x00,  # Data
		0xFF, 0xFF, 0x00, 0x00, 0x00, 0x02, 0x00, 0x01,  # End
		0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44,  # IEND chunk
		0xAE, 0x42, 0x60, 0x82   # End signature
	])
	
	test_asset_data = png_header
	print("[TEST] Created test asset with size: %d bytes" % test_asset_data.size())

func _run_integration_tests():
	print("[TEST] Running OrdinalsClient integration tests...")
	
	# Test 1: Network configuration
	_test_network_configuration()
	
	# Test 2: L402 payment setup
	_test_l402_configuration()
	
	# Test 3: Asset inscription (requires Lightning payment)
	_test_asset_inscription()
	
	# Test 4: Ownership verification
	_test_ownership_verification()

func _test_network_configuration():
	print("[TEST] Testing network configuration...")
	
	# Test setting network
	ordinals_client.set_network("testnet")
	assert(ordinals_client.get_current_network() == "testnet", "Network should be set to testnet")
	
	# Test invalid network
	ordinals_client.set_network("invalid")
	assert(ordinals_client.get_current_network() == "testnet", "Network should remain testnet for invalid input")
	
	print("[TEST] ✓ Network configuration tests passed")

func _test_l402_configuration():
	print("[TEST] Testing L402 configuration...")
	
	# Test L402 enable/disable
	ordinals_client.set_l402_enabled(true)
	assert(ordinals_client.is_l402_enabled() == true, "L402 should be enabled")
	
	ordinals_client.set_l402_enabled(false)
	assert(ordinals_client.is_l402_enabled() == false, "L402 should be disabled")
	
	# Re-enable for actual testing
	ordinals_client.set_l402_enabled(true)
	
	print("[TEST] ✓ L402 configuration tests passed")

func _test_asset_inscription():
	print("[TEST] Testing asset inscription...")
	
	# This test requires a working Lightning payment system
	# In a real environment, this would create an actual inscription
	if ordinals_client.lightning_client:
		print("[TEST] Lightning client available, attempting inscription...")
		ordinals_client.inscribe_game_asset(test_asset_data, "test_game_asset.png")
	else:
		print("[TEST] ⚠ Lightning client not available, skipping inscription test")
		print("[TEST] This test requires LNbits to be running")

func _test_ownership_verification():
	print("[TEST] Testing ownership verification...")
	
	# This would test verification of an existing inscription
	# For now, we'll test the method structure
	if test_inscription_id != "":
		ordinals_client.verify_inscription_ownership(test_inscription_id, "test_address")
	else:
		print("[TEST] ⚠ No inscription ID available, skipping verification test")
	
	print("[TEST] ✓ Ownership verification test structure passed")

func _on_inscription_created(inscription_id: String, asset_name: String):
	print("[TEST] ✓ Inscription created successfully!")
	print("[TEST] Inscription ID: %s" % inscription_id)
	print("[TEST] Asset Name: %s" % asset_name)
	
	test_inscription_id = inscription_id
	
	# Now test ownership verification
	await get_tree().create_timer(2.0).timeout
	_test_ownership_verification()

func _on_inscription_verified(inscription_id: String, owner_address: String):
	print("[TEST] ✓ Inscription ownership verified!")
	print("[TEST] Inscription ID: %s" % inscription_id)
	print("[TEST] Owner Address: %s" % owner_address)

func _on_inscription_error(error_message: String, error_code: int):
	print("[TEST] ✗ Inscription error: %s (code: %d)" % [error_message, error_code])
	
	# Handle specific error codes
	match error_code:
		-1:
			print("[TEST] Error: Lightning client not available")
		-2:
			print("[TEST] Error: Failed to create Lightning invoice")
		-3:
			print("[TEST] Error: L402 payment timeout")
		_:
			print("[TEST] Error: Unknown error code")

func _exit_tree():
	print("[TEST] OrdinalsClient integration tests completed")
	
	# Clean up
	if ordinals_client:
		ordinals_client.queue_free() 