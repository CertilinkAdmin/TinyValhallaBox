extends Node2D

# Tekken Game Manager
# Handles Castagne plugin integration, character selection, fighting mechanics, and integration with launcher payment system

signal game_completed(score: int)
signal game_over()
signal round_won(winner: String)
signal character_selected(character_name: String)
signal health_updated(player_health: int, opponent_health: int)
signal score_updated(new_score: int)

var player: CharacterBody2D
var opponent: CharacterBody2D
var camera: Camera2D
var score: int = 0
var current_round: int = 1
var max_rounds: int = 3
var player_health: int = 100
var opponent_health: int = 100
var selected_character: String = ""
var game_active: bool = true
var round_active: bool = false

# Castagne plugin integration
var castagne_engine: Node
var castagne_loaded: bool = false

# Game settings
const SCORE_PER_ROUND = 100
const SCORE_PER_HIT = 10
const MAX_HEALTH = 100

func _ready():
	print("Tekken Game Manager initialized")
	
	# Get references to important nodes
	player = get_node("Player")
	opponent = get_node("Opponent")
	camera = get_node("Camera2D")
	
	# Initialize Castagne plugin
	_initialize_castagne()
	
	# Initialize game state
	_update_ui()
	
	# Connect player signals
	if player:
		player.connect("attack_landed", _on_attack_landed)
		player.connect("character_selected", _on_character_selected)
		player.connect("player_died", _on_player_died)

func _initialize_castagne():
	"""
	Initialize Castagne plugin for fighting game mechanics
	"""
	print("Initializing Castagne plugin...")
	
	# Check if Castagne plugin is available
	if Engine.has_singleton("Castagne"):
		castagne_engine = Engine.get_singleton("Castagne")
		castagne_loaded = true
		print("Castagne plugin loaded successfully")
	else:
		print("Castagne plugin not available, using fallback fighting mechanics")
		castagne_loaded = false

func _process(delta):
	if not game_active or not round_active:
		return
	
	# Update Castagne engine if available
	if castagne_loaded and castagne_engine:
		castagne_engine.update(delta)
	
	# Check for round completion
	_check_round_completion()

func add_score(points: int):
	score += points
	emit_signal("score_updated", score)
	_update_ui()
	print("Score updated: %d (+%d)" % [score, points])

func select_character(character_name: String):
	selected_character = character_name
	emit_signal("character_selected", character_name)
	_update_ui()
	print("Character selected: %s" % character_name)
	
	# Hide character selection panel
	var selection_panel = get_node("CharacterSelection/SelectionPanel")
	if selection_panel:
		selection_panel.visible = false
	
	# Start the round
	_start_round()

func _start_round():
	"""
	Start a new round
	"""
	round_active = true
	player_health = MAX_HEALTH
	opponent_health = MAX_HEALTH
	_update_ui()
	print("Round %d started!" % current_round)

func _check_round_completion():
	"""
	Check if round is completed
	"""
	if player_health <= 0:
		_end_round("opponent")
	elif opponent_health <= 0:
		_end_round("player")

func _end_round(winner: String):
	"""
	End the current round
	"""
	round_active = false
	print("Round %d ended! Winner: %s" % [current_round, winner])
	emit_signal("round_won", winner)
	
	if winner == "player":
		add_score(SCORE_PER_ROUND)
		current_round += 1
		if current_round > max_rounds:
			_complete_game()
		else:
			_start_round()
	else:
		_game_over()

func _complete_game():
	"""
	Complete the entire game
	"""
	game_active = false
	print("Game completed! Final score: %d" % score)
	emit_signal("game_completed", score)

func _game_over():
	"""
	Handle game over
	"""
	game_active = false
	print("Game Over! Final score: %d" % score)
	emit_signal("game_over")
	
	# Show game over UI
	var game_over_label = get_node("UI/GameOver")
	if game_over_label:
		game_over_label.visible = true

func take_damage(target: String, damage: int):
	"""
	Apply damage to specified target
	"""
	if target == "player":
		player_health = max(player_health - damage, 0)
	elif target == "opponent":
		opponent_health = max(opponent_health - damage, 0)
	
	emit_signal("health_updated", player_health, opponent_health)
	_update_ui()
	print("%s took %d damage! Health: %d" % [target, damage, player_health if target == "player" else opponent_health])

func _update_ui():
	"""
	Update all UI elements
	"""
	var player_health_bar = get_node("UI/HealthBars/PlayerHealth")
	var opponent_health_bar = get_node("UI/HealthBars/OpponentHealth")
	var round_label = get_node("UI/RoundInfo")
	var score_label = get_node("UI/Score")
	
	if player_health_bar:
		player_health_bar.value = player_health
	if opponent_health_bar:
		opponent_health_bar.value = opponent_health
	if round_label:
		round_label.text = "Round %d" % current_round
	if score_label:
		score_label.text = "Score: %d" % score

func _on_attack_landed(target: String, damage: int):
	"""
	Handle successful attack
	"""
	take_damage(target, damage)
	add_score(SCORE_PER_HIT)

func _on_character_selected(character_name: String):
	"""
	Handle character selection
	"""
	select_character(character_name)

func _on_player_died():
	"""
	Handle player death
	"""
	_end_round("opponent")

func get_final_score() -> int:
	return score

func is_game_active() -> bool:
	return game_active

func get_selected_character() -> String:
	return selected_character

func is_castagne_loaded() -> bool:
	return castagne_loaded 