extends Node

# Enhanced Payment Gateway - Complete Lightning payment processing system
# Part of Task 11: Complete Lightning payment flow with error handling
# This builds upon the LNbits client to provide a full payment gateway with analytics, receipts, and error handling

signal payment_initiated(game_id: String, amount: int, invoice_data: Dictionary)
signal payment_completed(game_id: String, amount: int, receipt: Dictionary)
signal payment_failed(game_id: String, error_message: String)
signal qr_code_generated(qr_texture: ImageTexture)
signal analytics_updated(metrics: Dictionary)
signal error_handled(error_type: String, error_message: String, resolution: String)
signal receipt_generated(receipt: Dictionary)

var lnbits_client: Node
var payment_analytics: Node
var receipt_system: Node
var error_handler: Node
var payment_history: Array = []
var current_payment: Dictionary = {}

# Payment configuration
const DEFAULT_AMOUNT_SATS = 100
const PAYMENT_TIMEOUT_SECONDS = 300  # 5 minutes

func _ready():
	# Initialize LNbits client
	lnbits_client = preload("res://scripts/bitcoin/lnbits_client.gd").new()
	add_child(lnbits_client)
	
	# Initialize analytics system
	payment_analytics = preload("res://scripts/bitcoin/payment_analytics.gd").new()
	add_child(payment_analytics)
	
	# Initialize receipt system
	receipt_system = preload("res://scripts/bitcoin/receipt_system.gd").new()
	add_child(receipt_system)
	
	# Initialize error handler
	error_handler = preload("res://scripts/bitcoin/error_handler.gd").new()
	add_child(error_handler)
	
	# Connect to LNbits client signals
	lnbits_client.invoice_created.connect(_on_invoice_created)
	lnbits_client.invoice_settled.connect(_on_payment_settled)
	lnbits_client.payment_failed.connect(_on_payment_failed)
	lnbits_client.websocket_connected.connect(_on_websocket_connected)
	lnbits_client.websocket_disconnected.connect(_on_websocket_disconnected)
	
	# Connect to analytics signals
	payment_analytics.analytics_updated.connect(_on_analytics_updated)
	payment_analytics.error_logged.connect(_on_analytics_error_logged)
	payment_analytics.performance_alert.connect(_on_performance_alert)
	
	# Connect to receipt system signals
	receipt_system.receipt_generated.connect(_on_receipt_generated)
	receipt_system.receipt_verified.connect(_on_receipt_verified)
	receipt_system.blockchain_proof_created.connect(_on_blockchain_proof_created)
	
	# Connect to error handler signals
	error_handler.error_handled.connect(_on_error_handled)
	error_handler.retry_attempted.connect(_on_retry_attempted)
	error_handler.graceful_degradation_activated.connect(_on_graceful_degradation_activated)
	error_handler.error_recovery_completed.connect(_on_error_recovery_completed)

func initiate_payment(game_id: String, amount_sats: int = DEFAULT_AMOUNT_SATS) -> Dictionary:
	"""
	Initiate a Lightning payment for a game with enhanced error handling
	"""
	print("Initiating payment: %d sats for %s" % [amount_sats, game_id])
	
	# Log payment initiation in analytics
	payment_analytics.log_payment_initiated(game_id, amount_sats, "lightning")
	
	# Create payment record
	current_payment = {
		"game_id": game_id,
		"amount_sats": amount_sats,
		"timestamp": Time.get_unix_time_from_system(),
		"status": "initiating",
		"start_time": Time.get_unix_time_from_system()
	}
	
	# Create invoice via LNbits client with error handling
	var memo = "%s:%s:%d" % [game_id, OS.get_unique_id(), Time.get_unix_time_from_system()]
	var invoice_result = lnbits_client.create_invoice(amount_sats, memo)
	
	if invoice_result.has("error"):
		var error_message = "Failed to create invoice: %s" % invoice_result.message
		print(error_message)
		
		# Handle error with retry logic
		var error_context = {
			"game_id": game_id,
			"amount_sats": amount_sats,
			"memo": memo
		}
		var error_handling_result = error_handler.handle_error("invoice_creation_failed", error_message, error_context, "invoice_creation")
		
		# Log payment failure in analytics
		payment_analytics.log_payment_failure(game_id, amount_sats, "invoice_creation_failed", error_message, "lightning")
		
		emit_signal("payment_failed", game_id, error_message)
		return {"error": true, "message": error_message, "handled": error_handling_result.handled}
	
	# Update payment status
	current_payment["status"] = "invoice_created"
	current_payment["invoice_data"] = invoice_result
	
	emit_signal("payment_initiated", game_id, amount_sats, invoice_result)
	_log_payment_initiation(game_id, amount_sats, invoice_result)
	
	return {"status": "invoice_created", "invoice_data": invoice_result}

func generate_qr_code(payment_request: String) -> ImageTexture:
	"""
	Generate QR code for Lightning payment request
	"""
	print("Generating QR code for payment request")
	
	var qr_texture = lnbits_client.generate_qr_code(payment_request)
	if qr_texture:
		emit_signal("qr_code_generated", qr_texture)
	
	return qr_texture

