class_name OrdinalsClient
extends Node

# OrdinalsBot API integration using L402 Lightning payments
# Based on https://www.npmjs.com/package/ordinalsbot

signal inscription_created(inscription_id: String, asset_name: String)
signal inscription_verified(inscription_id: String, owner_address: String)
signal inscription_error(error_message: String, error_code: int)

const ORDINALS_BOT_BASE_URL = "https://ordinalsbot.ln.sulu.sh"
const TESTNET_URL = "https://testnet.ordinalsbot.ln.sulu.sh"

var http_request: HTTPRequest
var websocket_client: WebSocketClient
var is_connected: bool = false
var current_network: String = "testnet"  # testnet, mainnet, signet

# L402 Lightning payment configuration
var l402_enabled: bool = true
var lightning_client: LNbitsClient  # Reference to existing Lightning client

func _ready():
	http_request = HTTPRequest.new()
	add_child(http_request)
	http_request.connect("request_completed", self, "_on_http_request_completed")
	
	# Get reference to existing Lightning client
	lightning_client = get_node("/root/LNbitsClient") if has_node("/root/LNbitsClient") else null

func _exit_tree():
	if websocket_client:
		websocket_client.disconnect("connection_closed", self, "_on_ws_closed")
		websocket_client.disconnect("data_received", self, "_on_ws_data")

# Create a new inscription for a game asset
func inscribe_game_asset(asset_data: PoolByteArray, asset_name: String, asset_type: String = "image/png") -> void:
	print("[ORDINALS] Creating inscription for asset: %s" % asset_name)
	
	var base64_data = Marshalls.raw_to_base64(asset_data)
	var data_url = "data:%s;base64,%s" % [asset_type, base64_data]
	
	var inscription_data = {
		"files": [{
			"size": asset_data.size(),
			"type": asset_type,
			"name": asset_name,
			"dataURL": data_url
		}],
		"lowPostage": true,
		"receiveAddress": "",  # Will be set by OrdinalsBot
		"fee": 11  # Default fee rate
	}
	
	# Use L402 Lightning payment for API access
	_create_inscription_with_l402(inscription_data)

# Create inscription using L402 Lightning payment
func _create_inscription_with_l402(inscription_data: Dictionary) -> void:
	if not lightning_client:
		emit_signal("inscription_error", "Lightning client not available", -1)
		return
	
	# Create Lightning invoice for L402 payment (5 sats for 5 API calls)
	var invoice = await lightning_client.create_invoice(5, "ordinalsbot:l402")
	if not invoice.has("payment_request"):
		emit_signal("inscription_error", "Failed to create Lightning invoice", -2)
		return
	
	print("[ORDINALS] Created L402 Lightning invoice: %s" % invoice.payment_request)
	
	# Wait for payment to be settled
	var payment_completed = false
	var payment_timeout = 300  # 5 minutes timeout
	
	while not payment_completed and payment_timeout > 0:
		await get_tree().create_timer(1.0).timeout
		payment_timeout -= 1
		
		# Check if payment is settled
		if lightning_client.is_payment_settled(invoice.payment_hash):
			payment_completed = true
	
	if not payment_completed:
		emit_signal("inscription_error", "L402 payment timeout", -3)
		return
	
	# Now make the inscription API call
	_make_inscription_request(inscription_data, invoice.payment_hash)

# Make the actual inscription API request
func _make_inscription_request(inscription_data: Dictionary, payment_hash: String) -> void:
	var url = TESTNET_URL + "/inscription/create-order" if current_network == "testnet" else ORDINALS_BOT_BASE_URL + "/inscription/create-order"
	
	var headers = [
		"Content-Type: application/json",
		"Authorization: L402 %s" % payment_hash
	]
	
	var body = JSON.print(inscription_data)
	
	print("[ORDINALS] Making inscription request to: %s" % url)
	var error = http_request.request(url, headers, HTTPClient.METHOD_POST, body)
	
	if error != OK:
		emit_signal("inscription_error", "Failed to send inscription request", error)

# Handle HTTP request completion
func _on_http_request_completed(result: int, response_code: int, headers: PoolStringArray, body: PoolByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		emit_signal("inscription_error", "HTTP request failed", result)
		return
	
	var response = JSON.parse(body.get_string_from_utf8()).result
	
	if response_code == 200:
		if response.has("inscription_id"):
			print("[ORDINALS] Inscription created successfully: %s" % response.inscription_id)
			emit_signal("inscription_created", response.inscription_id, response.get("asset_name", "unknown"))
		else:
			emit_signal("inscription_error", "Invalid response format", response_code)
	else:
		var error_msg = response.get("error", "Unknown error") if response else "HTTP %d" % response_code
		emit_signal("inscription_error", error_msg, response_code)

# Verify inscription ownership
func verify_inscription_ownership(inscription_id: String, expected_owner: String) -> void:
	print("[ORDINALS] Verifying ownership for inscription: %s" % inscription_id)
	
	var url = TESTNET_URL + "/inscription/%s" % inscription_id if current_network == "testnet" else ORDINALS_BOT_BASE_URL + "/inscription/%s" % inscription_id
	
	var headers = ["Content-Type: application/json"]
	
	var error = http_request.request(url, headers, HTTPClient.METHOD_GET)
	
	if error != OK:
		emit_signal("inscription_error", "Failed to verify inscription", error)

# Get inscription details
func get_inscription_details(inscription_id: String) -> Dictionary:
	var url = TESTNET_URL + "/inscription/%s" % inscription_id if current_network == "testnet" else ORDINALS_BOT_BASE_URL + "/inscription/%s" % inscription_id
	
	var headers = ["Content-Type: application/json"]
	
	var error = http_request.request(url, headers, HTTPClient.METHOD_GET)
	
	if error != OK:
		return {"error": "Failed to get inscription details"}
	
	# This would need to be handled in _on_http_request_completed
	# For now, return empty dict
	return {}

# Set network (testnet/mainnet)
func set_network(network: String) -> void:
	if network in ["testnet", "mainnet", "signet"]:
		current_network = network
		print("[ORDINALS] Network set to: %s" % current_network)
	else:
		push_error("[ORDINALS] Invalid network: %s" % network)

# Enable/disable L402 payments
func set_l402_enabled(enabled: bool) -> void:
	l402_enabled = enabled
	print("[ORDINALS] L402 payments %s" % ("enabled" if enabled else "disabled"))

# Get current network
func get_current_network() -> String:
	return current_network

# Check if L402 is enabled
func is_l402_enabled() -> bool:
	return l402_enabled 