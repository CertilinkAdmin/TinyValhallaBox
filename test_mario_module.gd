extends Node

# Test script for Mario Module functionality

var mario_scene: Node
var game_manager: Node
var player: Node

func _ready():
	print("Starting Mario Module tests...")
	
	# Load Mario scene
	mario_scene = preload("res://modules/mario/Main.tscn").instantiate()
	add_child(mario_scene)
	
	# Get references to important nodes
	game_manager = mario_scene
	player = mario_scene.get_node("Player")
	
	# Run tests
	_run_tests()

func _run_tests():
	print("\n=== Mario Module Test Suite ===")
	
	# Test 1: Scene Structure
	print("\n--- Test 1: Scene Structure ---")
	var camera = mario_scene.get_node("Camera2D")
	var level = mario_scene.get_node("Level")
	var ui = mario_scene.get_node("UI")
	
	var scene_structure_ok = camera != null and level != null and ui != null and player != null
	print("Scene structure: %s" % ("✅ PASS" if scene_structure_ok else "❌ FAIL"))
	
	# Test 2: Player Movement
	print("\n--- Test 2: Player Movement ---")
	var player_has_physics = player is CharacterBody2D
	var player_has_script = player.has_method("_physics_process")
	var player_alive = player.is_alive()
	
	var player_movement_ok = player_has_physics and player_has_script and player_alive
	print("Player movement: %s" % ("✅ PASS" if player_movement_ok else "❌ FAIL"))
	
	# Test 3: Game Manager
	print("\n--- Test 3: Game Manager ---")
	var manager_has_scoring = game_manager.has_method("add_score")
	var manager_has_lives = game_manager.has_method("lose_life")
	var game_active = game_manager.is_game_active()
	
	var game_manager_ok = manager_has_scoring and manager_has_lives and game_active
	print("Game manager: %s" % ("✅ PASS" if game_manager_ok else "❌ FAIL"))
	
	# Test 4: Scoring System
	print("\n--- Test 4: Scoring System ---")
	var initial_score = game_manager.score
	game_manager.add_score(100)
	var score_increased = game_manager.score > initial_score
	
	print("Scoring system: %s" % ("✅ PASS" if score_increased else "❌ FAIL"))
	
	# Test 5: Collision Detection
	print("\n--- Test 5: Collision Detection ---")
	var player_has_collision = player.has_node("CollisionShape2D")
	var ground = mario_scene.get_node("Level/Platforms/Ground")
	var ground_has_collision = ground and ground.has_node("CollisionShape2D")
	
	var collision_ok = player_has_collision and ground_has_collision
	print("Collision detection: %s" % ("✅ PASS" if collision_ok else "❌ FAIL"))
	
	# Test 6: Camera System
	print("\n--- Test 6: Camera System ---")
	var camera_enabled = camera and camera.enabled
	
	print("Camera system: %s" % ("✅ PASS" if camera_enabled else "❌ FAIL"))
	
	# Print summary
	print("\n=== Test Results Summary ===")
	var tests = [
		scene_structure_ok,
		player_movement_ok,
		game_manager_ok,
		score_increased,
		collision_ok,
		camera_enabled
	]
	
	var passed_tests = 0
	for test in tests:
		if test:
			passed_tests += 1
	
	print("Overall: %d/%d tests passed" % [passed_tests, tests.size()])
	
	if passed_tests == tests.size():
		print("🎉 All tests passed! Mario module is ready for production.")
	else:
		print("⚠️ Some tests failed. Check Mario module implementation.") 