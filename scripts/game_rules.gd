extends RefCounted
class_name GameRules

enum Mode {
	SURVIVAL = 0,
	CREATIVE = 1
}

var mode: int = Mode.SURVIVAL

func toggle_mode() -> int:
	mode = Mode.CREATIVE if mode == Mode.SURVIVAL else Mode.SURVIVAL
	return mode

func set_mode(next_mode: int) -> bool:
	if next_mode != Mode.SURVIVAL and next_mode != Mode.CREATIVE:
		return false
	mode = next_mode
	return true

func is_creative() -> bool:
	return mode == Mode.CREATIVE

func display_name() -> String:
	return "Creative" if is_creative() else "Survival"
