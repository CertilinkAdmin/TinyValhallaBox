extends Node

# Test script for Contra Module functionality

var contra_scene: Node
var game_manager: Node
var player: Node

func _ready():
	print("Starting Contra Module tests...")
	
	# Load Contra scene
	contra_scene = preload("res://modules/contra/Main.tscn").instantiate()
	add_child(contra_scene)
	
	# Get references to important nodes
	game_manager = contra_scene
	player = contra_scene.get_node("Player")
	
	# Run tests
	_run_tests()

func _run_tests():
	print("\n=== Contra Module Test Suite ===")
	
	# Test 1: Scene Structure
	print("\n--- Test 1: Scene Structure ---")
	var camera = contra_scene.get_node("Camera2D")
	var level = contra_scene.get_node("Level")
	var ui = contra_scene.get_node("UI")
	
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
	var manager_has_enemies = game_manager.has_method("defeat_enemy")
	var game_active = game_manager.is_game_active()
	
	var game_manager_ok = manager_has_scoring and manager_has_enemies and game_active
	print("Game manager: %s" % ("✅ PASS" if game_manager_ok else "❌ FAIL"))
	
	# Test 4: Scoring System
	print("\n--- Test 4: Scoring System ---")
	var initial_score = game_manager.score
	game_manager.add_score(100)
	var score_increased = game_manager.score > initial_score
	
	print("Scoring system: %s" % ("✅ PASS" if score_increased else "❌ FAIL"))
	
	# Test 5: Enemy System
	print("\n--- Test 5: Enemy System ---")
	var initial_enemies = game_manager.enemies_defeated
	game_manager.defeat_enemy("Enemy1")
	var enemies_increased = game_manager.enemies_defeated > initial_enemies
	
	print("Enemy system: %s" % ("✅ PASS" if enemies_increased else "❌ FAIL"))
	
	# Test 6: Weapon System
	print("\n--- Test 6: Weapon System ---")
	var initial_weapon = game_manager.current_weapon
	game_manager.collect_powerup("spread")
	var weapon_upgraded = game_manager.current_weapon != initial_weapon
	
	print("Weapon system: %s" % ("✅ PASS" if weapon_upgraded else "❌ FAIL"))
	
	# Test 7: Lives System
	print("\n--- Test 7: Lives System ---")
	var initial_lives = game_manager.lives
	game_manager.lose_life()
	var lives_decreased = game_manager.lives < initial_lives
	
	print("Lives system: %s" % ("✅ PASS" if lives_decreased else "❌ FAIL"))
	
	# Test 8: Enemies
	print("\n--- Test 8: Enemies ---")
	var enemies_exist = contra_scene.get_node("Level/Enemies") != null
	var enemy1_exists = contra_scene.get_node("Level/Enemies/Enemy1") != null
	var enemy2_exists = contra_scene.get_node("Level/Enemies/Enemy2") != null
	
	var enemies_ok = enemies_exist and enemy1_exists and enemy2_exists
	print("Enemies: %s" % ("✅ PASS" if enemies_ok else "❌ FAIL"))
	
	# Test 9: Platforms
	print("\n--- Test 9: Platforms ---")
	var platforms_exist = contra_scene.get_node("Level/Platforms") != null
	var ground_exists = contra_scene.get_node("Level/Platforms/Ground") != null
	var platform1_exists = contra_scene.get_node("Level/Platforms/Platform1") != null
	
	var platforms_ok = platforms_exist and ground_exists and platform1_exists
	print("Platforms: %s" % ("✅ PASS" if platforms_ok else "❌ FAIL"))
	
	# Test 10: PowerUps
	print("\n--- Test 10: PowerUps ---")
	var powerups_exist = contra_scene.get_node("Level/PowerUps") != null
	var weapon_upgrade_exists = contra_scene.get_node("Level/PowerUps/WeaponUpgrade") != null
	
	var powerups_ok = powerups_exist and weapon_upgrade_exists
	print("PowerUps: %s" % ("✅ PASS" if powerups_ok else "❌ FAIL"))
	
	# Test 11: Shooting Mechanics
	print("\n--- Test 11: Shooting Mechanics ---")
	var player_has_shoot = player.has_method("_shoot")
	var player_has_weapon = player.has_method("get_current_weapon")
	var weapon_type = player.get_current_weapon()
	
	var shooting_ok = player_has_shoot and player_has_weapon and weapon_type == "basic"
	print("Shooting mechanics: %s" % ("✅ PASS" if shooting_ok else "❌ FAIL"))
	
	# Test 12: Camera System
	print("\n--- Test 12: Camera System ---")
	var camera_enabled = camera.enabled
	var camera_position = camera.global_position
	
	var camera_ok = camera_enabled and camera_position != Vector2.ZERO
	print("Camera system: %s" % ("✅ PASS" if camera_ok else "❌ FAIL"))
	
	# Print summary
	print("\n=== Test Results Summary ===")
	var tests = [
		scene_structure_ok,
		player_movement_ok,
		game_manager_ok,
		score_increased,
		enemies_increased,
		weapon_upgraded,
		lives_decreased,
		enemies_ok,
		platforms_ok,
		powerups_ok,
		shooting_ok,
		camera_ok
	]
	
	var passed_tests = 0
	for test in tests:
		if test:
			passed_tests += 1
	
	print("Overall: %d/%d tests passed" % [passed_tests, tests.size()])
	
	if passed_tests == tests.size():
		print("🎉 All tests passed! Contra module is ready for production.")
	else:
		print("⚠️ Some tests failed. Check Contra module implementation.") 