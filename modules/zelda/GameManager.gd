extends Node2D

# Zelda Game Manager
# Handles game state, health system, and integration with launcher payment system

signal game_completed(rupees: int)
signal game_over()
signal health_updated(new_health: int)
signal rupees_updated(new_rupees: int)

var player: CharacterBody2D
var camera: Camera2D
var health: int = 3
var max_health: int = 3
var rupees: int = 0
var game_active: bool = true
var level_completed: bool = false

# Game settings
const RUPEES_PER_COLLECTION = 10
const HEALTH_PER_HEART = 1
const MAX_HEALTH = 3

func _ready():
	print("Zelda Game Manager initialized")
	
	# Get references to important nodes
	player = get_node("Player")
	camera = get_node("Camera2D")
	
	# Initialize game state
	health = MAX_HEALTH
	max_health = MAX_HEALTH
	rupees = 0
	game_active = true
	level_completed = false
	
	# Update UI
	_update_ui()
	
	# Connect to player signals
	if player:
		player.connect("enemy_defeated", _on_enemy_defeated)
		player.connect("item_collected", _on_item_collected)
		player.connect("player_damaged", _on_player_damaged)
		player.connect("level_completed", _on_level_completed)

func _process(delta):
	if not game_active:
		return
	
	# Update camera to follow player
	if player and camera:
		var target_position = player.global_position
		camera.global_position = target_position

func add_rupees(amount: int):
	"""
	Add rupees to the current count
	"""
	rupees += amount
	emit_signal("rupees_updated", rupees)
	_update_ui()
	print("Rupees updated: %d (+%d)" % [rupees, amount])

func heal_player(amount: int):
	"""
	Heal the player
	"""
	health = min(health + amount, max_health)
	emit_signal("health_updated", health)
	_update_ui()
	print("Player healed: %d (Health: %d)" % [amount, health])

func damage_player(amount: int):
	"""
	Damage the player
	"""
	health = max(health - amount, 0)
	emit_signal("health_updated", health)
	_update_ui()
	print("Player damaged: %d (Health: %d)" % [amount, health])
	
	if health <= 0:
		_game_over()

func _game_over():
	"""
	Handle game over state
	"""
	game_active = false
	print("Game Over! Final rupees: %d" % rupees)
	
	# Show game over UI
	var game_over_label = get_node("UI/GameOver")
	if game_over_label:
		game_over_label.visible = true
	
	emit_signal("game_over")

func _respawn_player():
	"""
	Respawn the player at the start position
	"""
	if player:
		player.global_position = Vector2(576, 324)
		player.reset_state()

func _update_ui():
	"""
	Update the UI elements with current game state
	"""
	var health_label = get_node("UI/Health")
	var rupees_label = get_node("UI/Rupees")
	
	if health_label:
		health_label.text = "Health: %d" % health
	
	if rupees_label:
		rupees_label.text = "Rupees: %d" % rupees

func _on_enemy_defeated():
	"""
	Handle enemy defeat
	"""
	add_rupees(RUPEES_PER_COLLECTION)
	print("Enemy defeated! +%d rupees" % RUPEES_PER_COLLECTION)

func _on_item_collected(item_type: String):
	"""
	Handle item collection
	"""
	match item_type:
		"heart":
			heal_player(HEALTH_PER_HEART)
			print("Heart collected! +%d health" % HEALTH_PER_HEART)
		"rupee":
			add_rupees(RUPEES_PER_COLLECTION)
			print("Rupee collected! +%d rupees" % RUPEES_PER_COLLECTION)

func _on_player_damaged(amount: int):
	"""
	Handle player taking damage
	"""
	damage_player(amount)

func _on_level_completed():
	"""
	Handle level completion
	"""
	if not level_completed:
		level_completed = true
		game_active = false
		print("Level completed! Final rupees: %d" % rupees)
		emit_signal("game_completed", rupees)

func get_final_rupees() -> int:
	"""
	Get the final rupee count for the game
	"""
	return rupees

func is_game_active() -> bool:
	"""
	Check if the game is currently active
	"""
	return game_active

func restart_game():
	"""
	Restart the game with fresh state
	"""
	health = MAX_HEALTH
	max_health = MAX_HEALTH
	rupees = 0
	game_active = true
	level_completed = false
	
	# Reset player
	if player:
		player.global_position = Vector2(576, 324)
		player.reset_state()
	
	# Hide game over UI
	var game_over_label = get_node("UI/GameOver")
	if game_over_label:
		game_over_label.visible = false
	
	_update_ui()
	print("Game restarted") 