extends SceneTree

const InventoryScript = preload("res://scripts/player_inventory.gd")

var checks := 0
var failures := 0

func _initialize() -> void:
	var inventory = InventoryScript.new()
	_check(inventory.count(3) == 0, "inventory starts empty")
	_check(inventory.add_block(3), "inventory accepts a known block")
	_check(inventory.count(3) == 1, "adding a block increments its count")
	_check(inventory.remove_block(3), "inventory removes an available block")
	_check(inventory.count(3) == 0, "removing a block decrements its count")
	_check(not inventory.remove_block(3), "inventory cannot remove unavailable blocks")
	_check(not inventory.add_block(0), "air cannot be collected")
	_check(inventory.add_block(2, 99), "inventory accepts a full stack")
	_check(not inventory.can_add_block(2), "inventory enforces the stack limit")
	var saved := inventory.serialize()
	var restored = InventoryScript.new()
	_check(restored.load_data(saved), "inventory save data loads")
	_check(restored.count(2) == 99, "inventory roundtrip restores stack count")
	var invalid := saved.duplicate(true)
	invalid["version"] = 77
	_check(not restored.load_data(invalid), "unsupported inventory versions are rejected")
	_check(restored.count(2) == 99, "invalid inventory data leaves counts unchanged")
	print("PLAYER_INVENTORY_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + description)
