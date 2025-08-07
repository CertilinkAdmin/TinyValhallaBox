extends Node2D

# Paperboy Game Manager
signal game_completed(score: int)
signal game_over()
signal delivery_made(house_id: String)
signal score_updated(new_score: int)

var player: CharacterBody2D
var camera: Camera2D
var score: int = 0
var deliveries_made: int = 0
var total_deliveries: int = 3
var accuracy: float = 100.0
var game_active: bool = true

const SCORE_PER_DELIVERY = 100
const ACCURACY_PENALTY = 10.0

func _ready():
	print("Paperboy Game Manager initialized")
	player = get_node("Player")
	camera = get_node("Camera2D")
	_update_ui()
	
	if player:
		player.connect("delivery_made", _on_delivery_made)
		player.connect("throw_missed", _on_throw_missed)

func _process(delta):
	if not game_active:
		return
	
	if player and camera:
		var target_position = player.global_position
		camera.global_position = Vector2(target_position.x, camera.global_position.y)

func add_score(points: int):
	score += points
	emit_signal("score_updated", score)
	_update_ui()
	print("Score updated: %d (+%d)" % [score, points])

func make_delivery(house_id: String):
	deliveries_made += 1
	add_score(SCORE_PER_DELIVERY)
	emit_signal("delivery_made", house_id)
	_update_ui()
	print("Delivery made to house %s! Deliveries: %d/%d" % [house_id, deliveries_made, total_deliveries])
	
	if deliveries_made >= total_deliveries:
		_complete_level()

func miss_throw():
	accuracy = max(accuracy - ACCURACY_PENALTY, 0.0)
	_update_ui()
	print("Throw missed! Accuracy: %.1f%%" % accuracy)

func _complete_level():
	game_active = false
	print("Level completed! Final score: %d, Accuracy: %.1f%%" % [score, accuracy])
	emit_signal("game_completed", score)

func _update_ui():
	var score_label = get_node("UI/Score")
	var deliveries_label = get_node("UI/Deliveries")
	var accuracy_label = get_node("UI/Accuracy")
	
	if score_label:
		score_label.text = "Score: %d" % score
	if deliveries_label:
		deliveries_label.text = "Deliveries: %d/%d" % [deliveries_made, total_deliveries]
	if accuracy_label:
		accuracy_label.text = "Accuracy: %.1f%%" % accuracy

func _on_delivery_made(house_id: String):
	make_delivery(house_id)

func _on_throw_missed():
	miss_throw()

func get_final_score() -> int:
	return score

func is_game_active() -> bool:
	return game_active 