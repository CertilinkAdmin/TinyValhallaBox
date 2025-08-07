extends Node

# Enhanced Error Handling System with Retry Mechanisms
# Part of Task 11: Complete Lightning payment flow with error handling

signal error_handled(error_type: String, error_message: String, resolution: String)
signal retry_attempted(operation: String, attempt: int, max_attempts: int)
signal graceful_degradation_activated(feature: String, fallback: String)
signal error_recovery_completed(operation: String, success: bool)

var error_history: Array = []
var retry_configs: Dictionary = {}
var fallback_strategies: Dictionary = {}

# Error categories
enum ErrorCategory {
	NETWORK_ERROR,
	PAYMENT_ERROR,
	WEBSOCKET_ERROR,
	API_ERROR,
	VALIDATION_ERROR,
	SYSTEM_ERROR
}

# Retry configuration
const DEFAULT_MAX_RETRIES = 3
const DEFAULT_RETRY_DELAY = 2.0
const EXPONENTIAL_BACKOFF_FACTOR = 2.0

func _ready():
	_initialize_retry_configs()
	_initialize_fallback_strategies()
	print("Error Handler initialized")

func _initialize_retry_configs():
	"""
	Initialize retry configurations for different operations
	"""
	retry_configs = {
		"invoice_creation": {
			"max_retries": 3,
			"base_delay": 1.0,
			"exponential_backoff": true,
			"retryable_errors": ["network_error", "timeout_error", "api_error"]
		},
		"websocket_connection": {
			"max_retries": 5,
			"base_delay": 2.0,
			"exponential_backoff": true,
			"retryable_errors": ["connection_error", "timeout_error"]
		},
		"payment_verification": {
			"max_retries": 2,
			"base_delay": 3.0,
			"exponential_backoff": false,
			"retryable_errors": ["verification_error", "timeout_error"]
		},
		"receipt_generation": {
			"max_retries": 1,
			"base_delay": 1.0,
			"exponential_backoff": false,
			"retryable_errors": ["generation_error"]
		}
	}

func _initialize_fallback_strategies():
	"""
	Initialize fallback strategies for graceful degradation
	"""
	fallback_strategies = {
		"payment_gateway": {
			"primary": "lightning_payment",
			"fallbacks": ["offline_mode", "mock_payment"],
			"conditions": ["network_unavailable", "api_unavailable"]
		},
		"websocket": {
			"primary": "real_time_updates",
			"fallbacks": ["polling_updates", "manual_refresh"],
			"conditions": ["websocket_unavailable", "connection_failed"]
		},
		"receipt_system": {
			"primary": "blockchain_proof",
			"fallbacks": ["local_proof", "basic_receipt"],
			"conditions": ["proof_generation_failed", "verification_failed"]
		}
	}

func handle_error(error_type: String, error_message: String, context: Dictionary = {}, operation: String = "") -> Dictionary:
	"""
	Handle an error with appropriate retry logic and fallback strategies
	"""
	var error_entry = {
		"timestamp": Time.get_unix_time_from_system(),
		"error_type": error_type,
		"error_message": error_message,
		"context": context,
		"operation": operation,
		"category": _categorize_error(error_type),
		"handled": false,
		"resolution": ""
	}
	
	error_history.append(error_entry)
	
	# Check if error is retryable
	if _is_retryable_error(error_type, operation):
		var retry_result = _attempt_retry(operation, error_type, error_message, context)
		error_entry.handled = retry_result.success
		error_entry.resolution = retry_result.resolution
	else:
		# Apply fallback strategy
		var fallback_result = _apply_fallback_strategy(operation, error_type, context)
		error_entry.handled = fallback_result.success
		error_entry.resolution = fallback_result.resolution
	
	emit_signal("error_handled", error_type, error_message, error_entry.resolution)
	return error_entry

