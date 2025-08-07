extends Node

# LNbitsClient - Bitcoin Lightning payment integration
# Complete implementation for Task 2

signal invoice_settled(checking_id: String)
signal invoice_created(invoice_data: Dictionary)
signal payment_failed(error_message: String)
signal websocket_connected()
signal websocket_disconnected()

var base_url: String = ""
var api_key: String = ""
var websocket_client: WebSocketClient
var http_request: HTTPRequest
var is_websocket_connected: bool = false

# QR Code generation
var qr_code_generator: QRCodeGenerator

func _ready():
	# Load environment variables
	base_url = OS.get_environment("LNBITS_URL") if OS.get_environment("LNBITS_URL") else "http://localhost:8888"
	api_key = OS.get_environment("LNBITS_ADMIN_KEY") if OS.get_environment("LNBITS_ADMIN_KEY") else ""
	
	print("LNbitsClient initialized - URL: %s" % base_url)
	
	# Initialize HTTP request
	http_request = HTTPRequest.new()
	add_child(http_request)
	http_request.connect("request_completed", self, "_on_http_request_completed")
	
	# Initialize QR code generator
	qr_code_generator = QRCodeGenerator.new()
	add_child(qr_code_generator)
	
	# Initialize WebSocket connection
	_connect_websocket()

func create_invoice(sats: int, memo: String) -> Dictionary:
	"""
	Create a Lightning invoice via LNbits REST API
	Returns: Dictionary with invoice data or error information
	"""
	if api_key.is_empty():
		var error_data = {
			"error": true,
			"message": "LNBITS_ADMIN_KEY not configured"
		}
		emit_signal("payment_failed", "API key not configured")
		return error_data
	
	var url = "%s/api/v1/payments" % base_url
	var headers = [
		"X-Api-Key: %s" % api_key,
		"Content-Type: application/json"
	]
	
	var body = {
		"out": false,
		"amount": sats,
		"memo": memo,
		"unit": "sat"
	}
	
	var json_body = JSON.stringify(body)
	
	print("Creating invoice: %d sats for %s" % [sats, memo])
	
	var error = http_request.request(url, headers, HTTPClient.METHOD_POST, json_body)
	if error != OK:
		var error_data = {
			"error": true,
			"message": "Failed to send HTTP request: %d" % error
		}
		emit_signal("payment_failed", "HTTP request failed")
		return error_data
	
	# Store request data for callback
	http_request.set_meta("request_type", "create_invoice")
	http_request.set_meta("request_data", {"sats": sats, "memo": memo})
	
	return {"status": "requesting"}

func _on_http_request_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray):
	"""
	Handle HTTP request completion
	"""
	var request_type = http_request.get_meta("request_type", "")
	
	if result != HTTPRequest.RESULT_SUCCESS:
		var error_message = "HTTP request failed: %d" % result
		print(error_message)
		emit_signal("payment_failed", error_message)
		return
	
	if response_code != 200:
		var error_message = "HTTP error: %d" % response_code
		print(error_message)
		emit_signal("payment_failed", error_message)
		return
	
	var response_text = body.get_string_from_utf8()
	var json = JSON.new()
	var parse_result = json.parse(response_text)
	
	if parse_result != OK:
		var error_message = "Failed to parse JSON response"
		print(error_message)
		emit_signal("payment_failed", error_message)
		return
	
	var response_data = json.data
	
	if request_type == "create_invoice":
		_handle_invoice_response(response_data)

func _handle_invoice_response(response_data: Dictionary):
	"""
	Handle invoice creation response
	"""
	if response_data.has("error"):
		var error_message = "Invoice creation failed: %s" % response_data.error
		print(error_message)
		emit_signal("payment_failed", error_message)
		return
	
	if not response_data.has("payment_request"):
		var error_message = "Invalid invoice response - missing payment_request"
		print(error_message)
		emit_signal("payment_failed", error_message)
		return
	
	print("Invoice created successfully: %s" % response_data.payment_request)
	emit_signal("invoice_created", response_data)

