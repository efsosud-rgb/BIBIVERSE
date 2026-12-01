extends SceneTree

const InventoryScript = preload("res://scripts/player_inventory.gd")
const Crafting = preload("res://scripts/crafting_system.gd")
const VitalsScript = preload("res://scripts/player_vitals.gd")

var checks := 0
var failures := 0

func _initialize() -> void:
	var inventory = InventoryScript.new()
	_check(not Crafting.craft("healing_poultice", inventory), "cannot craft without materials")
	_check(inventory.add_block(1, 3), "materials can be collected")
	_check(Crafting.can_craft("healing_poultice", inventory), "recipe availability checks ingredients")
	_check(Crafting.craft("healing_poultice", inventory), "healing poultice can be crafted")
	_check(inventory.count(1) == 0, "crafting consumes required ingredients")
	_check(inventory.item_count("healing_poultice") == 1, "crafting creates one poultice")
	_check(not Crafting.craft("unknown_recipe", inventory), "unknown recipes are rejected")
	var vitals = VitalsScript.new()
	vitals.take_damage(8)
	_check(inventory.remove_item("healing_poultice"), "crafted item can be consumed")
	vitals.heal(4)
	_check(vitals.health == 16, "poultice effect restores health")
	_check(inventory.add_block(1, 2) and inventory.add_block(2, 1), "ration ingredients can be collected")
	_check(Crafting.craft("trail_ration", inventory), "trail ration can be crafted")
	_check(inventory.item_count("trail_ration") == 1, "ration output is stored")
	vitals.hunger = 8
	vitals.consume_food(5)
	_check(vitals.hunger == 13, "ration effect restores hunger")
	var saved := inventory.serialize()
	var restored = InventoryScript.new()
	_check(restored.load_data(saved), "crafted items persist through inventory save")
	_check(restored.item_count("trail_ration") == 1, "saved item count is restored")
	var invalid := saved.duplicate(true)
	invalid["items"] = {"unknown_item": 1}
	_check(not restored.load_data(invalid), "unknown saved items are rejected")
	_check(restored.item_count("trail_ration") == 1, "invalid item save leaves inventory unchanged")
	print("CRAFTING_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + description)
