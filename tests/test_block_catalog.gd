extends SceneTree

const BlockCatalogScript = preload("res://scripts/block_catalog.gd")

var checks := 0
var failures := 0

func _initialize() -> void:
	var ids := BlockCatalogScript.hotbar_block_ids()
	_check(ids.size() == 3, "hotbar exposes three starter blocks")
	_check(ids[0] == 1 and ids[1] == 2 and ids[2] == 3, "hotbar IDs are stable")
	_check(BlockCatalogScript.display_name(1) == "Grama", "grass has a localized name")
	_check(BlockCatalogScript.display_name(2) == "Terra", "dirt has a localized name")
	_check(BlockCatalogScript.display_name(3) == "Pedra", "stone has a localized name")
	_check(BlockCatalogScript.is_placeable(3), "stone is placeable")
	_check(not BlockCatalogScript.is_placeable(0), "air cannot be placed")
	_check(not BlockCatalogScript.is_known(99), "unknown block IDs are rejected")
	print("BLOCK_CATALOG_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + description)
