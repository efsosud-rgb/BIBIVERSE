extends SceneTree

const Catalog = preload("res://scripts/world_content_catalog.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	_check(Catalog.animal("rabbit").get("habitat") == "campina", "animal habitat is catalogued")
	_check(Catalog.animal("missing").is_empty(), "unknown animal returns empty data")
	_check(Catalog.TOOLS.size() >= 5, "five starter tools are defined")
	_check(Catalog.clothing("raincoat").get("slot") == "body", "clothing has equipment slot")
	_check(Catalog.BUILDING_PIECES.has("wood_door"), "functional building pieces are available")
	_check(Catalog.reward("first_shelter").get("reward") == "explorer_hat", "reward unlock is defined")
	_check(Catalog.treasure("volcanic_relic").get("rarity") == "legendary", "hidden treasure rarity is defined")
	var volcano := Catalog.volcano_definition()
	_check(volcano.get("biome") == "volcanic", "volcano biome is defined")
	_check(volcano.get("hazards", []).has("eruption"), "volcano eruption hazard is defined")
	volcano["hazards"].clear()
	_check(Catalog.volcano_definition().get("hazards", []).size() > 0, "catalog returns defensive copies")
	print("WORLD_CONTENT_CATALOG_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + description)
