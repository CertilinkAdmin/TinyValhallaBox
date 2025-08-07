extends Node2D

# Mario Game Manager
# Handles game state, scoring, and integration with launcher payment system

signal game_completed(score: int)
signal game_over()
signal score_updated(new_score: int)

var player: CharacterBody2D
var camera: Camera2D
var score: int = 0
var lives: int = 3
var game_active: bool = true
var level_completed: bool = false

# Game settings
const SCORE_PER_COIN = 100
const SCORE_PER_ENEMY = 200
const SCORE_PER_POWERUP = 500
const LIVES_START = 3

func _ready():
	print("Mario Game Manager initialized")
	
	# Get references to important nodes
	player = get_node("Player")
	camera = get_node("Camera2D")
	
	# Initialize game state
	score = 0
	lives = LIVES_START
	game_active = true
	level_completed = false
	
	# Update UI
	_update_ui()
	
	# Connect to player signals
	if player:
		player.connect("coin_collected", _on_coin_collected)
		player.connect("enemy_defeated", _on_enemy_defeated)
		player.connect("powerup_collected", _on_powerup_collected)
		player.connect("player_died", _on_player_died)
		player.connect("level_completed", _on_level_completed)

func _process(delta):
	if not game_active:
		return
	
	# Update camera to follow player
	if player and camera:
		var target_position = player.global_position
		camera.global_position = Vector2(target_position.x, camera.global_position.y)
		
		# Keep camera within level bounds
		camera.global_position.x = clamp(camera.global_position.x, 576, 1000)

func add_score(points: int):
	"""
	Add points to the current score
	"""
	score += points
	emit_signal("score_updated", score)
	_update_ui()
	print("Score updated: %d (+%d)" % [score, points])

func lose_life():
	"""
	Handle player losing a life
	"""
	lives -= 1
	_update_ui()
	print("Life lost. Lives remaining: %d" % lives)
	
	if lives <= 0:
		_game_over()
	else:
		_respawn_player()

func _game_over():
	"""
	Handle game over state
	"""
	game_active = false
	print("Game Over! Final score: %d" % score)
	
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
		player.global_position = Vector2(100, 300)
		player.reset_state()

func _update_ui():
	"""
	Update the UI elements with current game state
	"""
	var score_label = get_node("UI/Score")
	var lives_label = get_node("UI/Lives")
	
	if score_label:
		score_label.text = "Score: %d" % score
	
	if lives_label:
		lives_label.text = "Lives: %d" % lives

func _on_coin_collected():
	"""
	Handle coin collection
	"""
	add_score(SCORE_PER_COIN)
	print("Coin collected! +%d points" % SCORE_PER_COIN)

func _on_enemy_defeated():
	"""
	Handle enemy defeat
	"""
	add_score(SCORE_PER_ENEMY)
	print("Enemy defeated! +%d points" % SCORE_PER_ENEMY)

func _on_powerup_collected(powerup_type: String):
	"""
	Handle powerup collection
	"""
	add_score(SCORE_PER_POWERUP)
	print("Powerup collected: %s! +%d points" % [powerup_type, SCORE_PER_POWERUP])

func _on_player_died():
	"""
	Handle player death
	"""
	lose_life()

func _on_level_completed():
	"""
	Handle level completion
	"""
	if not level_completed:
		level_completed = true
		game_active = false
		print("Level completed! Final score: %d" % score)
		emit_signal("game_completed", score)

func get_final_score() -> int:
	"""
	Get the final score for the game
	"""
	return score

func is_game_active() -> bool:
	"""
	Check if the game is currently active
	"""
	return game_active

func restart_game():
	"""
	Restart the game with fresh state
	"""
	score = 0
	lives = LIVES_START
	game_active = true
	level_completed = false
	
	# Reset player
	if player:
		player.global_position = Vector2(100, 300)
		player.reset_state()
	
	# Hide game over UI
	var game_over_label = get_node("UI/GameOver")
	if game_over_label:
		game_over_label.visible = false
	
	_update_ui()
	print("Game restarted") 