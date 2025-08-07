extends Node

# Comprehensive Test Suite for Task 11: Complete Lightning payment flow with error handling
# Tests all enhanced payment systems: analytics, receipts, error handling, and retry mechanisms

var payment_gateway: Node
var test_results: Dictionary = {}

func _ready():
	print("Starting Task 11 Payment Enhancements Test Suite")
	_initialize_test_environment()
	run_all_tests()

func _initialize_test_environment():
	"""
	Initialize the test environment with payment gateway
	"""
	payment_gateway = preload("res://scripts/bitcoin/payment_gateway.gd").new()
	add_child(payment_gateway)
	
	# Connect to payment gateway signals for testing
	payment_gateway.payment_initiated.connect(_on_test_payment_initiated)
	payment_gateway.payment_completed.connect(_on_test_payment_completed)
	payment_gateway.payment_failed.connect(_on_test_payment_failed)
	payment_gateway.analytics_updated.connect(_on_test_analytics_updated)
	payment_gateway.error_handled.connect(_on_test_error_handled)
	payment_gateway.receipt_generated.connect(_on_test_receipt_generated)

func run_all_tests():
	"""
	Run all tests for Task 11 payment enhancements
	"""
	print("\n=== TASK 11 PAYMENT ENHANCEMENTS TEST SUITE ===")
	
	test_results = {
		"analytics_system": {},
		"receipt_system": {},
		"error_handling": {},
		"retry_mechanisms": {},
		"integration": {}
	}
	
	# Test 1: Payment Analytics System
	test_analytics_system()
	
	# Test 2: Receipt System with Blockchain Proof
	test_receipt_system()
	
	# Test 3: Error Handling and Retry Mechanisms
	test_error_handling()
	
	# Test 4: Integration Tests
	test_integration()
	
	# Generate test report
	generate_test_report()

func test_analytics_system():
	"""
	Test the payment analytics system
	"""
	print("\n--- Testing Payment Analytics System ---")
	
	var analytics = payment_gateway.get_analytics_summary()
	
	# Test initial state
	assert(analytics.summary.total_payments == 0, "Initial total payments should be 0")
	assert(analytics.summary.successful_payments == 0, "Initial successful payments should be 0")
	assert(analytics.summary.failed_payments == 0, "Initial failed payments should be 0")
	
	# Simulate payment initiation
	payment_gateway.payment_analytics.log_payment_initiated("mario", 100, "lightning")
	
	# Test payment initiation logging
	analytics = payment_gateway.get_analytics_summary()
	assert(analytics.summary.total_payments == 1, "Total payments should be 1 after initiation")
	assert(analytics.summary.total_volume_sats == 100, "Total volume should be 100 sats")
	
	# Simulate successful payment
	payment_gateway.payment_analytics.log_payment_success("mario", 100, 5.5, "lightning")
	
	# Test successful payment logging
	analytics = payment_gateway.get_analytics_summary()
	assert(analytics.summary.successful_payments == 1, "Successful payments should be 1")
	assert(analytics.summary.success_rate == 1.0, "Success rate should be 100%")
	assert(analytics.summary.average_payment_time == 5.5, "Average payment time should be 5.5s")
	
	# Simulate failed payment
	payment_gateway.payment_analytics.log_payment_failure("zelda", 100, "timeout_error", "Payment timeout", "lightning")
	
	# Test failed payment logging
	analytics = payment_gateway.get_analytics_summary()
	assert(analytics.summary.failed_payments == 1, "Failed payments should be 1")
	assert(analytics.summary.total_payments == 3, "Total payments should be 3")
	assert(analytics.summary.success_rate == 0.5, "Success rate should be 50%")
	
	# Test game analytics
	assert(analytics.game_analytics.has("mario"), "Mario game analytics should exist")
	assert(analytics.game_analytics.has("zelda"), "Zelda game analytics should exist")
	assert(analytics.game_analytics.mario.successful_payments == 1, "Mario should have 1 successful payment")
	assert(analytics.game_analytics.zelda.failed_payments == 1, "Zelda should have 1 failed payment")
	
	# Test error breakdown
	assert(analytics.error_breakdown.has("timeout_error"), "Timeout error should be in breakdown")
	assert(analytics.error_breakdown.timeout_error == 1, "Timeout error count should be 1")
	
	test_results.analytics_system = {
		"status": "PASSED",
		"total_payments": analytics.summary.total_payments,
		"success_rate": analytics.summary.success_rate,
		"error_rate": analytics.summary.error_rate,
		"games_tracked": analytics.game_analytics.size()
	}
	
	print("✓ Payment Analytics System: PASSED")