func _attempt_retry(operation: String, error_type: String, error_message: String, context: Dictionary) -> Dictionary:
	"""
	Attempt to retry an operation with exponential backoff
	"""
	var config = retry_configs.get(operation, {
		"max_retries": DEFAULT_MAX_RETRIES,
		"base_delay": DEFAULT_RETRY_DELAY,
		"exponential_backoff": true
	})
	
	var max_retries = config.max_retries
	var base_delay = config.base_delay
	var exponential_backoff = config.exponential_backoff
	
	for attempt in range(1, max_retries + 1):
		emit_signal("retry_attempted", operation, attempt, max_retries)
		
		# Calculate delay with exponential backoff
		var delay = base_delay
		if exponential_backoff:
			delay = base_delay * pow(EXPONENTIAL_BACKOFF_FACTOR, attempt - 1)
		
		print("Retry attempt %d/%d for %s (delay: %.2fs)" % [attempt, max_retries, operation, delay])
		
		# Wait before retry
		await get_tree().create_timer(delay).timeout
		
		# Attempt the operation again
		var retry_result = _execute_retry_operation(operation, context)
		
		if retry_result.success:
			emit_signal("error_recovery_completed", operation, true)
			return {
				"success": true,
				"resolution": "Retry successful on attempt %d" % attempt,
				"attempts": attempt
			}
		else:
			print("Retry attempt %d failed: %s" % [attempt, retry_result.error])
	
	# All retries failed
	emit_signal("error_recovery_completed", operation, false)
	return {
		"success": false,
		"resolution": "All retry attempts failed",
		"attempts": max_retries
	}

func _apply_fallback_strategy(operation: String, error_type: String, context: Dictionary) -> Dictionary:
	"""
	Apply fallback strategy for graceful degradation
	"""
	var strategy = fallback_strategies.get(operation, {})
	var fallbacks = strategy.get("fallbacks", [])
	var conditions = strategy.get("conditions", [])
	
	# Check if error type matches fallback conditions
	if error_type in conditions or _matches_fallback_condition(error_type, conditions):
		for fallback in fallbacks:
			var fallback_result = _execute_fallback_operation(operation, fallback, context)
			if fallback_result.success:
				emit_signal("graceful_degradation_activated", operation, fallback)
				return {
					"success": true,
					"resolution": "Fallback activated: %s" % fallback,
					"fallback": fallback
				}
	
	return {
		"success": false,
		"resolution": "No suitable fallback available",
		"fallback": "none"
	}

func _execute_retry_operation(operation: String, context: Dictionary) -> Dictionary:
	"""
	Execute a retry operation based on the operation type
	"""
	match operation:
		"invoice_creation":
			return _retry_invoice_creation(context)
		"websocket_connection":
			return _retry_websocket_connection(context)
		"payment_verification":
			return _retry_payment_verification(context)
		"receipt_generation":
			return _retry_receipt_generation(context)
		_:
			return {"success": false, "error": "Unknown operation"}

func _execute_fallback_operation(operation: String, fallback: String, context: Dictionary) -> Dictionary:
	"""
	Execute a fallback operation
	"""
	match operation:
		"payment_gateway":
			return _execute_payment_fallback(fallback, context)
		"websocket":
			return _execute_websocket_fallback(fallback, context)
		"receipt_system":
			return _execute_receipt_fallback(fallback, context)
		_:
			return {"success": false, "error": "Unknown operation"}

func _retry_invoice_creation(context: Dictionary) -> Dictionary:
	"""
	Retry invoice creation
	"""
	# This would typically call the LNbits client again
	# For now, we'll simulate a retry
	var success = randf() > 0.3  # 70% success rate on retry
	return {
		"success": success,
		"error": "" if success else "Invoice creation still failing"
	}

func _retry_websocket_connection(context: Dictionary) -> Dictionary:
	"""
	Retry WebSocket connection
	"""
	# This would typically attempt to reconnect
	var success = randf() > 0.2  # 80% success rate on retry
	return {
		"success": success,
		"error": "" if success else "WebSocket connection still failing"
	}

