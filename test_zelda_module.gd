extends Node

# Test script for Zelda Module functionality

var zelda_scene: Node
var game_manager: Node
var player: Node

func _ready():
	print("Starting Zelda Module tests...")
	
	# Load Zelda scene
	zelda_scene = preload("res://modules/zelda/Main.tscn").instantiate()
	add_child(zelda_scene)
	
	# Get references to important nodes
	game_manager = zelda_scene
	player = zelda_scene.get_node("Player")
	
	# Run tests
	_run_tests()

func _run_tests():
	print("\n=== Zelda Module Test Suite ===")
	
	# Test 1: Scene Structure
	print("\n--- Test 1: Scene Structure ---")
	var camera = zelda_scene.get_node("Camera2D")
	var level = zelda_scene.get_node("Level")
	var ui = zelda_scene.get_node("UI")
	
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
	var manager_has_health = game_manager.has_method("damage_player")
	var manager_has_rupees = game_manager.has_method("add_rupees")
	var game_active = game_manager.is_game_active()
	
	var game_manager_ok = manager_has_health and manager_has_rupees and game_active
	print("Game manager: %s" % ("✅ PASS" if game_manager_ok else "❌ FAIL"))
	
	# Test 4: Health System
	print("\n--- Test 4: Health System ---")
	var initial_health = game_manager.health
	game_manager.damage_player(1)
	var health_decreased = game_manager.health < initial_health
	
	print("Health system: %s" % ("✅ PASS" if health_decreased else "❌ FAIL"))
	
	# Test 5: Rupee System
	print("\n--- Test 5: Rupee System ---")
	var initial_rupees = game_manager.rupees
	game_manager.add_rupees(10)
	var rupees_increased = game_manager.rupees > initial_rupees
	
	print("Rupee system: %s" % ("✅ PASS" if rupees_increased else "❌ FAIL"))
	
	# Test 6: Combat System
	print("\n--- Test 6: Combat System ---")
	var player_has_sword = player.has_node("Sword")
	var player_can_attack = player.has_method("_attack_with_sword")
	
	var combat_ok = player_has_sword and player_can_attack
	print("Combat system: %s" % ("✅ PASS" if combat_ok else "❌ FAIL"))
	
	# Test 7: Item Collection
	print("\n--- Test 7: Item Collection ---")
	var items_exist = zelda_scene.get_node("Level/Items") != null
	var heart_exists = zelda_scene.get_node("Level/Items/Heart") != null
	var rupee_exists = zelda_scene.get_node("Level/Items/Rupee") != null
	
	var items_ok = items_exist and heart_exists and rupee_exists
	print("Item collection: %s" % ("✅ PASS" if items_ok else "❌ FAIL"))
	
	# Test 8: Enemy System
	print("\n--- Test 8: Enemy System ---")
	var enemies_exist = zelda_scene.get_node("Level/Enemies") != null
	var moblin_exists = zelda_scene.get_node("Level/Enemies/Moblin") != null
	
	var enemies_ok = enemies_exist and moblin_exists
	print("Enemy system: %s" % ("✅ PASS" if enemies_ok else "❌ FAIL"))
	
	# Print summary
	print("\n=== Test Results Summary ===")
	var tests = [
		scene_structure_ok,
		player_movement_ok,
		game_manager_ok,
		health_decreased,
		rupees_increased,
		combat_ok,
		items_ok,
		enemies_ok
	]
	
	var passed_tests = 0
	for test in tests:
		if test:
			passed_tests += 1
	
	print("Overall: %d/%d tests passed" % [passed_tests, tests.size()])
	
	if passed_tests == tests.size():
		print("🎉 All tests passed! Zelda module is ready for production.")
	else:
		print("⚠️ Some tests failed. Check Zelda module implementation.") 