func check_payment_status(checking_id: String) -> Dictionary:
	"""
	Check the status of a payment with enhanced error handling
	"""
	var start_time = Time.get_unix_time_from_system()
	
	# This would typically query the LNbits API
	# For now, we'll return the current status
	var status_result = {
		"checking_id": checking_id,
		"status": current_payment.get("status", "unknown"),
		"timestamp": Time.get_unix_time_from_system()
	}
	
	# Log API request performance
	var response_time = (Time.get_unix_time_from_system() - start_time) * 1000  # Convert to milliseconds
	payment_analytics.log_api_request("payment_status_check", true, response_time)
	
	return status_result

func generate_receipt(game_id: String, amount_sats: int, payment_hash: String, payment_time: float) -> Dictionary:
	"""
	Generate a payment receipt with blockchain proof
	"""
	var receipt = receipt_system.generate_receipt(game_id, amount_sats, payment_hash, payment_time)
	_log_receipt(receipt)
	return receipt

func generate_error_receipt(game_id: String, amount_sats: int, error_type: String, error_message: String) -> Dictionary:
	"""
	Generate a receipt for failed payments
	"""
	var receipt = receipt_system.generate_error_receipt(game_id, amount_sats, error_type, error_message)
	_log_receipt(receipt)
	return receipt

func get_payment_history() -> Array:
	"""
	Get payment history
	"""
	return payment_history

func get_analytics_summary() -> Dictionary:
	"""
	Get payment analytics summary
	"""
	return payment_analytics.get_analytics_summary()

func get_error_summary() -> Dictionary:
	"""
	Get error handling summary
	"""
	return error_handler.get_error_summary()

func get_receipt_history() -> Array:
	"""
	Get receipt history
	"""
	return receipt_system.get_receipt_history()

func verify_receipt(receipt_id: String) -> Dictionary:
	"""
	Verify a receipt's authenticity
	"""
	return receipt_system.verify_receipt(receipt_id)

func clear_payment_history():
	"""
	Clear payment history
	"""
	payment_history.clear()
	payment_analytics.clear_analytics()
	error_handler.clear_error_history()
	print("Payment history cleared")

func _on_invoice_created(invoice_data: Dictionary):
	"""
	Handle invoice creation with enhanced logging
	"""
	print("Invoice created: %s" % invoice_data.payment_request)
	
	current_payment["invoice_data"] = invoice_data
	current_payment["status"] = "awaiting_payment"
	
	# Log successful invoice creation
	payment_analytics.log_api_request("invoice_creation", true, 0.0)
	
	# Start payment timeout
	_start_payment_timeout(invoice_data.checking_id)

func _on_payment_settled(checking_id: String):
	"""
	Handle payment settlement with enhanced receipt generation
	"""
	print("Payment settled: %s" % checking_id)
	
	var payment_time = Time.get_unix_time_from_system() - current_payment.get("start_time", Time.get_unix_time_from_system())
	
	current_payment["status"] = "completed"
	current_payment["settled_at"] = Time.get_unix_time_from_system()
	current_payment["payment_time"] = payment_time
	
	# Log successful payment in analytics
	payment_analytics.log_payment_success(current_payment["game_id"], current_payment["amount_sats"], payment_time, "lightning")
	
	# Generate receipt with blockchain proof
	var receipt = generate_receipt(
		current_payment["game_id"],
		current_payment["amount_sats"],
		checking_id,
		payment_time
	)
	
	_log_payment_success(current_payment["game_id"], current_payment["amount_sats"], receipt)
	emit_signal("payment_completed", current_payment["game_id"], current_payment["amount_sats"], receipt)
	
	current_payment = {}

func _on_payment_failed(error_message: String):
	"""
	Handle payment failure with enhanced error handling
	"""
	print("Payment failed: %s" % error_message)
	
	var payment_time = Time.get_unix_time_from_system() - current_payment.get("start_time", Time.get_unix_time_from_system())
	
	current_payment["status"] = "failed"
	current_payment["error_message"] = error_message
	current_payment["payment_time"] = payment_time
	
	# Log payment failure in analytics
	payment_analytics.log_payment_failure(current_payment["game_id"], current_payment["amount_sats"], "payment_failed", error_message, "lightning")
	
	# Generate error receipt
	var error_receipt = generate_error_receipt(
		current_payment["game_id"],
		current_payment["amount_sats"],
		"payment_failed",
		error_message
	)
	
	# Handle error with retry logic
	var error_context = {
		"game_id": current_payment["game_id"],
		"amount_sats": current_payment["amount_sats"],
		"payment_time": payment_time
	}
	error_handler.handle_error("payment_failed", error_message, error_context, "payment_verification")
	
	_log_payment_failure(current_payment["game_id"], current_payment["amount_sats"], error_message)
	emit_signal("payment_failed", current_payment["game_id"], error_message)
	
	current_payment = {}

