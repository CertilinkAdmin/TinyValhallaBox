extends CharacterBody2D

# Paperboy Player Controller
# Handles isometric movement, delivery mechanics, and obstacle avoidance

signal delivery_made(house_id: String)
signal throw_missed()
signal obstacle_hit()

# Movement settings
const SPEED = 150.0
const THROW_COOLDOWN = 1.0

# Player state
var is_alive: bool = true
var can_throw: bool = true
var throw_cooldown_timer: float = 0.0
var current_house_target: String = ""

func _ready():
	print("Paperboy Player initialized")

func _physics_process(delta):
	if not is_alive:
		return
	
	# Handle throw cooldown
	if not can_throw:
		throw_cooldown_timer -= delta
		if throw_cooldown_timer <= 0:
			can_throw = true
	
	# Handle movement (isometric-style)
	var direction = Vector2.ZERO
	direction.x = Input.get_axis("ui_left", "ui_right")
	direction.y = Input.get_axis("ui_up", "ui_down")
	
	if direction != Vector2.ZERO:
		velocity = direction.normalized() * SPEED
		# Update sprite direction
		scale.x = 1 if direction.x >= 0 else -1
	else:
		velocity = Vector2.ZERO
	
	# Move the character
	move_and_slide()
	
	# Handle throw action
	if Input.is_action_just_pressed("ui_accept") and can_throw:
		_throw_newspaper()
	
	# Check for delivery targets
	_check_delivery_targets()

func _throw_newspaper():
	"""
	Throw newspaper at current target
	"""
	if not can_throw:
		return
	
	can_throw = false
	throw_cooldown_timer = THROW_COOLDOWN
	print("Throwing newspaper!")
	
	# Visual feedback
	modulate = Color.YELLOW
	await get_tree().create_timer(0.1).timeout
	modulate = Color.WHITE
	
	# Check if we're near a delivery target
	if current_house_target != "":
		_make_delivery(current_house_target)
	else:
		_miss_throw()

func _check_delivery_targets():
	"""
	Check if player is near delivery targets
	"""
	var houses = get_tree().get_nodes_in_group("delivery_targets")
	var closest_house = null
	var closest_distance = 100.0  # Detection range
	
	for house in houses:
		var distance = global_position.distance_to(house.global_position)
		if distance < closest_distance:
			closest_distance = distance
			closest_house = house
	
	if closest_house:
		current_house_target = closest_house.name
		# Visual feedback for target
		closest_house.modulate = Color.YELLOW
	else:
		current_house_target = ""
		# Reset all house colors
		for house in houses:
			house.modulate = Color.WHITE

func _make_delivery(house_id: String):
	"""
	Make delivery to specified house
	"""
	emit_signal("delivery_made", house_id)
	print("Delivery made to %s!" % house_id)
	
	# Visual feedback
	modulate = Color.GREEN
	await get_tree().create_timer(0.2).timeout
	modulate = Color.WHITE

func _miss_throw():
	"""
	Handle missed throw
	"""
	emit_signal("throw_missed")
	print("Throw missed!")
	
	# Visual feedback
	modulate = Color.RED
	await get_tree().create_timer(0.2).timeout
	modulate = Color.WHITE

func take_damage():
	"""
	Handle player taking damage from obstacles
	"""
	if not is_alive:
		return
	
	is_alive = false
	print("Player hit obstacle!")
	emit_signal("obstacle_hit")
	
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
	can_throw = true
	throw_cooldown_timer = 0.0
	current_house_target = ""
	modulate = Color.WHITE

func _on_area_2d_body_entered(body):
	"""
	Handle collision with obstacles
	"""
	if not is_alive:
		return
	
	# Check if it's an obstacle
	if body.has_method("is_obstacle") and body.is_obstacle():
		take_damage()

func is_alive() -> bool:
	"""
	Check if player is alive
	"""
	return is_alive

func get_current_target() -> String:
	"""
	Get current delivery target
	"""
	return current_house_target 