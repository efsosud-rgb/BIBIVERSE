extends SceneTree

const GameRulesScript = preload("res://scripts/game_rules.gd")

var checks := 0
var failures := 0

func _initialize() -> void:
	var rules = GameRulesScript.new()
	_check(rules.mode == GameRulesScript.Mode.SURVIVAL, "game starts in Survival mode")
	_check(not rules.is_creative(), "Survival is not Creative")
	_check(rules.display_name() == "Survival", "Survival mode has a display name")
	_check(rules.toggle_mode() == GameRulesScript.Mode.CREATIVE, "mode toggle enters Creative")
	_check(rules.is_creative(), "Creative mode is active")
	_check(rules.display_name() == "Creative", "Creative mode has a display name")
	_check(rules.toggle_mode() == GameRulesScript.Mode.SURVIVAL, "mode toggle returns to Survival")
	_check(not rules.set_mode(99), "unknown game modes are rejected")
	print("GAME_RULES_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + description)
