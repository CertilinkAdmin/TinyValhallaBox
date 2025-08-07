extends Control

# Main launcher with AssetManager integration
# Integrates with https://jobu.world for asset display

onready var paywall := LNbitsClient.new()
onready var asset_manager := AssetManager.new()
var selected_game_id := ""

# UI elements
onready var game_grid := $GameGrid
onready var payment_modal := $PaymentModal
onready var asset_display := $AssetDisplay
onready var qr_code := $PaymentModal/QRCode
onready var status_label := $PaymentModal/StatusLabel

func _ready():
	# Add AssetManager to scene tree
	add_child(asset_manager)
	
	# Connect payment signals
	paywall.connect("invoice_settled", self, "_unlock_game")
	
	# Connect asset signals
	asset_manager.connect("asset_inscribed", self, "_on_asset_inscribed")
	asset_manager.connect("asset_verified", self, "_on_asset_verified")
	asset_manager.connect("asset_error", self, "_on_asset_error")
	
	# Initialize UI
	_setup_game_grid()
	_setup_asset_display()
	
	print("[LAUNCHER] Launcher initialized with AssetManager integration")

func _setup_game_grid():
	# Create game cards for each module
	var games = [
		{"id": "mario", "title": "Mario", "description": "Side-scrolling platformer", "icon": "res://assets/icons/mario.png"},
		{"id": "zelda", "title": "Zelda", "description": "Top-down action-RPG", "icon": "res://assets/icons/zelda.png"},
		{"id": "paperboy", "title": "Paperboy", "description": "Isometric delivery runner", "icon": "res://assets/icons/paperboy.png"},
		{"id": "contra", "title": "Contra", "description": "Run-and-gun shooter", "icon": "res://assets/icons/contra.png"},
		{"id": "tekken", "title": "Tekken", "description": "2½-D fighter", "icon": "res://assets/icons/tekken.png"}
	]
	
	for game in games:
		var card = _create_game_card(game)
		game_grid.add_child(card)

func _create_game_card(game_data: Dictionary) -> Control:
	var card = VBoxContainer.new()
	card.set_custom_minimum_size(Vector2(200, 150))
	
	# Game icon
	var icon = TextureRect.new()
	icon.texture = load(game_data.icon) if ResourceLoader.exists(game_data.icon) else null
	icon.set_custom_minimum_size(Vector2(64, 64))
	icon.expand = true
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	
	# Game title
	var title = Label.new()
	title.text = game_data.title
	title.align = Label.ALIGN_CENTER
	
	# Play button
	var play_button = Button.new()
	play_button.text = "Play (100 sats)"
	play_button.connect("pressed", self, "_on_game_button_pressed", [game_data.id])
	
	card.add_child(icon)
	card.add_child(title)
	card.add_child(play_button)
	
	return card

func _setup_asset_display():
	# Create asset display section
	var asset_section = VBoxContainer.new()
	asset_section.name = "AssetSection"
	
	var asset_title = Label.new()
	asset_title.text = "Your Bitcoin Assets"
	asset_title.add_color_override("font_color", Color(1, 1, 0))
	
	var asset_list = VBoxContainer.new()
	asset_list.name = "AssetList"
	
	asset_section.add_child(asset_title)
	asset_section.add_child(asset_list)
	
	asset_display.add_child(asset_section)
	
	# Update asset display
	_update_asset_display()

func _update_asset_display():
	var asset_list = asset_display.get_node("AssetSection/AssetList")
	
	# Clear existing assets
	for child in asset_list.get_children():
		child.queue_free()
	
	# Get owned assets
	var owned_assets = asset_manager.get_owned_assets()
	
	if owned_assets.size() == 0:
		var no_assets_label = Label.new()
		no_assets_label.text = "No assets owned yet. Play games to earn Bitcoin assets!"
		no_assets_label.align = Label.ALIGN_CENTER
		asset_list.add_child(no_assets_label)
	else:
		for asset_id in owned_assets:
			var asset_card = _create_asset_card(asset_id, owned_assets[asset_id])
			asset_list.add_child(asset_card)

