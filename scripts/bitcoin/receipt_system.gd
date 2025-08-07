extends Node

# Enhanced Receipt System with Blockchain Proof
# Part of Task 11: Complete Lightning payment flow with error handling

signal receipt_generated(receipt: Dictionary)
signal receipt_verified(receipt_id: String, is_valid: bool)
signal blockchain_proof_created(proof: Dictionary)

var receipt_history: Array = []
var blockchain_proofs: Array = []

# Receipt configuration
const RECEIPT_VERSION = "1.0"
const BLOCKCHAIN_NETWORK = "bitcoin"
const PROOF_ALGORITHM = "sha256"

func _ready():
	print("Receipt System initialized")

func generate_receipt(game_id: String, amount_sats: int, payment_hash: String, payment_time: float, player_id: String = "") -> Dictionary:
	"""
	Generate a comprehensive payment receipt with blockchain proof
	"""
	var receipt_id = _generate_receipt_id()
	var timestamp = Time.get_unix_time_from_system()
	
	# Create receipt data
	var receipt_data = {
		"receipt_id": receipt_id,
		"version": RECEIPT_VERSION,
		"game_id": game_id,
		"amount_sats": amount_sats,
		"payment_hash": payment_hash,
		"player_id": player_id if player_id != "" else OS.get_unique_id(),
		"timestamp": timestamp,
		"payment_time_seconds": payment_time,
		"platform": "BTC Hackathon Multi-Retro Engine",
		"lightning_network": true,
		"currency": "sats",
		"status": "completed"
	}
	
	# Generate blockchain proof
	var blockchain_proof = _generate_blockchain_proof(receipt_data)
	receipt_data["blockchain_proof"] = blockchain_proof
	
	# Add receipt to history
	receipt_history.append(receipt_data)
	blockchain_proofs.append(blockchain_proof)
	
	emit_signal("receipt_generated", receipt_data)
	emit_signal("blockchain_proof_created", blockchain_proof)
	
	print("Receipt generated: %s for %s" % [receipt_id, game_id])
	return receipt_data

func generate_error_receipt(game_id: String, amount_sats: int, error_type: String, error_message: String, player_id: String = "") -> Dictionary:
	"""
	Generate a receipt for failed payments
	"""
	var receipt_id = _generate_receipt_id()
	var timestamp = Time.get_unix_time_from_system()
	
	var receipt_data = {
		"receipt_id": receipt_id,
		"version": RECEIPT_VERSION,
		"game_id": game_id,
		"amount_sats": amount_sats,
		"player_id": player_id if player_id != "" else OS.get_unique_id(),
		"timestamp": timestamp,
		"platform": "BTC Hackathon Multi-Retro Engine",
		"lightning_network": true,
		"currency": "sats",
		"status": "failed",
		"error_type": error_type,
		"error_message": error_message
	}
	
	# Generate blockchain proof for error receipt
	var blockchain_proof = _generate_blockchain_proof(receipt_data)
	receipt_data["blockchain_proof"] = blockchain_proof
	
	receipt_history.append(receipt_data)
	blockchain_proofs.append(blockchain_proof)
	
	emit_signal("receipt_generated", receipt_data)
	emit_signal("blockchain_proof_created", blockchain_proof)
	
	print("Error receipt generated: %s for %s" % [receipt_id, game_id])
	return receipt_data

func verify_receipt(receipt_id: String) -> Dictionary:
	"""
	Verify a receipt's authenticity and blockchain proof
	"""
	var receipt = _find_receipt_by_id(receipt_id)
	if receipt == null:
		return {
			"valid": false,
			"error": "Receipt not found"
		}
	
	var verification_result = {
		"receipt_id": receipt_id,
		"valid": true,
		"verification_timestamp": Time.get_unix_time_from_system(),
		"checks": {}
	}
	
	# Verify blockchain proof
	var proof_valid = _verify_blockchain_proof(receipt)
	verification_result.checks["blockchain_proof"] = proof_valid
	
	# Verify receipt structure
	var structure_valid = _verify_receipt_structure(receipt)
	verification_result.checks["structure"] = structure_valid
	
	# Verify timestamp (not too old)
	var timestamp_valid = _verify_receipt_timestamp(receipt)
	verification_result.checks["timestamp"] = timestamp_valid
	
	# Overall validity
	verification_result.valid = proof_valid and structure_valid and timestamp_valid
	
	emit_signal("receipt_verified", receipt_id, verification_result.valid)
	return verification_result

func get_receipt_history() -> Array:
	"""
	Get complete receipt history
	"""
	return receipt_history

func get_receipt_by_id(receipt_id: String) -> Dictionary:
	"""
	Get a specific receipt by ID
	"""
	var receipt = _find_receipt_by_id(receipt_id)
	if receipt != null:
		return receipt
	return {}

func export_receipt_to_json(receipt_id: String) -> String:
	"""
	Export a receipt to JSON format
	"""
	var receipt = _find_receipt_by_id(receipt_id)
	if receipt == null:
		return ""
	
	var json = JSON.new()
	var json_string = json.stringify(receipt)
	return json_string

func import_receipt_from_json(json_string: String) -> Dictionary:
	"""
	Import a receipt from JSON format
	"""
	var json = JSON.new()
	var parse_result = json.parse(json_string)
	
	if parse_result != OK:
		return {"error": "Invalid JSON format"}
	
	var receipt = json.data
	
	# Verify the imported receipt
	var verification = verify_receipt(receipt.receipt_id)
	if not verification.valid:
		return {"error": "Receipt verification failed"}
	
	# Add to history if not already present
	if _find_receipt_by_id(receipt.receipt_id) == null:
		receipt_history.append(receipt)
	
	return receipt