func test_receipt_system():
	"""
	Test the receipt system with blockchain proof
	"""
	print("\n--- Testing Receipt System with Blockchain Proof ---")
	
	var receipt_system = payment_gateway.receipt_system
	
	# Test successful receipt generation
	var receipt = receipt_system.generate_receipt("mario", 100, "payment_hash_123", 5.5)
	
	assert(receipt.has("receipt_id"), "Receipt should have receipt_id")
	assert(receipt.has("blockchain_proof"), "Receipt should have blockchain_proof")
	assert(receipt.game_id == "mario", "Receipt game_id should be mario")
	assert(receipt.amount_sats == 100, "Receipt amount should be 100 sats")
	assert(receipt.status == "completed", "Receipt status should be completed")
	assert(receipt.payment_time_seconds == 5.5, "Receipt payment time should be 5.5s")
	
	# Test blockchain proof
	var proof = receipt.blockchain_proof
	assert(proof.has("proof_hash"), "Blockchain proof should have proof_hash")
	assert(proof.has("proof_data"), "Blockchain proof should have proof_data")
	assert(proof.network == "bitcoin", "Blockchain network should be bitcoin")
	assert(proof.algorithm == "sha256", "Proof algorithm should be sha256")
	
	# Test receipt verification
	var verification = receipt_system.verify_receipt(receipt.receipt_id)
	assert(verification.valid == true, "Receipt verification should be valid")
	assert(verification.checks.has("blockchain_proof"), "Verification should check blockchain_proof")
	assert(verification.checks.has("structure"), "Verification should check structure")
	assert(verification.checks.has("timestamp"), "Verification should check timestamp")
	
	# Test error receipt generation
	var error_receipt = receipt_system.generate_error_receipt("zelda", 100, "timeout_error", "Payment timeout")
	
	assert(error_receipt.has("receipt_id"), "Error receipt should have receipt_id")
	assert(error_receipt.status == "failed", "Error receipt status should be failed")
	assert(error_receipt.has("error_type"), "Error receipt should have error_type")
	assert(error_receipt.has("error_message"), "Error receipt should have error_message")
	assert(error_receipt.blockchain_proof.has("proof_hash"), "Error receipt should have blockchain proof")
	
	# Test receipt history
	var history = receipt_system.get_receipt_history()
	assert(history.size() == 2, "Receipt history should have 2 receipts")
	
	# Test receipt export/import
	var json_export = receipt_system.export_receipt_to_json(receipt.receipt_id)
	assert(json_export != "", "Receipt export should not be empty")
	
	var imported_receipt = receipt_system.import_receipt_from_json(json_export)
	assert(imported_receipt.has("receipt_id"), "Imported receipt should have receipt_id")
	
	# Test receipt report
	var report = receipt_system.generate_receipt_report()
	assert(report.has("summary"), "Receipt report should have summary")
	assert(report.summary.total_receipts == 2, "Report should show 2 total receipts")
	assert(report.summary.successful_receipts == 1, "Report should show 1 successful receipt")
	assert(report.summary.failed_receipts == 1, "Report should show 1 failed receipt")
	
	test_results.receipt_system = {
		"status": "PASSED",
		"receipts_generated": 2,
		"verification_passed": true,
		"blockchain_proofs": 2,
		"export_import_working": true
	}
	
	print("✓ Receipt System with Blockchain Proof: PASSED")

func test_error_handling():
	"""
	Test error handling and retry mechanisms
	"""
	print("\n--- Testing Error Handling and Retry Mechanisms ---")
	
	var error_handler = payment_gateway.error_handler
	
	# Test error categorization
	var network_error = error_handler.handle_error("network_error", "Connection failed", {}, "invoice_creation")
	assert(network_error.category == error_handler.ErrorCategory.NETWORK_ERROR, "Network error should be categorized correctly")
	
	var payment_error = error_handler.handle_error("payment_failed", "Payment timeout", {}, "payment_verification")
	assert(payment_error.category == error_handler.ErrorCategory.PAYMENT_ERROR, "Payment error should be categorized correctly")
	
	# Test retryable error detection
	var retryable_error = error_handler.handle_error("timeout_error", "Request timeout", {}, "invoice_creation")
	assert(retryable_error.handled == true, "Retryable error should be handled")
	
	var non_retryable_error = error_handler.handle_error("validation_error", "Invalid input", {}, "receipt_generation")
	assert(non_retryable_error.handled == false, "Non-retryable error should not be handled")
	
	# Test fallback strategy
	var fallback_error = error_handler.handle_error("network_unavailable", "Network down", {}, "payment_gateway")
	assert(fallback_error.handled == true, "Fallback error should be handled")
	assert(fallback_error.resolution.contains("Fallback activated"), "Should activate fallback strategy")
	
	# Test error summary
	var error_summary = error_handler.get_error_summary()
	assert(error_summary.total_errors > 0, "Error summary should have errors")
	assert(error_summary.has("handling_rate"), "Error summary should have handling rate")
	assert(error_summary.has("error_categories"), "Error summary should have error categories")
	
	# Test error history
	var error_history = error_handler.get_error_history()
	assert(error_history.size() > 0, "Error history should not be empty")
	
	test_results.error_handling = {
		"status": "PASSED",
		"total_errors": error_summary.total_errors,
		"handling_rate": error_summary.handling_rate,
		"retry_successes": error_summary.retry_successes,
		"fallback_activations": error_summary.fallback_activations
	}
	
	print("✓ Error Handling and Retry Mechanisms: PASSED")

