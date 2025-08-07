extends Node

# Test script for Tekken Module functionality

var tekken_scene: Node
var game_manager: Node
var player: Node
var opponent: Node

func _ready():
	print("Starting Tekken Module tests...")
	
	# Load Tekken scene
	tekken_scene = preload("res://modules/tekken/Main.tscn").instantiate()
	add_child(tekken_scene)
	
	# Get references to important nodes
	game_manager = tekken_scene
	player = tekken_scene.get_node("Player")
	opponent = tekken_scene.get_node("Opponent")
	
	# Run tests
	_run_tests()

func _run_tests():
	print("\n=== Tekken Module Test Suite ===")
	
	# Test 1: Scene Structure
	print("\n--- Test 1: Scene Structure ---")
	var camera = tekken_scene.get_node("Camera2D")
	var arena = tekken_scene.get_node("Arena")
	var ui = tekken_scene.get_node("UI")
	var character_selection = tekken_scene.get_node("CharacterSelection")
	
	var scene_structure_ok = camera != null and arena != null and ui != null and character_selection != null and player != null and opponent != null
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
	var manager_has_rounds = game_manager.has_method("_start_round")
	var game_active = game_manager.is_game_active()
	
	var game_manager_ok = manager_has_scoring and manager_has_rounds and game_active
	print("Game manager: %s" % ("✅ PASS" if game_manager_ok else "❌ FAIL"))
	
	# Test 4: Scoring System
	print("\n--- Test 4: Scoring System ---")
	var initial_score = game_manager.score
	game_manager.add_score(100)
	var score_increased = game_manager.score > initial_score
	
	print("Scoring system: %s" % ("✅ PASS" if score_increased else "❌ FAIL"))
	
	# Test 5: Health System
	print("\n--- Test 5: Health System ---")
	var initial_health = game_manager.player_health
	game_manager.take_damage("player", 20)
	var health_decreased = game_manager.player_health < initial_health
	
	print("Health system: %s" % ("✅ PASS" if health_decreased else "❌ FAIL"))
	
	# Test 6: Round System
	print("\n--- Test 6: Round System ---")
	var initial_round = game_manager.current_round
	game_manager._end_round("player")
	var round_increased = game_manager.current_round > initial_round
	
	print("Round system: %s" % ("✅ PASS" if round_increased else "❌ FAIL"))
	
	# Test 7: Character Selection
	print("\n--- Test 7: Character Selection ---")
	var selection_panel = tekken_scene.get_node("CharacterSelection/SelectionPanel")
	var character1_exists = tekken_scene.get_node("CharacterSelection/SelectionPanel/Character1") != null
	var character2_exists = tekken_scene.get_node("CharacterSelection/SelectionPanel/Character2") != null
	var character3_exists = tekken_scene.get_node("CharacterSelection/SelectionPanel/Character3") != null
	
	var character_selection_ok = selection_panel != null and character1_exists and character2_exists and character3_exists
	print("Character selection: %s" % ("✅ PASS" if character_selection_ok else "❌ FAIL"))
	
	# Test 8: Health Bars
	print("\n--- Test 8: Health Bars ---")
	var player_health_bar = tekken_scene.get_node("UI/HealthBars/PlayerHealth")
	var opponent_health_bar = tekken_scene.get_node("UI/HealthBars/OpponentHealth")
	
	var health_bars_ok = player_health_bar != null and opponent_health_bar != null
	print("Health bars: %s" % ("✅ PASS" if health_bars_ok else "❌ FAIL"))
	
	# Test 9: Arena
	print("\n--- Test 9: Arena ---")
	var arena_exists = tekken_scene.get_node("Arena") != null
	var background_exists = tekken_scene.get_node("Arena/Background") != null
	
	var arena_ok = arena_exists and background_exists
	print("Arena: %s" % ("✅ PASS" if arena_ok else "❌ FAIL"))
	
	# Test 10: Fighting Mechanics
	print("\n--- Test 10: Fighting Mechanics ---")
	var player_has_punch = player.has_method("_punch")
	var player_has_kick = player.has_method("_kick")
	var player_has_special = player.has_method("_special_move")
	
	var fighting_mechanics_ok = player_has_punch and player_has_kick and player_has_special
	print("Fighting mechanics: %s" % ("✅ PASS" if fighting_mechanics_ok else "❌ FAIL"))
	
	# Test 11: Castagne Integration
	print("\n--- Test 11: Castagne Integration ---")
	var castagne_loaded = game_manager.is_castagne_loaded()
	var player_castagne = player.is_castagne_loaded()
	
	var castagne_ok = castagne_loaded or player_castagne  # At least one should work
	print("Castagne integration: %s" % ("✅ PASS" if castagne_ok else "❌ FAIL"))
	
	# Test 12: Opponent AI
	print("\n--- Test 12: Opponent AI ---")
	var opponent_exists = opponent != null
	var opponent_has_physics = opponent is CharacterBody2D
	
	var opponent_ai_ok = opponent_exists and opponent_has_physics
	print("Opponent AI: %s" % ("✅ PASS" if opponent_ai_ok else "❌ FAIL"))
	
	# Test 13: Special Moves
	print("\n--- Test 13: Special Moves ---")
	var special_damage = player._get_special_damage()
	var has_special_damage = special_damage > 0
	
	print("Special moves: %s" % ("✅ PASS" if has_special_damage else "❌ FAIL"))
	
	# Test 14: Attack Range
	print("\n--- Test 14: Attack Range ---")
	var has_range_check = player.has_method("_is_opponent_in_range")
	var has_attack_landing = player.has_method("_land_attack")
	
	var attack_range_ok = has_range_check and has_attack_landing
	print("Attack range: %s" % ("✅ PASS" if attack_range_ok else "❌ FAIL"))
	
	# Print summary
	print("\n=== Test Results Summary ===")
	var tests = [
		scene_structure_ok,
		player_movement_ok,
		game_manager_ok,
		score_increased,
		health_decreased,
		round_increased,
		character_selection_ok,
		health_bars_ok,
		arena_ok,
		fighting_mechanics_ok,
		castagne_ok,
		opponent_ai_ok,
		has_special_damage,
		attack_range_ok
	]
	
	var passed_tests = 0
	for test in tests:
		if test:
			passed_tests += 1
	
	print("Overall: %d/%d tests passed" % [passed_tests, tests.size()])
	
	if passed_tests == tests.size():
		print("🎉 All tests passed! Tekken module is ready for production.")
	else:
		print("⚠️ Some tests failed. Check Tekken module implementation.") 