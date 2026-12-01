extends RefCounted
class_name BlockCatalog

const DEFINITIONS := {
	0: {"name": "Ar", "color": Color(0.0, 0.0, 0.0, 0.0), "placeable": false},
	1: {"name": "Grama", "color": Color(0.25, 0.62, 0.28), "placeable": true},
	2: {"name": "Terra", "color": Color(0.42, 0.29, 0.18), "placeable": true},
	3: {"name": "Pedra", "color": Color(0.42, 0.45, 0.48), "placeable": true}
}

static func hotbar_block_ids() -> Array[int]:
	return [1, 2, 3]

static func display_name(block_id: int) -> String:
	if not DEFINITIONS.has(block_id):
		return "Desconhecido"
	return str(DEFINITIONS[block_id]["name"])

static func color_for(block_id: int) -> Color:
	if not DEFINITIONS.has(block_id):
		return Color.WHITE
	return DEFINITIONS[block_id]["color"]

static func is_known(block_id: int) -> bool:
	return DEFINITIONS.has(block_id)

static func is_placeable(block_id: int) -> bool:
	return DEFINITIONS.has(block_id) and bool(DEFINITIONS[block_id]["placeable"])
