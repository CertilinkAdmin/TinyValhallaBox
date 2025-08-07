class_name AssetManager
extends Node

# Asset Manager for game asset ownership using Ordinals
# Integrates OrdinalsClient with the game launcher

signal asset_inscribed(asset_id: String, inscription_id: String)
signal asset_verified(asset_id: String, owner_address: String)
signal asset_error(error_message: String)

var ordinals_client: OrdinalsClient
var owned_assets: Dictionary = {}  # asset_id -> inscription_data
var pending_inscriptions: Dictionary = {}  # asset_id -> inscription_data

func _ready():
	# Initialize OrdinalsClient
	ordinals_client = OrdinalsClient.new()
	add_child(ordinals_client)
	
	# Connect signals
	ordinals_client.connect("inscription_created", self, "_on_inscription_created")
	ordinals_client.connect("inscription_verified", self, "_on_inscription_verified")
	ordinals_client.connect("inscription_error", self, "_on_inscription_error")
	
	# Set to testnet for development
	ordinals_client.set_network("testnet")
	
	print("[ASSET] AssetManager initialized with OrdinalsClient")

# Inscribe a game asset (sprite, sound, etc.)
func inscribe_game_asset(asset_path: String, asset_name: String) -> String:
	print("[ASSET] Inscribing game asset: %s" % asset_name)
	
	# Load asset data
	var asset_data = _load_asset_data(asset_path)
	if asset_data.size() == 0:
		emit_signal("asset_error", "Failed to load asset: %s" % asset_path)
		return ""
	
	# Generate unique asset ID
	var asset_id = _generate_asset_id(asset_name, asset_data)
	
	# Determine MIME type
	var mime_type = _get_mime_type(asset_path)
	
	# Store pending inscription
	pending_inscriptions[asset_id] = {
		"name": asset_name,
		"path": asset_path,
		"mime_type": mime_type,
		"data": asset_data
	}
	
	# Start inscription process
	ordinals_client.inscribe_game_asset(asset_data, asset_name, mime_type)
	
	return asset_id

# Load asset data from file
func _load_asset_data(asset_path: String) -> PoolByteArray:
	var file = File.new()
	var error = file.open(asset_path, File.READ)
	
	if error != OK:
		print("[ASSET] Error loading asset: %s" % asset_path)
		return PoolByteArray()
	
	var data = file.get_buffer(file.get_len())
	file.close()
	
	print("[ASSET] Loaded asset: %s (%d bytes)" % [asset_path, data.size()])
	return data

# Generate unique asset ID
func _generate_asset_id(asset_name: String, asset_data: PoolByteArray) -> String:
	var hash = HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(asset_data)
	var hash_result = hash.finish()
	
	# Convert to hex string
	var hex_string = ""
	for byte in hash_result:
		hex_string += "%02x" % byte
	
	return asset_name.replace(" ", "_").to_lower() + "_" + hex_string.substr(0, 8)

# Get MIME type based on file extension
func _get_mime_type(file_path: String) -> String:
	var extension = file_path.get_extension().to_lower()
	
	match extension:
		"png":
			return "image/png"
		"jpg", "jpeg":
			return "image/jpeg"
		"gif":
			return "image/gif"
		"webp":
			return "image/webp"
		"mp3":
			return "audio/mpeg"
		"wav":
			return "audio/wav"
		"ogg":
			return "audio/ogg"
		"json":
			return "application/json"
		"txt":
			return "text/plain"
		_:
			return "application/octet-stream"

# Verify ownership of an asset
func verify_asset_ownership(asset_id: String) -> void:
	if not owned_assets.has(asset_id):
		emit_signal("asset_error", "Asset not found: %s" % asset_id)
		return
	
	var inscription_id = owned_assets[asset_id].inscription_id
	print("[ASSET] Verifying ownership for asset: %s (inscription: %s)" % [asset_id, inscription_id])
	
	ordinals_client.verify_inscription_ownership(inscription_id, "test_address")

# Get all owned assets
func get_owned_assets() -> Dictionary:
	return owned_assets

# Get asset details
func get_asset_details(asset_id: String) -> Dictionary:
	if owned_assets.has(asset_id):
		return owned_assets[asset_id]
	elif pending_inscriptions.has(asset_id):
		return pending_inscriptions[asset_id]
	else:
		return {}

# Check if asset is owned
func is_asset_owned(asset_id: String) -> bool:
	return owned_assets.has(asset_id)

# Check if asset is pending inscription
func is_asset_pending(asset_id: String) -> bool:
	return pending_inscriptions.has(asset_id)

# Handle inscription creation success
func _on_inscription_created(inscription_id: String, asset_name: String):
	print("[ASSET] ✓ Inscription created: %s for %s" % [inscription_id, asset_name])
	
	# Find the asset_id for this inscription
	var asset_id = ""
	for id in pending_inscriptions:
		if pending_inscriptions[id].name == asset_name:
			asset_id = id
			break
	
	if asset_id != "":
		# Move from pending to owned
		var asset_data = pending_inscriptions[asset_id]
		asset_data.inscription_id = inscription_id
		asset_data.inscribed_at = OS.get_unix_time()
		
		owned_assets[asset_id] = asset_data
		pending_inscriptions.erase(asset_id)
		
		emit_signal("asset_inscribed", asset_id, inscription_id)
	else:
		print("[ASSET] Warning: Could not find asset_id for inscription: %s" % inscription_id)

# Handle inscription verification success
func _on_inscription_verified(inscription_id: String, owner_address: String):
	print("[ASSET] ✓ Inscription verified: %s owned by %s" % [inscription_id, owner_address])
	
	# Find asset_id for this inscription
	var asset_id = ""
	for id in owned_assets:
		if owned_assets[id].inscription_id == inscription_id:
			asset_id = id
			break
	
	if asset_id != "":
		owned_assets[asset_id].verified = true
		owned_assets[asset_id].owner_address = owner_address
		emit_signal("asset_verified", asset_id, owner_address)
	else:
		print("[ASSET] Warning: Could not find asset_id for verification: %s" % inscription_id)

# Handle inscription errors
func _on_inscription_error(error_message: String, error_code: int):
	print("[ASSET] ✗ Inscription error: %s (code: %d)" % [error_message, error_code])
	emit_signal("asset_error", error_message)

# Set network (testnet/mainnet)
func set_network(network: String) -> void:
	ordinals_client.set_network(network)

# Get current network
func get_current_network() -> String:
	return ordinals_client.get_current_network()

# Enable/disable L402 payments
func set_l402_enabled(enabled: bool) -> void:
	ordinals_client.set_l402_enabled(enabled)

# Check if L402 is enabled
func is_l402_enabled() -> bool:
	return ordinals_client.is_l402_enabled() 