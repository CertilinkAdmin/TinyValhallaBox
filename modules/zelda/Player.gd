extends CharacterBody2D

# Zelda Player Controller
# Handles top-down movement, sword combat, and item collection

signal enemy_defeated()
signal item_collected(item_type: String)
signal player_damaged(amount: int)
signal level_completed()

# Movement settings
const SPEED = 200.0
const SWORD_DAMAGE = 1
const SWORD_COOLDOWN = 0.5

# Player state
var is_alive: bool = true
var can_attack: bool = true
var sword_cooldown_timer: float = 0.0
var facing_direction: Vector2 = Vector2.DOWN

func _ready():
	print("Zelda Player initialized")

func _physics_process(delta):
	if not is_alive:
		return
	
	# Handle sword cooldown
	if not can_attack:
		sword_cooldown_timer -= delta
		if sword_cooldown_timer <= 0:
			can_attack = true
	
	# Handle movement
	var direction = Vector2.ZERO
	direction.x = Input.get_axis("ui_left", "ui_right")
	direction.y = Input.get_axis("ui_up", "ui_down")
	
	if direction != Vector2.ZERO:
		velocity = direction.normalized() * SPEED
		facing_direction = direction
		# Update sprite direction (simplified)
		scale.x = 1 if direction.x >= 0 else -1
	else:
		velocity = Vector2.ZERO
	
	# Move the character
	move_and_slide()
	
	# Handle sword attack
	if Input.is_action_just_pressed("ui_accept") and can_attack:
		_attack_with_sword()
	
	# Check for level completion
	_check_level_completion()

func _attack_with_sword():
	"""
	Perform sword attack
	"""
	if not can_attack:
		return
	
	can_attack = false
	sword_cooldown_timer = SWORD_COOLDOWN
	print("Sword attack!")
	
	# Visual feedback
	modulate = Color.YELLOW
	await get_tree().create_timer(0.1).timeout
	modulate = Color.WHITE
	
	# Check for enemies in sword range
	var sword_area = get_node("Sword")
	if sword_area:
		var overlapping_bodies = sword_area.get_overlapping_bodies()
		for body in overlapping_bodies:
			if body.has_method("is_enemy") and body.is_enemy():
				body.take_damage(SWORD_DAMAGE)
				emit_signal("enemy_defeated")

func _check_level_completion():
	"""
	Check if player has collected enough items to complete level
	"""
	# For this demo, level completion is triggered by reaching a certain position
	if global_position.x > 800 and global_position.y > 500:
		emit_signal("level_completed")
		print("Level completed!")

func take_damage(amount: int):
	"""
	Handle player taking damage
	"""
	if not is_alive:
		return
	
	is_alive = false
	print("Player damaged: %d" % amount)
	emit_signal("player_damaged", amount)
	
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
	can_attack = true
	sword_cooldown_timer = 0.0
	modulate = Color.WHITE

func collect_item(item_type: String):
	"""
	Handle item collection
	"""
	emit_signal("item_collected", item_type)
	print("Item collected: %s" % item_type)

func _on_area_2d_body_entered(body):
	"""
	Handle collision with items and enemies
	"""
	if not is_alive:
		return
	
	# Check if it's an item
	if body.has_method("is_item") and body.is_item():
		var item_type = body.get_item_type()
		body.collect()
		collect_item(item_type)
	
	# Check if it's an enemy (collision damage)
	elif body.has_method("is_enemy") and body.is_enemy():
		if not body.has_method("take_damage") or not body.is_defeated():
			take_damage(1)

func is_alive() -> bool:
	"""
	Check if player is alive
	"""
	return is_alive

func get_facing_direction() -> Vector2:
	"""
	Get the direction the player is facing
	"""
	return facing_direction 