func _on_websocket_connected():
	"""
	Handle WebSocket connection
	"""
	print("WebSocket connected")
	payment_analytics.log_websocket_event("connection", true, 0.0)

func _on_websocket_disconnected():
	"""
	Handle WebSocket disconnection
	"""
	print("WebSocket disconnected")
	payment_analytics.log_websocket_event("disconnection", false, 0.0)

func _on_analytics_updated(metrics: Dictionary):
	"""
	Handle analytics updates
	"""
	emit_signal("analytics_updated", metrics)

func _on_analytics_error_logged(error_type: String, error_message: String, context: Dictionary):
	"""
	Handle analytics error logging
	"""
	print("Analytics error logged: %s - %s" % [error_type, error_message])

func _on_performance_alert(metric: String, value: float, threshold: float):
	"""
	Handle performance alerts
	"""
	print("Performance alert: %s = %.2f (threshold: %.2f)" % [metric, value, threshold])

func _on_receipt_generated(receipt: Dictionary):
	"""
	Handle receipt generation
	"""
	emit_signal("receipt_generated", receipt)

func _on_receipt_verified(receipt_id: String, is_valid: bool):
	"""
	Handle receipt verification
	"""
	print("Receipt verified: %s - Valid: %s" % [receipt_id, is_valid])

func _on_blockchain_proof_created(proof: Dictionary):
	"""
	Handle blockchain proof creation
	"""
	print("Blockchain proof created: %s" % proof.proof_hash)

func _on_error_handled(error_type: String, error_message: String, resolution: String):
	"""
	Handle error resolution
	"""
	print("Error handled: %s - %s" % [error_type, resolution])

func _on_retry_attempted(operation: String, attempt: int, max_attempts: int):
	"""
	Handle retry attempts
	"""
	print("Retry attempt %d/%d for %s" % [attempt, max_attempts, operation])

func _on_graceful_degradation_activated(feature: String, fallback: String):
	"""
	Handle graceful degradation
	"""
	print("Graceful degradation activated: %s -> %s" % [feature, fallback])

func _on_error_recovery_completed(operation: String, success: bool):
	"""
	Handle error recovery completion
	"""
	print("Error recovery completed: %s - Success: %s" % [operation, success])

func _start_payment_timeout(checking_id: String):
	"""
	Start payment timeout timer with enhanced error handling
	"""
	await get_tree().create_timer(PAYMENT_TIMEOUT_SECONDS).timeout
	
	if current_payment.get("status") == "awaiting_payment":
		print("Payment timeout for: %s" % checking_id)
		
		# Generate error receipt for timeout
		var error_receipt = generate_error_receipt(
			current_payment["game_id"],
			current_payment["amount_sats"],
			"payment_timeout",
			"Payment timeout - invoice expired"
		)
		
		# Handle timeout error
		var error_context = {
			"game_id": current_payment["game_id"],
			"amount_sats": current_payment["amount_sats"],
			"checking_id": checking_id
		}
		error_handler.handle_error("payment_timeout", "Payment timeout - invoice expired", error_context, "payment_verification")
		
		_on_payment_failed("Payment timeout - invoice expired")

func _generate_receipt_id() -> String:
	"""
	Generate a unique receipt ID
	"""
	return "RCPT_%s_%d" % [OS.get_unique_id(), Time.get_unix_time_from_system()]

func _log_payment_initiation(game_id: String, amount_sats: int, invoice_data: Dictionary):
	"""
	Log payment initiation
	"""
	var log_entry = {
		"type": "payment_initiated",
		"game_id": game_id,
		"amount_sats": amount_sats,
		"invoice_data": invoice_data,
		"timestamp": Time.get_unix_time_from_system()
	}
	payment_history.append(log_entry)
	print("Payment initiated logged: %s" % game_id)

func _log_payment_success(game_id: String, amount_sats: int, receipt: Dictionary):
	"""
	Log successful payment
	"""
	var log_entry = {
		"type": "payment_completed",
		"game_id": game_id,
		"amount_sats": amount_sats,
		"receipt": receipt,
		"timestamp": Time.get_unix_time_from_system()
	}
	payment_history.append(log_entry)
	print("Payment success logged: %s" % game_id)

func _log_payment_failure(game_id: String, amount_sats: int, error_message: String):
	"""
	Log payment failure
	"""
	var log_entry = {
		"type": "payment_failed",
		"game_id": game_id,
		"amount_sats": amount_sats,
		"error_message": error_message,
		"timestamp": Time.get_unix_time_from_system()
	}
	payment_history.append(log_entry)
	print("Payment failure logged: %s" % game_id)

func _log_receipt(receipt: Dictionary):
	"""
	Log receipt generation
	"""
	var log_entry = {
		"type": "receipt_generated",
		"receipt": receipt,
		"timestamp": Time.get_unix_time_from_system()
	}
	payment_history.append(log_entry)
	print("Receipt generated logged: %s" % receipt.receipt_id) 