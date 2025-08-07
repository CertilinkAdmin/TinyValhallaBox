extends Node

# Payment Analytics System - Comprehensive tracking and analytics for Lightning payments
# Part of Task 11: Complete Lightning payment flow with error handling

signal analytics_updated(metrics: Dictionary)
signal error_logged(error_type: String, error_message: String, context: Dictionary)
signal performance_alert(metric: String, value: float, threshold: float)

var analytics_data: Dictionary = {
	"total_payments": 0,
	"successful_payments": 0,
	"failed_payments": 0,
	"total_volume_sats": 0,
	"average_payment_time": 0.0,
	"error_counts": {},
	"performance_metrics": {},
	"payment_methods": {},
	"game_analytics": {}
}

var error_log: Array = []
var performance_log: Array = []
var start_time: float = 0.0

# Performance thresholds
const PAYMENT_TIMEOUT_THRESHOLD = 300.0  # 5 minutes
const ERROR_RATE_THRESHOLD = 0.1  # 10% error rate
const RESPONSE_TIME_THRESHOLD = 5000.0  # 5 seconds

func _ready():
	start_time = Time.get_unix_time_from_system()
	print("Payment Analytics initialized")

func log_payment_initiated(game_id: String, amount_sats: int, payment_method: String = "lightning"):
	"""
	Log payment initiation
	"""
	analytics_data.total_payments += 1
	
	if not analytics_data.game_analytics.has(game_id):
		analytics_data.game_analytics[game_id] = {
			"total_payments": 0,
			"successful_payments": 0,
			"failed_payments": 0,
			"total_volume_sats": 0,
			"average_payment_time": 0.0
		}
	
	analytics_data.game_analytics[game_id].total_payments += 1
	analytics_data.game_analytics[game_id].total_volume_sats += amount_sats
	
	if not analytics_data.payment_methods.has(payment_method):
		analytics_data.payment_methods[payment_method] = {
			"total_payments": 0,
			"successful_payments": 0,
			"failed_payments": 0,
			"total_volume_sats": 0
		}
	
	analytics_data.payment_methods[payment_method].total_payments += 1
	analytics_data.payment_methods[payment_method].total_volume_sats += amount_sats
	
	analytics_data.total_volume_sats += amount_sats
	
	var log_entry = {
		"timestamp": Time.get_unix_time_from_system(),
		"type": "payment_initiated",
		"game_id": game_id,
		"amount_sats": amount_sats,
		"payment_method": payment_method
	}
	
	performance_log.append(log_entry)
	_emit_analytics_updated()

func log_payment_success(game_id: String, amount_sats: int, payment_time: float, payment_method: String = "lightning"):
	"""
	Log successful payment
	"""
	analytics_data.successful_payments += 1
	
	if analytics_data.game_analytics.has(game_id):
		analytics_data.game_analytics[game_id].successful_payments += 1
		analytics_data.game_analytics[game_id].average_payment_time = _calculate_average_payment_time(game_id, payment_time)
	
	if analytics_data.payment_methods.has(payment_method):
		analytics_data.payment_methods[payment_method].successful_payments += 1
	
	# Update overall average payment time
	analytics_data.average_payment_time = _calculate_overall_average_payment_time(payment_time)
	
	var log_entry = {
		"timestamp": Time.get_unix_time_from_system(),
		"type": "payment_success",
		"game_id": game_id,
		"amount_sats": amount_sats,
		"payment_time": payment_time,
		"payment_method": payment_method
	}
	
	performance_log.append(log_entry)
	_check_performance_alerts(payment_time)
	_emit_analytics_updated()

func log_payment_failure(game_id: String, amount_sats: int, error_type: String, error_message: String, payment_method: String = "lightning"):
	"""
	Log payment failure
	"""
	analytics_data.failed_payments += 1
	
	if not analytics_data.error_counts.has(error_type):
		analytics_data.error_counts[error_type] = 0
	analytics_data.error_counts[error_type] += 1
	
	if analytics_data.game_analytics.has(game_id):
		analytics_data.game_analytics[game_id].failed_payments += 1
	
	if analytics_data.payment_methods.has(payment_method):
		analytics_data.payment_methods[payment_method].failed_payments += 1
	
	var error_context = {
		"game_id": game_id,
		"amount_sats": amount_sats,
		"payment_method": payment_method,
		"timestamp": Time.get_unix_time_from_system()
	}
	
	error_log.append({
		"timestamp": Time.get_unix_time_from_system(),
		"error_type": error_type,
		"error_message": error_message,
		"context": error_context
	})
	
	emit_signal("error_logged", error_type, error_message, error_context)
	_check_error_rate_alerts()
	_emit_analytics_updated()