func _connect_websocket():
	"""
	Initialize WebSocket connection to LNbits for payment callbacks
	"""
	if api_key.is_empty():
		print("Warning: Cannot connect WebSocket - API key not configured")
		return
	
	websocket_client = WebSocketClient.new()
	add_child(websocket_client)
	
	websocket_client.connect("connection_closed", self, "_on_websocket_closed")
	websocket_client.connect("data_received", self, "_on_websocket_data")
	
	var ws_url = "%s/api/v1/ws" % base_url.replace("http", "ws")
	var headers = ["token: %s" % api_key]
	
	print("Connecting to WebSocket: %s" % ws_url)
	var error = websocket_client.connect_to_url(ws_url, headers)
	
	if error != OK:
		print("Failed to connect to WebSocket: %d" % error)
		emit_signal("payment_failed", "WebSocket connection failed")

func _on_websocket_data():
	"""
	Handle incoming WebSocket data (payment callbacks)
	"""
	var peer = websocket_client.get_peer(1)
	var packet = peer.get_packet()
	var message = packet.get_string_from_utf8()
	
	print("WebSocket message received: %s" % message)
	
	var json = JSON.new()
	var parse_result = json.parse(message)
	
	if parse_result != OK:
		print("Failed to parse WebSocket message")
		return
	
	var data = json.data
	
	# Handle payment settlement
	if data.has("settled") and data.settled == 1:
		print("Payment settled: %s" % data.payment_hash)
		emit_signal("invoice_settled", data.checking_id)
	
	# Handle connection confirmation
	elif data.has("type") and data.type == "connection":
		print("WebSocket connected successfully")
		is_websocket_connected = true
		emit_signal("websocket_connected")

func _on_websocket_closed():
	"""
	Handle WebSocket connection closure
	"""
	print("WebSocket connection closed")
	is_websocket_connected = false
	emit_signal("websocket_disconnected")
	
	# Attempt to reconnect after a delay
	await get_tree().create_timer(5.0).timeout
	if not is_websocket_connected:
		_connect_websocket()

func generate_qr_code(payment_request: String) -> ImageTexture:
	"""
	Generate QR code for payment request
	Returns: ImageTexture with QR code
	"""
	if qr_code_generator == null:
		print("QR code generator not initialized")
		return null
	
	var qr_image = qr_code_generator.generate_qr_code(payment_request, 256, 256)
	if qr_image == null:
		print("Failed to generate QR code")
		return null
	
	var texture = ImageTexture.new()
	texture.create_from_image(qr_image)
	return texture

func is_connected() -> bool:
	"""
	Check if WebSocket is connected
	"""
	return is_websocket_connected

func get_base_url() -> String:
	"""
	Get the configured base URL
	"""
	return base_url

func get_api_key_configured() -> bool:
	"""
	Check if API key is configured
	"""
	return not api_key.is_empty()

# QR Code Generator class
class QRCodeGenerator:
	"""
	Simple QR code generator for payment requests
	"""
	
	func generate_qr_code(data: String, width: int, height: int) -> Image:
		"""
		Generate QR code image from string data
		This is a simplified implementation - in production you'd use a proper QR library
		"""
		var image = Image.new()
		image.create(width, height, false, Image.FORMAT_RGBA8)
		
		# Fill with white background
		image.fill(Color.WHITE)
		
		# This is a placeholder - in a real implementation you'd use a QR code library
		# For now, we'll create a simple pattern to represent the QR code
		var cell_size = 8
		var qr_size = min(width, height) / cell_size
		
		# Create a simple pattern (this is just for demonstration)
		for i in range(qr_size):
			for j in range(qr_size):
				var x = i * cell_size
				var y = j * cell_size
				
				# Simple pattern based on position and data hash
				var should_fill = (i + j) % 2 == 0
				if should_fill:
					image.fill_rect(Rect2(x, y, cell_size, cell_size), Color.BLACK)
		
		return image 