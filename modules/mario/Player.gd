extends CharacterBody2D

# Mario Player Controller
# Handles player movement, jumping, collision detection, and enemy interactions

signal coin_collected()
signal enemy_defeated()
signal powerup_collected(powerup_type: String)
signal player_died()
signal level_completed()

# Movement settings
const SPEED = 300.0
const JUMP_VELOCITY = -400.0
const GRAVITY = 980.0

# Player state
var is_on_ground: bool = false
var can_jump: bool = true
var is_alive: bool = true
var powerup_state: String = "normal"  # normal, super, fire

# Animation and visual state
var facing_direction: int = 1  # 1 for right, -1 for left

func _ready():
	print("Mario Player initialized")

func _physics_process(delta):
	if not is_alive:
		return
	
	# Add gravity
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	
	# Handle jump
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		print("Jump!")
	
	# Handle horizontal movement
	var direction = Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
		facing_direction = direction
		# Update sprite direction
		scale.x = facing_direction
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	# Update ground state
	is_on_ground = is_on_floor()
	
	# Move the character
	move_and_slide()
	
	# Check for level completion
	_check_level_completion()
	
	# Handle falling off the level
	_check_fall_death()

func _check_level_completion():
	"""
	Check if player has reached the end of the level
	"""
	if global_position.x > 1000:  # End of level position
		emit_signal("level_completed")
		print("Level completed!")

func _check_fall_death():
	"""
	Check if player has fallen off the level
	"""
	if global_position.y > 700:  # Fall death threshold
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
	modulate = Color.RED
	await get_tree().create_timer(0.5).timeout
	modulate = Color.WHITE

func reset_state():
	"""
	Reset player state for respawn
	"""
	is_alive = true
	velocity = Vector2.ZERO
	powerup_state = "normal"
	modulate = Color.WHITE

func collect_coin():
	"""
	Handle coin collection
	"""
	emit_signal("coin_collected")
	print("Coin collected!")

func defeat_enemy():
	"""
	Handle enemy defeat
	"""
	emit_signal("enemy_defeated")
	print("Enemy defeated!")

func collect_powerup(powerup_type: String):
	"""
	Handle powerup collection
	"""
	powerup_state = powerup_type
	emit_signal("powerup_collected", powerup_type)
	print("Powerup collected: %s" % powerup_type)
	
	# Visual feedback based on powerup type
	match powerup_type:
		"mushroom":
			modulate = Color(1, 0.8, 0.6, 1)  # Orange tint
		"fire_flower":
			modulate = Color(1, 0.5, 0.5, 1)  # Red tint
		_:
			modulate = Color.WHITE

func _on_area_2d_body_entered(body):
	"""
	Handle collision with other bodies
	"""
	if not is_alive:
		return
	
	# Check if it's an enemy
	if body.has_method("is_enemy") and body.is_enemy():
		# Check if we're jumping on the enemy
		if velocity.y > 0 and global_position.y < body.global_position.y:
			# Defeat the enemy
			body.defeat()
			defeat_enemy()
			# Bounce off the enemy
			velocity.y = JUMP_VELOCITY * 0.7
		else:
			# Take damage
			die()
	
	# Check if it's a coin
	elif body.has_method("is_coin") and body.is_coin():
		body.collect()
		collect_coin()
	
	# Check if it's a powerup
	elif body.has_method("is_powerup") and body.is_powerup():
		var powerup_type = body.get_powerup_type()
		body.collect()
		collect_powerup(powerup_type)

func get_powerup_state() -> String:
	"""
	Get current powerup state
	"""
	return powerup_state

func is_alive() -> bool:
	"""
	Check if player is alive
	"""
	return is_alive 