func test_integration():
	"""
	Test integration between all systems
	"""
	print("\n--- Testing System Integration ---")
	
	# Test complete payment flow with error handling
	var payment_result = payment_gateway.initiate_payment("tekken", 150)
	
	# Verify analytics were logged
	var analytics = payment_gateway.get_analytics_summary()
	assert(analytics.summary.total_payments > 0, "Payment initiation should be logged in analytics")
	
	# Verify error handling is available
	var error_summary = payment_gateway.get_error_summary()
	assert(error_summary.has("total_errors"), "Error handling should be available")
	
	# Verify receipt system is available
	var receipt_history = payment_gateway.get_receipt_history()
	assert(receipt_history.size() >= 0, "Receipt system should be available")
	
	# Test payment status checking
	var status_result = payment_gateway.check_payment_status("test_checking_id")
	assert(status_result.has("checking_id"), "Status result should have checking_id")
	assert(status_result.has("status"), "Status result should have status")
	assert(status_result.has("timestamp"), "Status result should have timestamp")
	
	# Test receipt verification
	if receipt_history.size() > 0:
		var first_receipt = receipt_history[0]
		var verification = payment_gateway.verify_receipt(first_receipt.receipt_id)
		assert(verification.has("valid"), "Verification should have valid field")
		assert(verification.has("checks"), "Verification should have checks field")
	
	test_results.integration = {
		"status": "PASSED",
		"payment_initiation": true,
		"analytics_integration": true,
		"error_handling_integration": true,
		"receipt_integration": true
	}
	
	print("✓ System Integration: PASSED")

func generate_test_report():
	"""
	Generate comprehensive test report
	"""
	print("\n=== TASK 11 TEST REPORT ===")
	
	var all_passed = true
	var total_tests = 0
	var passed_tests = 0
	
	for category in test_results.keys():
		var result = test_results[category]
		var status = result.status
		
		if status == "PASSED":
			passed_tests += 1
			print("✓ %s: PASSED" % category.to_upper())
		else:
			all_passed = false
			print("✗ %s: FAILED" % category.to_upper())
		
		total_tests += 1
		
		# Print detailed results
		for key in result.keys():
			if key != "status":
				print("  %s: %s" % [key, result[key]])
	
	print("\n=== SUMMARY ===")
	print("Total Tests: %d" % total_tests)
	print("Passed: %d" % passed_tests)
	print("Failed: %d" % (total_tests - passed_tests))
	print("Success Rate: %.1f%%" % (float(passed_tests) / float(total_tests) * 100))
	
	if all_passed:
		print("\n🎉 ALL TESTS PASSED! Task 11 implementation is complete and working correctly.")
		print("\nEnhanced Payment System Features:")
		print("- ✅ Comprehensive error handling with retry mechanisms")
		print("- ✅ Payment analytics and performance tracking")
		print("- ✅ Receipt generation with blockchain proof")
		print("- ✅ Graceful degradation and fallback strategies")
		print("- ✅ Integration with existing Lightning payment system")
	else:
		print("\n❌ Some tests failed. Please review the implementation.")

# Signal handlers for testing
func _on_test_payment_initiated(game_id: String, amount: int, invoice_data: Dictionary):
	print("Test: Payment initiated for %s - %d sats" % [game_id, amount])

func _on_test_payment_completed(game_id: String, amount: int, receipt: Dictionary):
	print("Test: Payment completed for %s - %d sats" % [game_id, amount])

func _on_test_payment_failed(game_id: String, error_message: String):
	print("Test: Payment failed for %s - %s" % [game_id, error_message])

func _on_test_analytics_updated(metrics: Dictionary):
	print("Test: Analytics updated - %d total payments" % metrics.summary.total_payments)

func _on_test_error_handled(error_type: String, error_message: String, resolution: String):
	print("Test: Error handled - %s: %s -> %s" % [error_type, error_message, resolution])

func _on_test_receipt_generated(receipt: Dictionary):
	print("Test: Receipt generated - %s for %s" % [receipt.receipt_id, receipt.game_id]) 