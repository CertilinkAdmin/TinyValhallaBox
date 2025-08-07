extends Node

# Simple Lightning Setup Test
# Run this to verify your LNbits environment is working

func _ready():
	print("=== LIGHTNING SETUP TEST ===")
	test_environment_variables()
	test_lnbits_connection()

func test_environment_variables():
	print("\n--- Testing Environment Variables ---")
	
	var env_vars = {
		"LNBITS_URL": OS.get_environment("LNBITS_URL"),
		"LNBITS_ADMIN_KEY": OS.get_environment("LNBITS_ADMIN_KEY")
	}
	
	for key in env_vars.keys():
		var value = env_vars[key]
		if value != "":
			print("✓ %s: %s" % [key, value])
		else:
			print("✗ %s: NOT SET" % key)
	
	if env_vars.LNBITS_URL == "" or env_vars.LNBITS_ADMIN_KEY == "":
		print("\n❌ Environment variables not set!")
		print("Please create a .env file with:")
		print("LNBITS_URL=http://localhost:8888")
		print("LNBITS_ADMIN_KEY=your-admin-key-from-lnbits")
		return false
	
	print("✓ Environment variables configured")
	return true

func test_lnbits_connection():
	print("\n--- Testing LNbits Connection ---")
	
	var lnbits_client = preload("res://scripts/bitcoin/lnbits_client.gd").new()
	add_child(lnbits_client)
	
	# Test basic connection
	var test_result = await lnbits_client.test_connection()
	
	if test_result.success:
		print("✓ LNbits connection successful")
		print("  URL: %s" % test_result.url)
		print("  Status: %s" % test_result.status)
		return true
	else:
		print("✗ LNbits connection failed")
		print("  Error: %s" % test_result.error)
		print("\nTroubleshooting:")
		print("1. Make sure Docker is running")
		print("2. Run: docker-compose up -d")
		print("3. Wait for services to start")
		print("4. Check: http://localhost:8888")
		return false

func _exit_tree():
	print("\n=== TEST COMPLETE ===")
	print("If all tests passed, your Lightning environment is ready!")
	print("You can now run the game launcher and test payments.") 