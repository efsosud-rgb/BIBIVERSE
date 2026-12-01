extends SceneTree

const Climate = preload("res://scripts/climate_system.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	var climate = Climate.new()
	_check(climate.display_name() == "Céu limpo", "starts with clear weather")
	_check(climate.set_weather(Climate.Weather.RAIN), "rain can be selected")
	_check(climate.display_name() == "Chuva", "rain display name")
	_check(climate.set_weather(Climate.Weather.STORM), "storm can be selected")
	_check(climate.movement_multiplier() < 1.0, "storm applies movement penalty")
	_check(not climate.set_weather(99), "unknown weather rejected")
	climate.set_weather(Climate.Weather.CLEAR)
	climate.advance(180.0)
	_check(climate.weather == Climate.Weather.RAIN, "weather advances through deterministic cycle")
	var saved := climate.serialize()
	var restored = Climate.new()
	_check(restored.load_data(saved), "climate save loads")
	_check(restored.weather == climate.weather, "climate roundtrip preserves weather")
	var invalid := saved.duplicate(true)
	invalid["elapsed"] = 999999.0
	_check(not restored.load_data(invalid), "invalid elapsed time rejected")
	_check(restored.weather == climate.weather, "invalid load preserves climate state")
	print("CLIMATE_SYSTEM_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + description)