func log_websocket_event(event_type: String, success: bool, response_time: float = 0.0):
	"""
	Log WebSocket connection events
	"""
	var log_entry = {
		"timestamp": Time.get_unix_time_from_system(),
		"type": "websocket_event",
		"event_type": event_type,
		"success": success,
		"response_time": response_time
	}
	
	performance_log.append(log_entry)
	
	if not success:
		log_payment_failure("system", 0, "websocket_error", "WebSocket %s failed" % event_type, "lightning")
	
	_check_performance_alerts(response_time)

func log_api_request(request_type: String, success: bool, response_time: float, error_message: String = ""):
	"""
	Log API request performance
	"""
	var log_entry = {
		"timestamp": Time.get_unix_time_from_system(),
		"type": "api_request",
		"request_type": request_type,
		"success": success,
		"response_time": response_time,
		"error_message": error_message
	}
	
	performance_log.append(log_entry)
	
	if not success:
		log_payment_failure("system", 0, "api_error", "API %s failed: %s" % [request_type, error_message], "lightning")
	
	_check_performance_alerts(response_time)

func get_analytics_summary() -> Dictionary:
	"""
	Get comprehensive analytics summary
	"""
	var success_rate = 0.0
	if analytics_data.total_payments > 0:
		success_rate = float(analytics_data.successful_payments) / float(analytics_data.total_payments)
	
	var error_rate = 0.0
	if analytics_data.total_payments > 0:
		error_rate = float(analytics_data.failed_payments) / float(analytics_data.total_payments)
	
	return {
		"summary": {
			"total_payments": analytics_data.total_payments,
			"successful_payments": analytics_data.successful_payments,
			"failed_payments": analytics_data.failed_payments,
			"success_rate": success_rate,
			"error_rate": error_rate,
			"total_volume_sats": analytics_data.total_volume_sats,
			"average_payment_time": analytics_data.average_payment_time,
			"uptime_seconds": Time.get_unix_time_from_system() - start_time
		},
		"error_breakdown": analytics_data.error_counts,
		"game_analytics": analytics_data.game_analytics,
		"payment_methods": analytics_data.payment_methods,
		"recent_errors": _get_recent_errors(10),
		"recent_performance": _get_recent_performance(10)
	}

func get_error_log() -> Array:
	"""
	Get complete error log
	"""
	return error_log

func get_performance_log() -> Array:
	"""
	Get complete performance log
	"""
	return performance_log

func clear_analytics():
	"""
	Clear all analytics data (for testing)
	"""
	analytics_data = {
		"total_payments": 0,
		"successful_payments": 0,
		"failed_payments": 0,
		"total_volume_sats": 0,
		"average_payment_time": 0.0,
		"error_counts": {},
		"performance_metrics": {},
		"payment_methods": {},
		"game_analytics": {}
	}
	error_log.clear()
	performance_log.clear()
	start_time = Time.get_unix_time_from_system()
	print("Analytics data cleared")

func _calculate_average_payment_time(game_id: String, new_payment_time: float) -> float:
	"""
	Calculate average payment time for a specific game
	"""
	var game_data = analytics_data.game_analytics[game_id]
	var total_payments = game_data.successful_payments
	
	if total_payments <= 1:
		return new_payment_time
	
	var current_average = game_data.average_payment_time
	var new_average = ((current_average * (total_payments - 1)) + new_payment_time) / total_payments
	return new_average

func _calculate_overall_average_payment_time(new_payment_time: float) -> float:
	"""
	Calculate overall average payment time
	"""
	var total_successful = analytics_data.successful_payments
	
	if total_successful <= 1:
		return new_payment_time
	
	var current_average = analytics_data.average_payment_time
	var new_average = ((current_average * (total_successful - 1)) + new_payment_time) / total_successful
	return new_average

func _check_performance_alerts(response_time: float):
	"""
	Check for performance alerts
	"""
	if response_time > RESPONSE_TIME_THRESHOLD:
		emit_signal("performance_alert", "response_time", response_time, RESPONSE_TIME_THRESHOLD)

func _check_error_rate_alerts():
	"""
	Check for error rate alerts
	"""
	var error_rate = 0.0
	if analytics_data.total_payments > 0:
		error_rate = float(analytics_data.failed_payments) / float(analytics_data.total_payments)
	
	if error_rate > ERROR_RATE_THRESHOLD:
		emit_signal("performance_alert", "error_rate", error_rate, ERROR_RATE_THRESHOLD)

func _get_recent_errors(count: int) -> Array:
	"""
	Get recent error entries
	"""
	var recent_errors = []
	var start_index = max(0, error_log.size() - count)
	
	for i in range(start_index, error_log.size()):
		recent_errors.append(error_log[i])
	
	return recent_errors

func _get_recent_performance(count: int) -> Array:
	"""
	Get recent performance entries
	"""
	var recent_performance = []
	var start_index = max(0, performance_log.size() - count)
	
	for i in range(start_index, performance_log.size()):
		recent_performance.append(performance_log[i])
	
	return recent_performance

func _emit_analytics_updated():
	"""
	Emit analytics updated signal
	"""
	emit_signal("analytics_updated", get_analytics_summary()) 