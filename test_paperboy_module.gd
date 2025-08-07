extends Node

# Test script for Paperboy Module functionality

var paperboy_scene: Node
var game_manager: Node
var player: Node

func _ready():
	print("Starting Paperboy Module tests...")
	
	# Load Paperboy scene
	paperboy_scene = preload("res://modules/paperboy/Main.tscn").instantiate()
	add_child(paperboy_scene)
	
	# Get references to important nodes
	game_manager = paperboy_scene
	player = paperboy_scene.get_node("Player")
	
	# Run tests
	_run_tests()

func _run_tests():
	print("\n=== Paperboy Module Test Suite ===")
	
	# Test 1: Scene Structure
	print("\n--- Test 1: Scene Structure ---")
	var camera = paperboy_scene.get_node("Camera2D")
	var level = paperboy_scene.get_node("Level")
	var ui = paperboy_scene.get_node("UI")
	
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
	var manager_has_deliveries = game_manager.has_method("make_delivery")
	var game_active = game_manager.is_game_active()
	
	var game_manager_ok = manager_has_scoring and manager_has_deliveries and game_active
	print("Game manager: %s" % ("✅ PASS" if game_manager_ok else "❌ FAIL"))
	
	# Test 4: Scoring System
	print("\n--- Test 4: Scoring System ---")
	var initial_score = game_manager.score
	game_manager.add_score(100)
	var score_increased = game_manager.score > initial_score
	
	print("Scoring system: %s" % ("✅ PASS" if score_increased else "❌ FAIL"))
	
	# Test 5: Delivery System
	print("\n--- Test 5: Delivery System ---")
	var initial_deliveries = game_manager.deliveries_made
	game_manager.make_delivery("House1")
	var deliveries_increased = game_manager.deliveries_made > initial_deliveries
	
	print("Delivery system: %s" % ("✅ PASS" if deliveries_increased else "❌ FAIL"))
	
	# Test 6: Accuracy System
	print("\n--- Test 6: Accuracy System ---")
	var initial_accuracy = game_manager.accuracy
	game_manager.miss_throw()
	var accuracy_decreased = game_manager.accuracy < initial_accuracy
	
	print("Accuracy system: %s" % ("✅ PASS" if accuracy_decreased else "❌ FAIL"))
	
	# Test 7: Delivery Targets
	print("\n--- Test 7: Delivery Targets ---")
	var houses_exist = paperboy_scene.get_node("Level/DeliveryTargets") != null
	var house1_exists = paperboy_scene.get_node("Level/DeliveryTargets/House1") != null
	var house2_exists = paperboy_scene.get_node("Level/DeliveryTargets/House2") != null
	var house3_exists = paperboy_scene.get_node("Level/DeliveryTargets/House3") != null
	
	var targets_ok = houses_exist and house1_exists and house2_exists and house3_exists
	print("Delivery targets: %s" % ("✅ PASS" if targets_ok else "❌ FAIL"))
	
	# Test 8: Obstacles
	print("\n--- Test 8: Obstacles ---")
	var obstacles_exist = paperboy_scene.get_node("Level/Obstacles") != null
	var car1_exists = paperboy_scene.get_node("Level/Obstacles/Car1") != null
	var car2_exists = paperboy_scene.get_node("Level/Obstacles/Car2") != null
	
	var obstacles_ok = obstacles_exist and car1_exists and car2_exists
	print("Obstacles: %s" % ("✅ PASS" if obstacles_ok else "❌ FAIL"))
	
	# Test 9: Road System
	print("\n--- Test 9: Road System ---")
	var road_exists = paperboy_scene.get_node("Level/Road") != null
	var road_segment_exists = paperboy_scene.get_node("Level/Road/RoadSegment1") != null
	
	var road_ok = road_exists and road_segment_exists
	print("Road system: %s" % ("✅ PASS" if road_ok else "❌ FAIL"))
	
	# Print summary
	print("\n=== Test Results Summary ===")
	var tests = [
		scene_structure_ok,
		player_movement_ok,
		game_manager_ok,
		score_increased,
		deliveries_increased,
		accuracy_decreased,
		targets_ok,
		obstacles_ok,
		road_ok
	]
	
	var passed_tests = 0
	for test in tests:
		if test:
			passed_tests += 1
	
	print("Overall: %d/%d tests passed" % [passed_tests, tests.size()])
	
	if passed_tests == tests.size():
		print("🎉 All tests passed! Paperboy module is ready for production.")
	else:
		print("⚠️ Some tests failed. Check Paperboy module implementation.") 