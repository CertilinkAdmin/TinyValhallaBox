extends CharacterBody2D

# Contra Player Controller
# Handles run-and-gun movement, shooting mechanics, and weapon systems

signal enemy_defeated(enemy_id: String)
signal powerup_collected(powerup_type: String)
signal player_died()
signal bullet_fired()

# Movement settings
const SPEED = 200.0
const JUMP_VELOCITY = -400.0
const GRAVITY = 980.0
const SHOOT_COOLDOWN = 0.3

# Player state
var is_alive: bool = true
var can_shoot: bool = true
var shoot_cooldown_timer: float = 0.0
var current_weapon: String = "basic"
var facing_direction: Vector2 = Vector2.RIGHT

func _ready():
	print("Contra Player initialized")

func _physics_process(delta):
	if not is_alive:
		return
	
	# Handle shoot cooldown
	if not can_shoot:
		shoot_cooldown_timer -= delta
		if shoot_cooldown_timer <= 0:
			can_shoot = true
	
	# Add gravity
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	
	# Handle jump
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	# Handle horizontal movement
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
	
	# Handle shooting
	if Input.is_action_pressed("ui_select") and can_shoot:
		_shoot()
	
	# Check for fall death
	_check_fall_death()

func _shoot():
	"""
	Shoot based on current weapon
	"""
	if not can_shoot:
		return
	
	can_shoot = false
	shoot_cooldown_timer = SHOOT_COOLDOWN
	print("Shooting with %s weapon!" % current_weapon)
	
	# Visual feedback
	modulate = Color.YELLOW
	await get_tree().create_timer(0.1).timeout
	modulate = Color.WHITE
	
	emit_signal("bullet_fired")
	
	# Check for enemy hits
	_check_enemy_hits()

func _check_enemy_hits():
	"""
	Check if bullets hit enemies
	"""
	var enemies = get_tree().get_nodes_in_group("enemies")
	var hit_enemy = null
	var closest_distance = 200.0  # Bullet range
	
	for enemy in enemies:
		var distance = global_position.distance_to(enemy.global_position)
		if distance < closest_distance:
			# Check if enemy is in front of player
			var direction_to_enemy = (enemy.global_position - global_position).normalized()
			var dot_product = facing_direction.dot(direction_to_enemy)
			
			if dot_product > 0:  # Enemy is in front
				closest_distance = distance
				hit_enemy = enemy
	
	if hit_enemy:
		_defeat_enemy(hit_enemy)

func _defeat_enemy(enemy):
	"""
	Defeat an enemy
	"""
	emit_signal("enemy_defeated", enemy.name)
	print("Enemy defeated: %s" % enemy.name)
	
	# Visual feedback
	modulate = Color.GREEN
	await get_tree().create_timer(0.2).timeout
	modulate = Color.WHITE
	
	# Remove enemy
	enemy.queue_free()

func _check_fall_death():
	"""
	Check if player fell off the level
	"""
	if global_position.y > 700:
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
	can_shoot = true
	shoot_cooldown_timer = 0.0
	modulate = Color.WHITE

func upgrade_weapon(weapon_type: String):
	"""
	Upgrade player weapon
	"""
	current_weapon = weapon_type
	print("Weapon upgraded to: %s" % weapon_type)

func _on_area_2d_body_entered(body):
	"""
	Handle collision with powerups and enemies
	"""
	if not is_alive:
		return
	
	# Check if it's a powerup
	if body.has_method("is_powerup") and body.is_powerup():
		_collect_powerup(body)
	
	# Check if it's an enemy
	if body.has_method("is_enemy") and body.is_enemy():
		_take_damage_from_enemy(body)

func _collect_powerup(powerup):
	"""
	Collect a powerup
	"""
	var powerup_type = powerup.get_powerup_type()
	emit_signal("powerup_collected", powerup_type)
	print("Powerup collected: %s" % powerup_type)
	
	# Visual feedback
	modulate = Color.YELLOW
	await get_tree().create_timer(0.2).timeout
	modulate = Color.WHITE
	
	# Remove powerup
	powerup.queue_free()

func _take_damage_from_enemy(enemy):
	"""
	Take damage from enemy collision
	"""
	die()

func is_alive() -> bool:
	"""
	Check if player is alive
	"""
	return is_alive

func get_current_weapon() -> String:
	"""
	Get current weapon type
	"""
	return current_weapon 