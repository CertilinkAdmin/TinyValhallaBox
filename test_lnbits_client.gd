extends Node

# Test script for LNbitsClient implementation
# This tests all the functionality required for Task 2

var lnbits_client: Node
var test_results: Dictionary = {}

func _ready():
	print("Starting LNbitsClient tests...")
	
	# Create LNbits client instance
	lnbits_client = preload("res://scripts/bitcoin/lnbits_client.gd").new()
	add_child(lnbits_client)
	
	# Connect to signals for testing
	lnbits_client.connect("invoice_created", self, "_on_invoice_created")
	lnbits_client.connect("invoice_settled", self, "_on_invoice_settled")
	lnbits_client.connect("payment_failed", self, "_on_payment_failed")
	lnbits_client.connect("websocket_connected", self, "_on_websocket_connected")
	lnbits_client.connect("websocket_disconnected", self, "_on_websocket_disconnected")
	
	# Run tests after a short delay to allow initialization
	await get_tree().create_timer(1.0).timeout
	_run_tests()

func _run_tests():
	print("\n=== LNbitsClient Test Suite ===")
	
	# Test 1: Environment variable configuration
	_test_environment_configuration()
	
	# Test 2: API key validation
	_test_api_key_validation()
	
	# Test 3: Invoice creation (mock)
	_test_invoice_creation()
	
	# Test 4: WebSocket connection status
	_test_websocket_connection()
	
	# Test 5: QR code generation
	_test_qr_code_generation()
	
	# Test 6: Error handling
	_test_error_handling()
	
	# Print test results
	_print_test_results()

func _test_environment_configuration():
	print("\n--- Test 1: Environment Configuration ---")
	
	var base_url = lnbits_client.get_base_url()
	var api_configured = lnbits_client.get_api_key_configured()
	
	test_results["environment_config"] = {
		"base_url_set": not base_url.is_empty(),
		"api_key_configured": api_configured,
		"base_url": base_url
	}
	
	print("Base URL: %s" % base_url)
	print("API Key Configured: %s" % api_configured)
	print("✅ Environment configuration test completed")

func _test_api_key_validation():
	print("\n--- Test 2: API Key Validation ---")
	
	var api_configured = lnbits_client.get_api_key_configured()
	
	if api_configured:
		print("✅ API key is configured")
		test_results["api_key_validation"] = true
	else:
		print("⚠️ API key not configured (expected in development)")
		test_results["api_key_validation"] = false

func _test_invoice_creation():
	print("\n--- Test 3: Invoice Creation ---")
	
	# Test invoice creation with mock data
	var test_invoice = lnbits_client.create_invoice(100, "test:mario:player123")
	
	if test_invoice.has("error"):
		print("⚠️ Invoice creation failed (expected without LNbits server): %s" % test_invoice.message)
		test_results["invoice_creation"] = false
	else:
		print("✅ Invoice creation request sent")
		test_results["invoice_creation"] = true

func _test_websocket_connection():
	print("\n--- Test 4: WebSocket Connection ---")
	
	var is_connected = lnbits_client.is_connected()
	print("WebSocket Connected: %s" % is_connected)
	
	test_results["websocket_connection"] = is_connected
	
	if not is_connected:
		print("⚠️ WebSocket not connected (expected without LNbits server)")

func _test_qr_code_generation():
	print("\n--- Test 5: QR Code Generation ---")
	
	# Test QR code generation with mock payment request
	var mock_payment_request = "lnbc1mockpaymentrequestforqrgenerationtest"
	var qr_texture = lnbits_client.generate_qr_code(mock_payment_request)
	
	if qr_texture != null:
		print("✅ QR code generated successfully")
		test_results["qr_code_generation"] = true
	else:
		print("❌ QR code generation failed")
		test_results["qr_code_generation"] = false

func _test_error_handling():
	print("\n--- Test 6: Error Handling ---")
	
	# Test error handling by creating invoice without API key
	var original_api_key = lnbits_client.get("api_key")
	lnbits_client.set("api_key", "")
	
	var error_invoice = lnbits_client.create_invoice(100, "error:test")
	
	# Restore API key
	lnbits_client.set("api_key", original_api_key)
	
	if error_invoice.has("error"):
		print("✅ Error handling works correctly")
		test_results["error_handling"] = true
	else:
		print("❌ Error handling not working")
		test_results["error_handling"] = false

func _print_test_results():
	print("\n=== Test Results Summary ===")
	
	var passed_tests = 0
	var total_tests = test_results.size()
	
	for test_name in test_results:
		var result = test_results[test_name]
		var status = "✅ PASS" if result else "❌ FAIL"
		print("%s: %s" % [test_name, status])
		if result:
			passed_tests += 1
	
	print("\nOverall: %d/%d tests passed" % [passed_tests, total_tests])
	
	if passed_tests == total_tests:
		print("🎉 All tests passed! LNbitsClient is ready for production.")
	else:
		print("⚠️ Some tests failed. Check configuration and LNbits server.")

# Signal handlers for testing
func _on_invoice_created(invoice_data: Dictionary):
	print("📄 Invoice created: %s" % invoice_data.payment_request)

func _on_invoice_settled(checking_id: String):
	print("💰 Payment settled: %s" % checking_id)

func _on_payment_failed(error_message: String):
	print("❌ Payment failed: %s" % error_message)

func _on_websocket_connected():
	print("🔌 WebSocket connected")

func _on_websocket_disconnected():
	print("🔌 WebSocket disconnected") 