extends RefCounted
class_name CraftingSystem

const RECIPES := {
	"healing_poultice": {
		"name": "Cataplasma",
		"inputs": {1: 3},
		"output": 1,
		"effect": "heal",
		"amount": 4
	},
	"trail_ration": {
		"name": "Ração de trilha",
		"inputs": {1: 2, 2: 1},
		"output": 1,
		"effect": "food",
		"amount": 5
	}
}

static func recipe_ids() -> Array[String]:
	return ["healing_poultice", "trail_ration"]

static func recipe(recipe_id: String) -> Dictionary:
	if not RECIPES.has(recipe_id):
		return {}
	return RECIPES[recipe_id].duplicate(true)

static func can_craft(recipe_id: String, inventory: PlayerInventory) -> bool:
	if not RECIPES.has(recipe_id):
		return false
	var definition: Dictionary = RECIPES[recipe_id]
	if not inventory.can_add_item(recipe_id, int(definition.output)):
		return false
	for block_id in definition.inputs:
		if inventory.count(int(block_id)) < int(definition.inputs[block_id]):
			return false
	return true

static func craft(recipe_id: String, inventory: PlayerInventory) -> bool:
	if not can_craft(recipe_id, inventory):
		return false
	var definition: Dictionary = RECIPES[recipe_id]
	for block_id in definition.inputs:
		if not inventory.remove_block(int(block_id), int(definition.inputs[block_id])):
			return false
	return inventory.add_item(recipe_id, int(definition.output))