func _create_asset_card(asset_id: String, asset_data: Dictionary) -> Control:
	var card = HBoxContainer.new()
	card.set_custom_minimum_size(Vector2(300, 60))
	
	# Asset icon
	var icon = TextureRect.new()
	icon.set_custom_minimum_size(Vector2(40, 40))
	icon.texture = load(asset_data.path) if ResourceLoader.exists(asset_data.path) else null
	icon.expand = true
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	
	# Asset info
	var info = VBoxContainer.new()
	var name_label = Label.new()
	name_label.text = asset_data.name
	var id_label = Label.new()
	id_label.text = "ID: " + asset_id
	id_label.add_color_override("font_color", Color(0.7, 0.7, 0.7))
	
	info.add_child(name_label)
	info.add_child(id_label)
	
	# Verify button
	var verify_button = Button.new()
	verify_button.text = "Verify"
	verify_button.connect("pressed", self, "_on_verify_asset_pressed", [asset_id])
	
	card.add_child(icon)
	card.add_child(info)
	card.add_child(verify_button)
	
	return card

func _on_game_button_pressed(game_id: String):
	selected_game_id = game_id
	print("[LAUNCHER] Game selected: %s" % game_id)
	
	# Create payment invoice
	var invoice = paywall.create_invoice(100, "%s:%s" % [game_id, OS.get_unique_id()])
	if invoice.has("payment_request"):
		# Display QR code
		qr_code.texture = _generate_qr_code(invoice.payment_request)
		status_label.text = "Scan QR code to pay 100 sats"
		payment_modal.show()
	else:
		status_label.text = "Payment failed"
		payment_modal.show()

func _unlock_game(checking_id: String):
	print("[LAUNCHER] Unlocking %s for user" % selected_game_id)
	payment_modal.hide()
	
	# Load game module
	var scene_path = "res://modules/%s/Main.tscn" % selected_game_id
	if ResourceLoader.exists(scene_path):
		var scene = load(scene_path).instance()
		get_tree().change_scene_to(scene)
	else:
		print("[LAUNCHER] Error: Scene not found: %s" % scene_path)

func _on_asset_inscribed(asset_id: String, inscription_id: String):
	print("[LAUNCHER] Asset inscribed: %s" % asset_id)
	_update_asset_display()
	
	# Show notification
	_show_notification("Asset inscribed successfully!", Color(0, 1, 0))

func _on_asset_verified(asset_id: String, owner_address: String):
	print("[LAUNCHER] Asset verified: %s" % asset_id)
	_update_asset_display()
	
	# Show notification
	_show_notification("Asset ownership verified!", Color(0, 1, 0))

func _on_asset_error(error_message: String):
	print("[LAUNCHER] Asset error: %s" % error_message)
	
	# Show error notification
	_show_notification("Asset error: " + error_message, Color(1, 0, 0))

func _on_verify_asset_pressed(asset_id: String):
	print("[LAUNCHER] Verifying asset: %s" % asset_id)
	asset_manager.verify_asset_ownership(asset_id)

func _generate_qr_code(data: String) -> Texture:
	# Simple QR code generation (you might want to use a proper QR library)
	var qr_texture = ImageTexture.new()
	var qr_image = Image.new()
	qr_image.create(256, 256, false, Image.FORMAT_RGBA8)
	
	# Create a simple placeholder QR code
	for x in range(256):
		for y in range(256):
			var color = Color.WHITE
			if (x < 10 or x > 246 or y < 10 or y > 246) and (x < 50 or x > 206 or y < 50 or y > 206):
				color = Color.BLACK
			qr_image.set_pixel(x, y, color)
	
	qr_texture.create_from_image(qr_image)
	return qr_texture

func _show_notification(message: String, color: Color):
	# Create notification popup
	var notification = Label.new()
	notification.text = message
	notification.add_color_override("font_color", color)
	notification.rect_position = Vector2(10, 10)
	notification.rect_size = Vector2(300, 40)
	
	add_child(notification)
	
	# Remove after 3 seconds
	yield(get_tree().create_timer(3.0), "timeout")
	notification.queue_free()

# Web integration functions for jobu.world
func get_web_asset_data() -> Dictionary:
	"""Get asset data for web integration"""
	var owned_assets = asset_manager.get_owned_assets()
	var web_data = {
		"assets": [],
		"total_assets": owned_assets.size(),
		"network": asset_manager.get_current_network()
	}
	
	for asset_id in owned_assets:
		var asset = owned_assets[asset_id]
		web_data.assets.append({
			"id": asset_id,
			"name": asset.name,
			"inscription_id": asset.get("inscription_id", ""),
			"verified": asset.get("verified", false),
			"inscribed_at": asset.get("inscribed_at", 0)
		})
	
	return web_data

func inscribe_asset_for_web(asset_path: String, asset_name: String) -> String:
	"""Inscribe asset for web integration"""
	return asset_manager.inscribe_game_asset(asset_path, asset_name) 