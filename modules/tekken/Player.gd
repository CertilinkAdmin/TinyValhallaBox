extends CharacterBody2D

# Tekken Player Controller
# Handles Castagne plugin integration, fighting mechanics, and character selection

signal attack_landed(target: String, damage: int)
signal character_selected(character_name: String)
signal player_died()
signal special_move_executed(move_name: String)

# Movement settings
const SPEED = 150.0
const ATTACK_COOLDOWN = 0.5
const SPECIAL_COOLDOWN = 2.0

# Player state
var is_alive: bool = true
var can_attack: bool = true
var can_special: bool = true
var attack_cooldown_timer: float = 0.0
var special_cooldown_timer: float = 0.0
var selected_character: String = ""
var facing_direction: Vector2 = Vector2.RIGHT
var opponent: CharacterBody2D

# Castagne integration
var castagne_loaded: bool = false
var castagne_engine: Node

func _ready():
	print("Tekken Player initialized")
	
	# Get opponent reference
	opponent = get_node("../Opponent")
	
	# Initialize Castagne if available
	_initialize_castagne()
	
	# Connect character selection buttons
	_connect_character_buttons()

func _initialize_castagne():
	"""
	Initialize Castagne plugin for fighting mechanics
	"""
	if Engine.has_singleton("Castagne"):
		castagne_engine = Engine.get_singleton("Castagne")
		castagne_loaded = true
		print("Castagne plugin loaded for player")
	else:
		print("Using fallback fighting mechanics")

func _connect_character_buttons():
	"""
	Connect character selection buttons
	"""
	var character1 = get_node("../CharacterSelection/SelectionPanel/Character1")
	var character2 = get_node("../CharacterSelection/SelectionPanel/Character2")
	var character3 = get_node("../CharacterSelection/SelectionPanel/Character3")
	
	if character1:
		character1.pressed.connect(_on_character1_selected)
	if character2:
		character2.pressed.connect(_on_character2_selected)
	if character3:
		character3.pressed.connect(_on_character3_selected)

func _physics_process(delta):
	if not is_alive:
		return
	
	# Handle attack cooldowns
	if not can_attack:
		attack_cooldown_timer -= delta
		if attack_cooldown_timer <= 0:
			can_attack = true
	
	if not can_special:
		special_cooldown_timer -= delta
		if special_cooldown_timer <= 0:
			can_special = true
	
	# Handle movement
	var direction = Input.get_axis("ui_left", "ui_right")
	if direction != 0:
		velocity.x = direction * SPEED
		facing_direction = Vector2(direction, 0)
		# Update sprite direction
		scale.x = 1 if direction >= 0 else -1
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	# Move the character
	move_and_slide()
	
	# Handle attacks
	if Input.is_action_just_pressed("ui_accept") and can_attack:
		_punch()
	
	if Input.is_action_just_pressed("ui_select") and can_attack:
		_kick()
	
	if Input.is_action_just_pressed("ui_focus_next") and can_special:
		_special_move()
	
	# Check for opponent proximity
	_check_opponent_proximity()

func _punch():
	"""
	Execute punch attack
	"""
	if not can_attack:
		return
	
	can_attack = false
	attack_cooldown_timer = ATTACK_COOLDOWN
	print("Punch attack!")
	
	# Visual feedback
	modulate = Color.YELLOW
	await get_tree().create_timer(0.1).timeout
	modulate = Color.WHITE
	
	# Check if opponent is in range
	if _is_opponent_in_range():
		_land_attack("opponent", 15)

func _kick():
	"""
	Execute kick attack
	"""
	if not can_attack:
		return
	
	can_attack = false
	attack_cooldown_timer = ATTACK_COOLDOWN
	print("Kick attack!")
	
	# Visual feedback
	modulate = Color.ORANGE
	await get_tree().create_timer(0.1).timeout
	modulate = Color.WHITE
	
	# Check if opponent is in range
	if _is_opponent_in_range():
		_land_attack("opponent", 25)

func _special_move():
	"""
	Execute special move based on character
	"""
	if not can_special:
		return
	
	can_special = false
	special_cooldown_timer = SPECIAL_COOLDOWN
	print("Special move!")
	
	# Visual feedback
	modulate = Color.RED
	await get_tree().create_timer(0.2).timeout
	modulate = Color.WHITE
	
	# Check if opponent is in range
	if _is_opponent_in_range():
		var damage = _get_special_damage()
		_land_attack("opponent", damage)
		emit_signal("special_move_executed", selected_character)

func _get_special_damage() -> int:
	"""
	Get special move damage based on character
	"""
	match selected_character:
		"Kazuya":
			return 40
		"Paul":
			return 35
		"King":
			return 45
		_:
			return 30

func _is_opponent_in_range() -> bool:
	"""
	Check if opponent is within attack range
	"""
	if not opponent:
		return false
	
	var distance = global_position.distance_to(opponent.global_position)
	return distance < 100.0

func _land_attack(target: String, damage: int):
	"""
	Land an attack on the target
	"""
	emit_signal("attack_landed", target, damage)
	print("Attack landed on %s for %d damage!" % [target, damage])

func _check_opponent_proximity():
	"""
	Check if opponent is close enough for attacks
	"""
	if _is_opponent_in_range():
		# Visual feedback for proximity
		modulate = Color.CYAN
	else:
		modulate = Color.WHITE

func _on_character1_selected():
	"""
	Handle Kazuya selection
	"""
	selected_character = "Kazuya"
	emit_signal("character_selected", selected_character)
	print("Kazuya selected!")

func _on_character2_selected():
	"""
	Handle Paul selection
	"""
	selected_character = "Paul"
	emit_signal("character_selected", selected_character)
	print("Paul selected!")

func _on_character3_selected():
	"""
	Handle King selection
	"""
	selected_character = "King"
	emit_signal("character_selected", selected_character)
	print("King selected!")

func take_damage(damage: int):
	"""
	Take damage from opponent
	"""
	if not is_alive:
		return
	
	print("Player took %d damage!" % damage)
	
	# Visual feedback
	modulate = Color.RED
	await get_tree().create_timer(0.3).timeout
	modulate = Color.WHITE
	
	# Check for death
	if damage >= 100:
		die()

func die():
	"""
	Handle player death
	"""
	if not is_alive:
		return
	
	is_alive = false
	print("Player died!")
	emit_signal("player_died")
	
	# Visual feedback
	modulate = Color.DARK_RED
	await get_tree().create_timer(1.0).timeout
	modulate = Color.WHITE

func reset_state():
	"""
	Reset player state for new round
	"""
	is_alive = true
	velocity = Vector2.ZERO
	can_attack = true
	can_special = true
	attack_cooldown_timer = 0.0
	special_cooldown_timer = 0.0
	modulate = Color.WHITE

func get_selected_character() -> String:
	return selected_character

func is_alive() -> bool:
	return is_alive

func is_castagne_loaded() -> bool:
	return castagne_loaded 