extends SceneTree

const Wildlife = preload("res://scripts/wildlife_system.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	_check(Wildlife.is_supported_species("rabbit"), "rabbit species supported")
	_check(Wildlife.is_supported_species("turtle"), "turtle species supported")
	_check(not Wildlife.is_supported_species("dragon"), "unknown species rejected")
	var first := Wildlife.spawn_plan(1234, 6)
	var second := Wildlife.spawn_plan(1234, 6)
	_check(first.size() == 6, "spawn plan returns requested count")
	_check(first == second, "same seed produces deterministic wildlife")
	var capped := Wildlife.spawn_plan(7, 100)
	_check(capped.size() == 24, "spawn plan caps mobile population")
	var in_bounds := true
	for spawn in first:
		in_bounds = in_bounds and float(spawn.x) >= 1.0 and float(spawn.x) <= 22.0 and float(spawn.z) >= 1.0 and float(spawn.z) <= 22.0
	_check(in_bounds, "spawn points stay inside world bounds")
	print("WILDLIFE_SYSTEM_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + description)
