extends RefCounted
class_name PlayerInventory

const STACK_LIMIT := 99
const SAVE_VERSION := 1
const BLOCK_IDS := [1, 2, 3]
const ITEM_IDS := ["healing_poultice", "trail_ration"]

var counts: Dictionary = {1: 0, 2: 0, 3: 0}
var item_counts: Dictionary = {"healing_poultice": 0, "trail_ration": 0}

func can_add_block(block_id: int, amount: int = 1) -> bool:
	if not BlockCatalog.is_placeable(block_id) or amount <= 0:
		return false
	return int(counts.get(block_id, 0)) + amount <= STACK_LIMIT

func add_block(block_id: int, amount: int = 1) -> bool:
	if not can_add_block(block_id, amount):
		return false
	counts[block_id] = int(counts.get(block_id, 0)) + amount
	return true

func remove_block(block_id: int, amount: int = 1) -> bool:
	if not BlockCatalog.is_placeable(block_id) or amount <= 0:
		return false
	var current := int(counts.get(block_id, 0))
	if current < amount:
		return false
	counts[block_id] = current - amount
	return true

func count(block_id: int) -> int:
	return int(counts.get(block_id, 0))

func can_add_item(item_id: String, amount: int = 1) -> bool:
	return ITEM_IDS.has(item_id) and amount > 0 and int(item_counts.get(item_id, 0)) + amount <= STACK_LIMIT

func add_item(item_id: String, amount: int = 1) -> bool:
	if not can_add_item(item_id, amount):
		return false
	item_counts[item_id] = int(item_counts.get(item_id, 0)) + amount
	return true

func remove_item(item_id: String, amount: int = 1) -> bool:
	if not ITEM_IDS.has(item_id) or amount <= 0:
		return false
	var current := int(item_counts.get(item_id, 0))
	if current < amount:
		return false
	item_counts[item_id] = current - amount
	return true

func item_count(item_id: String) -> int:
	return int(item_counts.get(item_id, 0))

func serialize() -> Dictionary:
	var serialized_counts := {}
	for block_id in BLOCK_IDS:
		serialized_counts[str(block_id)] = count(block_id)
	var serialized_items := {}
	for item_id in ITEM_IDS:
		serialized_items[item_id] = item_count(item_id)
	return {"version": SAVE_VERSION, "counts": serialized_counts, "items": serialized_items}

func can_load_data(data: Variant) -> bool:
	if not data is Dictionary or int(data.get("version", -1)) != SAVE_VERSION:
		return false
	var serialized_counts: Variant = data.get("counts", null)
	if not serialized_counts is Dictionary:
		return false
	for key in serialized_counts:
		var block_id := int(key)
		var amount: Variant = serialized_counts[key]
		if not BLOCK_IDS.has(block_id) or not amount is int or int(amount) < 0 or int(amount) > STACK_LIMIT:
			return false
	var serialized_items: Variant = data.get("items", {})
	if not serialized_items is Dictionary:
		return false
	for key in serialized_items:
		var amount: Variant = serialized_items[key]
		if not ITEM_IDS.has(str(key)) or not amount is int or int(amount) < 0 or int(amount) > STACK_LIMIT:
			return false
	return true

func load_data(data: Variant) -> bool:
	if not can_load_data(data):
		return false
	var serialized_counts: Dictionary = data["counts"]
	var serialized_items: Dictionary = data.get("items", {})
	counts = {1: 0, 2: 0, 3: 0}
	item_counts = {"healing_poultice": 0, "trail_ration": 0}
	for key in serialized_counts:
		counts[int(key)] = int(serialized_counts[key])
	for key in serialized_items:
		item_counts[str(key)] = int(serialized_items[key])
	return true
