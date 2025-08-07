extends Node2D

# Contra Game Manager
# Handles game state, enemy spawning, weapon systems, and integration with launcher payment system

signal game_completed(score: int)
signal game_over()
signal enemy_defeated(enemy_id: String)
signal weapon_upgraded(weapon_type: String)
signal score_updated(new_score: int)

var player: CharacterBody2D
var camera: Camera2D
var score: int = 0
var lives: int = 3
var current_weapon: String = "basic"
var game_active: bool = true
var level_completed: bool = false
var enemies_defeated: int = 0
var total_enemies: int = 2

# Game settings
const SCORE_PER_ENEMY = 100
const SCORE_PER_POWERUP = 50
const MAX_LIVES = 3

func _ready():
	print("Contra Game Manager initialized")
	
	# Get references to important nodes
	player = get_node("Player")
	camera = get_node("Camera2D")
	
	# Initialize game state
	_update_ui()
	
	# Connect player signals
	if player:
		player.connect("enemy_defeated", _on_enemy_defeated)
		player.connect("powerup_collected", _on_powerup_collected)
		player.connect("player_died", _on_player_died)

func _process(delta):
	if not game_active:
		return
	
	# Camera follows player horizontally
	if player and camera:
		var target_position = player.global_position
		camera.global_position = Vector2(target_position.x, camera.global_position.y)

func add_score(points: int):
	score += points
	emit_signal("score_updated", score)
	_update_ui()
	print("Score updated: %d (+%d)" % [score, points])

func defeat_enemy(enemy_id: String):
	enemies_defeated += 1
	add_score(SCORE_PER_ENEMY)
	emit_signal("enemy_defeated", enemy_id)
	_update_ui()
	print("Enemy defeated! Enemies: %d/%d" % [enemies_defeated, total_enemies])
	
	if enemies_defeated >= total_enemies:
		_complete_level()

func collect_powerup(powerup_type: String):
	add_score(SCORE_PER_POWERUP)
	_upgrade_weapon(powerup_type)
	emit_signal("weapon_upgraded", powerup_type)
	_update_ui()
	print("Powerup collected: %s" % powerup_type)

func lose_life():
	lives = max(lives - 1, 0)
	_update_ui()
	print("Life lost! Lives remaining: %d" % lives)
	
	if lives <= 0:
		_game_over()
	else:
		_respawn_player()

func _upgrade_weapon(weapon_type: String):
	current_weapon = weapon_type
	_update_ui()
	print("Weapon upgraded to: %s" % weapon_type)

func _complete_level():
	game_active = false
	level_completed = true
	print("Level completed! Final score: %d" % score)
	emit_signal("game_completed", score)

func _game_over():
	game_active = false
	print("Game Over! Final score: %d" % score)
	emit_signal("game_over")
	
	# Show game over UI
	var game_over_label = get_node("UI/GameOver")
	if game_over_label:
		game_over_label.visible = true

func _respawn_player():
	if player:
		player.reset_state()
		player.global_position = Vector2(100, 324)

func _update_ui():
	var score_label = get_node("UI/Score")
	var lives_label = get_node("UI/Lives")
	var weapon_label = get_node("UI/Weapon")
	
	if score_label:
		score_label.text = "Score: %d" % score
	if lives_label:
		lives_label.text = "Lives: %d" % lives
	if weapon_label:
		weapon_label.text = "Weapon: %s" % current_weapon.capitalize()

func _on_enemy_defeated(enemy_id: String):
	defeat_enemy(enemy_id)

func _on_powerup_collected(powerup_type: String):
	collect_powerup(powerup_type)

func _on_player_died():
	lose_life()

func get_final_score() -> int:
	return score

func is_game_active() -> bool:
	return game_active

func get_current_weapon() -> String:
	return current_weapon 