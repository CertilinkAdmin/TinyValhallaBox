class_name SpriteExtractor
extends Node

# Sprite Extractor for Ordinal collections
# Integrates OOAPI bridge to extract sprites for game skins
# Based on tinyapi_index.html functionality

signal sprite_extracted(sprite_id: String, sprite_data: Dictionary, sprite_image: String)
signal sprite_error(error_message: String, inscription_id: String)
signal collection_loaded(collection_id: String, sprite_count: int)

const OOAPI_BRIDGE_ID = "3bbeb3898b9c0223d03e6f4fc0227c4308d7eda20a81fb899f2e5d4caf44d358i0"
const ORDINALS_BASE_URL = "https://ordinals.com/content/"

var http_request: HTTPRequest
var current_collection: String = ""
var extracted_sprites: Dictionary = {}  # sprite_id -> sprite_data

func _ready():
	http_request = HTTPRequest.new()
	add_child(http_request)
	http_request.connect("request_completed", self, "_on_request_completed")

# Extract sprites from a specific Ordinal inscription
func extract_sprite_from_inscription(inscription_id: String) -> void:
	print("[SPRITE_EXTRACTOR] Extracting sprite from inscription: ", inscription_id)
	
	# Create the iframe URL for the inscription
	var iframe_url = ORDINALS_BASE_URL + inscription_id
	
	# Load the OOAPI bridge script
	_load_ooapi_bridge(inscription_id, iframe_url)

# Extract sprites from a collection of inscriptions
func extract_sprites_from_collection(collection_inscriptions: Array) -> void:
	print("[SPRITE_EXTRACTOR] Extracting sprites from collection with ", collection_inscriptions.size(), " inscriptions")
	
	current_collection = "collection_" + str(Time.get_unix_time_from_system())
	
	for inscription_id in collection_inscriptions:
		extract_sprite_from_inscription(inscription_id)
	
	emit_signal("collection_loaded", current_collection, collection_inscriptions.size())

# Load the OOAPI bridge and extract sprite data
func _load_ooapi_bridge(inscription_id: String, iframe_url: String) -> void:
	# In Godot, we'll need to use HTTP requests to fetch the content
	# and then parse it for sprite data
	
	var request_url = ORDINALS_BASE_URL + inscription_id
	http_request.request(request_url)

# Handle the HTTP request completion
func _on_request_completed(result: int, response_code: int, headers: PoolStringArray, body: PoolByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		emit_signal("sprite_error", "Failed to fetch inscription content", "")
		return
	
	var content = body.get_string_from_utf8()
	
	# Parse the content for sprite data
	# This is a simplified version - in practice, you'd need to parse the actual Ordinal content
	_parse_sprite_data(content)

# Parse sprite data from the inscription content
func _parse_sprite_data(content: String) -> void:
	# This is a placeholder implementation
	# In practice, you'd need to parse the actual Ordinal content format
	
	var sprite_data = {
		"type": "sprite",
		"width": 32,
		"height": 32,
		"data": content,  # This would be the actual sprite data
		"format": "png"
	}
	
	var sprite_id = "sprite_" + str(Time.get_unix_time_from_system())
	extracted_sprites[sprite_id] = sprite_data
	
	emit_signal("sprite_extracted", sprite_id, sprite_data, content)

# Convert extracted sprite to game skin format
func convert_sprite_to_skin(sprite_id: String) -> Dictionary:
	if not extracted_sprites.has(sprite_id):
		return {}
	
	var sprite_data = extracted_sprites[sprite_id]
	
	# Convert to game skin format
	var skin_data = {
		"id": sprite_id,
		"name": "Skin from " + sprite_id,
		"sprite_data": sprite_data,
		"type": "player_skin",
		"created_at": Time.get_unix_time_from_system()
	}
	
	return skin_data

# Get all extracted sprites
func get_extracted_sprites() -> Dictionary:
	return extracted_sprites

# Clear extracted sprites
func clear_sprites() -> void:
	extracted_sprites.clear()
	print("[SPRITE_EXTRACTOR] Cleared all extracted sprites")

# Export sprite data for use in games
func export_sprite_data(sprite_id: String) -> String:
	if not extracted_sprites.has(sprite_id):
		return ""
	
	var sprite_data = extracted_sprites[sprite_id]
	return sprite_data.get("data", "")

# Get sprite metadata
func get_sprite_metadata(sprite_id: String) -> Dictionary:
	if not extracted_sprites.has(sprite_id):
		return {}
	
	return extracted_sprites[sprite_id] 