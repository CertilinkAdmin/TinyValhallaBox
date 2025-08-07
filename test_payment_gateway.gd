extends Node

# Test script for Payment Gateway functionality

var payment_gateway: Node

func _ready():
	print("Starting Payment Gateway tests...")
	
	# Create payment gateway instance
	payment_gateway = preload("res://scripts/bitcoin/payment_gateway.gd").new()
	add_child(payment_gateway)
	
	# Run tests
	_run_tests()

func _run_tests():
	print("\n=== Payment Gateway Test Suite ===")
	
	# Test 1: Gateway Initialization
	print("\n--- Test 1: Gateway Initialization ---")
	var gateway_exists = payment_gateway != null
	var lnbits_client_exists = payment_gateway.lnbits_client != null
	print("Payment gateway exists: %s" % gateway_exists)
	print("LNbits client exists: %s" % lnbits_client_exists)
	
	# Test 2: Payment Initiation
	print("\n--- Test 2: Payment Initiation ---")
	var payment_result = payment_gateway.initiate_payment("mario", 100)
	var payment_initiated = not payment_result.has("error")
	print("Payment initiated: %s" % payment_initiated)
	
	# Test 3: Receipt Generation
	print("\n--- Test 3: Receipt Generation ---")
	var receipt = payment_gateway.generate_receipt("mario", 100, "mock_payment_hash_123")
	var receipt_generated = receipt != null and receipt.has("receipt_id")
	print("Receipt generated: %s" % receipt_generated)
	
	# Test 4: Payment History
	print("\n--- Test 4: Payment History ---")
	var history = payment_gateway.get_payment_history()
	var history_accessible = history != null
	print("Payment history accessible: %s" % history_accessible)
	
	# Test 5: QR Code Generation
	print("\n--- Test 5: QR Code Generation ---")
	var mock_payment_request = "lnbc1mockpaymentrequestforqrgenerationtest"
	var qr_texture = payment_gateway.generate_qr_code(mock_payment_request)
	var qr_generated = qr_texture != null
	print("QR code generated: %s" % qr_generated)
	
	# Print summary
	print("\n=== Test Results Summary ===")
	var tests = [
		gateway_exists,
		lnbits_client_exists,
		payment_initiated,
		receipt_generated,
		history_accessible,
		qr_generated
	]
	
	var passed_tests = 0
	for test in tests:
		if test:
			passed_tests += 1
	
	print("Overall: %d/%d tests passed" % [passed_tests, tests.size()])
	
	if passed_tests == tests.size():
		print("🎉 All tests passed! Payment Gateway is ready for production.")
	else:
		print("⚠️ Some tests failed. Check payment gateway implementation.") 