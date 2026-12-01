extends SceneTree

const VitalsScript = preload("res://scripts/player_vitals.gd")

var checks := 0
var failures := 0

func _initialize() -> void:
	var vitals = VitalsScript.new()
	_check(vitals.health == 20 and vitals.hunger == 20, "vitals start full")
	_check(vitals.take_damage(5) == 15, "damage reduces health")
	_check(vitals.heal(3) == 18, "healing restores health")
	_check(vitals.heal(99) == 20, "health is capped")
	_check(vitals.take_damage(0) == 20, "zero damage is ignored")
	_check(vitals.consume_food(4) == 20, "hunger cannot exceed maximum")
	vitals.hunger = 3
	vitals.advance_survival(180.0)
	_check(vitals.hunger == 1, "survival time drains hunger at configured interval")
	vitals.hunger = 0
	vitals.advance_survival(10.0)
	_check(vitals.health == 19, "starvation damages health")
	var saved := vitals.serialize()
	var restored = VitalsScript.new()
	_check(restored.load_data(saved), "vitals save data loads")
	_check(restored.health == 19 and restored.hunger == 0, "vitals roundtrip restores values")
	var invalid := saved.duplicate(true)
	invalid["health"] = 999
	_check(not restored.load_data(invalid), "out-of-range health is rejected")
	_check(restored.health == 19, "invalid data leaves vitals unchanged")
	print("PLAYER_VITALS_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + description)