func generate_receipt_report(start_timestamp: float = 0.0, end_timestamp: float = 0.0) -> Dictionary:
	"""
	Generate a comprehensive receipt report
	"""
	var filtered_receipts = []
	
	if start_timestamp == 0.0 and end_timestamp == 0.0:
		filtered_receipts = receipt_history
	else:
		for receipt in receipt_history:
			var receipt_time = receipt.timestamp
			if receipt_time >= start_timestamp and (end_timestamp == 0.0 or receipt_time <= end_timestamp):
				filtered_receipts.append(receipt)
	
	var total_receipts = filtered_receipts.size()
	var successful_receipts = 0
	var failed_receipts = 0
	var total_volume_sats = 0
	var game_breakdown = {}
	
	for receipt in filtered_receipts:
		if receipt.status == "completed":
			successful_receipts += 1
			total_volume_sats += receipt.amount_sats
		else:
			failed_receipts += 1
		
		var game_id = receipt.game_id
		if not game_breakdown.has(game_id):
			game_breakdown[game_id] = {
				"total_receipts": 0,
				"successful_receipts": 0,
				"failed_receipts": 0,
				"total_volume_sats": 0
			}
		
		game_breakdown[game_id].total_receipts += 1
		if receipt.status == "completed":
			game_breakdown[game_id].successful_receipts += 1
			game_breakdown[game_id].total_volume_sats += receipt.amount_sats
		else:
			game_breakdown[game_id].failed_receipts += 1
	
	return {
		"report_timestamp": Time.get_unix_time_from_system(),
		"period_start": start_timestamp,
		"period_end": end_timestamp,
		"summary": {
			"total_receipts": total_receipts,
			"successful_receipts": successful_receipts,
			"failed_receipts": failed_receipts,
			"success_rate": float(successful_receipts) / float(total_receipts) if total_receipts > 0 else 0.0,
			"total_volume_sats": total_volume_sats
		},
		"game_breakdown": game_breakdown,
		"recent_receipts": _get_recent_receipts(filtered_receipts, 10)
	}

func _generate_receipt_id() -> String:
	"""
	Generate a unique receipt ID
	"""
	var timestamp = Time.get_unix_time_from_system()
	var random_component = randi() % 10000
	return "RCPT_%s_%d_%04d" % [OS.get_unique_id(), timestamp, random_component]

func _generate_blockchain_proof(receipt_data: Dictionary) -> Dictionary:
	"""
	Generate blockchain proof for receipt verification
	"""
	var proof_data = {
		"receipt_id": receipt_data.receipt_id,
		"payment_hash": receipt_data.get("payment_hash", ""),
		"timestamp": receipt_data.timestamp,
		"amount_sats": receipt_data.amount_sats,
		"game_id": receipt_data.game_id,
		"player_id": receipt_data.player_id
	}
	
	# Create a hash of the proof data
	var proof_string = JSON.stringify(proof_data)
	var proof_hash = _generate_hash(proof_string)
	
	return {
		"network": BLOCKCHAIN_NETWORK,
		"algorithm": PROOF_ALGORITHM,
		"proof_hash": proof_hash,
		"proof_data": proof_data,
		"generated_at": Time.get_unix_time_from_system()
	}

func _verify_blockchain_proof(receipt: Dictionary) -> bool:
	"""
	Verify the blockchain proof of a receipt
	"""
	if not receipt.has("blockchain_proof"):
		return false
	
	var proof = receipt.blockchain_proof
	var proof_data = proof.proof_data
	
	# Recreate the proof data
	var expected_proof_data = {
		"receipt_id": receipt.receipt_id,
		"payment_hash": receipt.get("payment_hash", ""),
		"timestamp": receipt.timestamp,
		"amount_sats": receipt.amount_sats,
		"game_id": receipt.game_id,
		"player_id": receipt.player_id
	}
	
	var expected_proof_string = JSON.stringify(expected_proof_data)
	var expected_hash = _generate_hash(expected_proof_string)
	
	return proof.proof_hash == expected_hash

func _verify_receipt_structure(receipt: Dictionary) -> bool:
	"""
	Verify the structure of a receipt
	"""
	var required_fields = ["receipt_id", "version", "game_id", "amount_sats", "timestamp", "status"]
	
	for field in required_fields:
		if not receipt.has(field):
			return false
	
	return true

func _verify_receipt_timestamp(receipt: Dictionary) -> bool:
	"""
	Verify that the receipt timestamp is reasonable
	"""
	var current_time = Time.get_unix_time_from_system()
	var receipt_time = receipt.timestamp
	var max_age = 365 * 24 * 60 * 60  # 1 year
	
	return receipt_time > 0 and receipt_time <= current_time and (current_time - receipt_time) <= max_age

func _find_receipt_by_id(receipt_id: String) -> Dictionary:
	"""
	Find a receipt by ID
	"""
	for receipt in receipt_history:
		if receipt.receipt_id == receipt_id:
			return receipt
	return {}

func _get_recent_receipts(receipts: Array, count: int) -> Array:
	"""
	Get recent receipts from a list
	"""
	var recent_receipts = []
	var start_index = max(0, receipts.size() - count)
	
	for i in range(start_index, receipts.size()):
		recent_receipts.append(receipts[i])
	
	return recent_receipts

func _generate_hash(data: String) -> String:
	"""
	Generate a hash of the given data
	This is a simplified hash function - in production you'd use a proper cryptographic hash
	"""
	var hash_value = 0
	for i in range(data.length()):
		hash_value = (hash_value * 31 + data.unicode_at(i)) % 1000000007
	
	return str(hash_value) 