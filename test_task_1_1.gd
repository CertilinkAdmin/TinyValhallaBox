extends Node

# Test script for Task 1.1 validation
# Validates that project.godot is properly configured for Godot 4.3

func test_project_configuration():
	print("Testing Task 1.1: Project Configuration")
	
	# Test 1: Verify project loads successfully
	var project_settings = ProjectSettings.get_singleton()
	assert(project_settings != null, "ProjectSettings should be available")
	print("✓ Project loads successfully in Godot 4.3")
	
	# Test 2: Verify application metadata
	var app_name = project_settings.get_setting("application/config/name")
	assert(app_name == "Multi-Retro Engine", "Application name should be 'Multi-Retro Engine'")
	print("✓ Application metadata configured correctly")
	
	# Test 3: Verify main scene is set
	var main_scene = project_settings.get_setting("application/run/main_scene")
	assert(main_scene == "res://scenes/Launcher.tscn", "Main scene should be Launcher.tscn")
	print("✓ Main scene configured correctly")
	
	# Test 4: Verify input mappings exist for all game modules
	var input_map = InputMap.get_singleton()
	var required_inputs = [
		"mario_jump", "mario_move_left", "mario_move_right",
		"zelda_move", "zelda_attack",
		"paperboy_move", "paperboy_throw",
		"contra_move", "contra_shoot", "contra_jump",
		"tekken_move", "tekken_punch", "tekken_kick"
	]
	
	for input_name in required_inputs:
		assert(input_map.has_action(input_name), "Input mapping '" + input_name + "' should exist")
		print("✓ Input mapping '" + input_name + "' configured")
	
	# Test 5: Verify autoloads are configured
	var autoloads = project_settings.get_setting("autoload")
	assert(autoloads.has("LNbitsClient"), "LNbitsClient autoload should be configured")
	print("✓ Autoloads configured correctly")
	
	# Test 6: Verify rendering settings
	var render_method = project_settings.get_setting("rendering/renderer/rendering_method")
	assert(render_method == "gl_compatibility", "Rendering method should be gl_compatibility")
	print("✓ Rendering settings optimized for cross-platform")
	
	print("Task 1.1 validation completed successfully!")

func _ready():
	test_project_configuration() 