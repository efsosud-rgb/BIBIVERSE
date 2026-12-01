extends RefCounted
class_name PlayerInventory

const STACK_LIMIT := 99
const SAVE_VERSION := 1
const BLOCK_IDS := [1, 2, 3]

var counts: Dictionary = {1: 0, 2: 0, 3: 0}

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

func serialize() -> Dictionary:
	var serialized_counts := {}
	for block_id in BLOCK_IDS:
		serialized_counts[str(block_id)] = count(block_id)
	return {"version": SAVE_VERSION, "counts": serialized_counts}

func can_load_data(data: Variant) -> bool:
	if not data is Dictionary or int(data.get("version", -1)) != SAVE_VERSION:
		return false
	var serialized_counts: Variant = data.get("counts", null)
	if not serialized_counts is Dictionary:
		return false
	for key in serialized_counts:
		var block_id := int(key)
		var amount := int(serialized_counts[key])
		if not BLOCK_IDS.has(block_id) or amount < 0 or amount > STACK_LIMIT:
			return false
	return true

func load_data(data: Variant) -> bool:
	if not can_load_data(data):
		return false
	var serialized_counts: Dictionary = data["counts"]
	counts = {1: 0, 2: 0, 3: 0}
	for key in serialized_counts:
		counts[int(key)] = int(serialized_counts[key])
	return true
