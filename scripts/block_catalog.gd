extends RefCounted
class_name BlockCatalog

const DEFINITIONS := {
	0: {"name": "Ar", "color": Color(0.0, 0.0, 0.0, 0.0), "placeable": false},
	1: {"name": "Grama", "color": Color(0.25, 0.62, 0.28), "placeable": true},
	2: {"name": "Terra", "color": Color(0.42, 0.29, 0.18), "placeable": true},
	3: {"name": "Pedra", "color": Color(0.42, 0.45, 0.48), "placeable": true},
	4: {"name": "Basalto", "color": Color(0.19, 0.21, 0.23), "placeable": true},
	5: {"name": "Cinza vulcânica", "color": Color(0.48, 0.43, 0.4), "placeable": true},
	6: {"name": "Obsidiana", "color": Color(0.16, 0.09, 0.22), "placeable": true},
	7: {"name": "Lava", "color": Color(1.0, 0.24, 0.035), "placeable": false},
	8: {"name": "Cristal rubro", "color": Color(0.95, 0.12, 0.28), "placeable": true}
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