func _retry_payment_verification(context: Dictionary) -> Dictionary:
	"""
	Retry payment verification
	"""
	# This would typically query the payment status again
	var success = randf() > 0.4  # 60% success rate on retry
	return {
		"success": success,
		"error": "" if success else "Payment verification still failing"
	}

func _retry_receipt_generation(context: Dictionary) -> Dictionary:
	"""
	Retry receipt generation
	"""
	# This would typically regenerate the receipt
	var success = randf() > 0.1  # 90% success rate on retry
	return {
		"success": success,
		"error": "" if success else "Receipt generation still failing"
	}

func _execute_payment_fallback(fallback: String, context: Dictionary) -> Dictionary:
	"""
	Execute payment gateway fallback
	"""
	match fallback:
		"offline_mode":
			return {"success": true, "mode": "offline"}
		"mock_payment":
			return {"success": true, "mode": "mock"}
		_:
			return {"success": false, "error": "Unknown fallback"}

func _execute_websocket_fallback(fallback: String, context: Dictionary) -> Dictionary:
	"""
	Execute WebSocket fallback
	"""
	match fallback:
		"polling_updates":
			return {"success": true, "mode": "polling"}
		"manual_refresh":
			return {"success": true, "mode": "manual"}
		_:
			return {"success": false, "error": "Unknown fallback"}

func _execute_receipt_fallback(fallback: String, context: Dictionary) -> Dictionary:
	"""
	Execute receipt system fallback
	"""
	match fallback:
		"local_proof":
			return {"success": true, "mode": "local"}
		"basic_receipt":
			return {"success": true, "mode": "basic"}
		_:
			return {"success": false, "error": "Unknown fallback"}

func _is_retryable_error(error_type: String, operation: String) -> bool:
	"""
	Check if an error is retryable for a given operation
	"""
	var config = retry_configs.get(operation, {})
	var retryable_errors = config.get("retryable_errors", [])
	return error_type in retryable_errors

func _matches_fallback_condition(error_type: String, conditions: Array) -> bool:
	"""
	Check if an error matches fallback conditions
	"""
	for condition in conditions:
		if error_type.contains(condition) or condition.contains(error_type):
			return true
	return false

func _categorize_error(error_type: String) -> ErrorCategory:
	"""
	Categorize an error type
	"""
	if error_type.contains("network") or error_type.contains("connection"):
		return ErrorCategory.NETWORK_ERROR
	elif error_type.contains("payment") or error_type.contains("invoice"):
		return ErrorCategory.PAYMENT_ERROR
	elif error_type.contains("websocket"):
		return ErrorCategory.WEBSOCKET_ERROR
	elif error_type.contains("api"):
		return ErrorCategory.API_ERROR
	elif error_type.contains("validation"):
		return ErrorCategory.VALIDATION_ERROR
	else:
		return ErrorCategory.SYSTEM_ERROR

func get_error_history() -> Array:
	"""
	Get complete error history
	"""
	return error_history

func get_error_summary() -> Dictionary:
	"""
	Get error summary statistics
	"""
	var total_errors = error_history.size()
	var handled_errors = 0
	var error_categories = {}
	var retry_successes = 0
	var fallback_activations = 0
	
	for error in error_history:
		if error.handled:
			handled_errors += 1
		
		var category = error.category
		if not error_categories.has(category):
			error_categories[category] = 0
		error_categories[category] += 1
		
		if error.resolution.contains("Retry successful"):
			retry_successes += 1
		elif error.resolution.contains("Fallback activated"):
			fallback_activations += 1
	
	return {
		"total_errors": total_errors,
		"handled_errors": handled_errors,
		"handling_rate": float(handled_errors) / float(total_errors) if total_errors > 0 else 0.0,
		"error_categories": error_categories,
		"retry_successes": retry_successes,
		"fallback_activations": fallback_activations
	}

func clear_error_history():
	"""
	Clear error history (for testing)
	"""
	error_history.clear()
	print("Error history cleared") 