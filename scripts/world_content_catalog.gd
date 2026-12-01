extends RefCounted
class_name WorldContentCatalog

const ANIMALS := {
	"rabbit": {"name": "Coelho", "habitat": "campina", "temperament": "arisco", "drops": ["fiber"]},
	"deer": {"name": "Cervo", "habitat": "floresta", "temperament": "pacifico", "drops": ["fiber"]},
	"fox": {"name": "Raposa", "habitat": "floresta", "temperament": "arisco", "drops": []},
	"capybara": {"name": "Capivara", "habitat": "rio", "temperament": "pacifico", "drops": []},
	"parrot": {"name": "Papagaio", "habitat": "floresta", "temperament": "curioso", "drops": []},
	"turtle": {"name": "Tartaruga", "habitat": "praia", "temperament": "pacifico", "drops": []}
}
const TOOLS := {
	"wooden_pickaxe": {"name": "Picareta de madeira", "purpose": "mineração", "tier": 1},
	"stone_pickaxe": {"name": "Picareta de pedra", "purpose": "mineração", "tier": 2},
	"wooden_axe": {"name": "Machado de madeira", "purpose": "coleta", "tier": 1},
	"builder_hammer": {"name": "Martelo de construção", "purpose": "construção", "tier": 1},
	"explorer_lantern": {"name": "Lanterna de exploradora", "purpose": "exploração", "tier": 1}
}
const CLOTHING := {
	"explorer_hat": {"name": "Chapéu de exploradora", "slot": "head"},
	"trail_outfit": {"name": "Roupa de trilha", "slot": "body"},
	"raincoat": {"name": "Capa de chuva", "slot": "body"},
	"warm_scarf": {"name": "Cachecol quentinho", "slot": "accessory"},
	"adventure_boots": {"name": "Botas de aventura", "slot": "feet"}
}
const BUILDING_PIECES := {
	"wood_wall": {"name": "Parede de madeira", "category": "structure"},
	"wood_floor": {"name": "Piso de madeira", "category": "structure"},
	"wood_roof": {"name": "Telhado de madeira", "category": "structure"},
	"wood_door": {"name": "Porta de madeira", "category": "functional"},
	"campfire": {"name": "Fogueira", "category": "decoration"}
}
const REWARDS := {
	"first_shelter": {"name": "Primeiro abrigo", "description": "Construa seu primeiro abrigo", "reward": "explorer_hat"},
	"wildlife_friend": {"name": "Amiga da natureza", "description": "Encontre três espécies de animais", "reward": "warm_scarf"},
	"volcano_scout": {"name": "Exploradora do vulcão", "description": "Chegue à região vulcânica", "reward": "raincoat"}
}
const TREASURES := {
	"buried_chest": {"name": "Baú enterrado", "rarity": "common", "loot": ["fiber", "stone"]},
	"ancient_cache": {"name": "Tesouro antigo", "rarity": "rare", "loot": ["explorer_hat", "explorer_lantern"]},
	"volcanic_relic": {"name": "Relíquia vulcânica", "rarity": "legendary", "loot": ["volcanic_crystal"]}
}
const VOLCANO := {
	"name": "Vulcão Rubro",
	"biome": "volcanic",
	"hazards": ["lava", "eruption", "hot_ground"],
	"resources": ["volcanic_rock", "volcanic_crystal"],
	"eruption_warning_seconds": 20.0
}

static func animal(animal_id: String) -> Dictionary:
	return ANIMALS.get(animal_id, {}).duplicate(true)

static func tool(tool_id: String) -> Dictionary:
	return TOOLS.get(tool_id, {}).duplicate(true)

static func clothing(clothing_id: String) -> Dictionary:
	return CLOTHING.get(clothing_id, {}).duplicate(true)

static func reward(reward_id: String) -> Dictionary:
	return REWARDS.get(reward_id, {}).duplicate(true)

static func treasure(treasure_id: String) -> Dictionary:
	return TREASURES.get(treasure_id, {}).duplicate(true)

static func building_piece(piece_id: String) -> Dictionary:
	return BUILDING_PIECES.get(piece_id, {}).duplicate(true)

static func volcano_definition() -> Dictionary:
	return VOLCANO.duplicate(true)
