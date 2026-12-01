extends RefCounted
class_name PlayerVitals

const VERSION := 1
const MAX_HEALTH := 20
const MAX_HUNGER := 20
const HUNGER_INTERVAL := 90.0
const STARVATION_INTERVAL := 10.0

var health := MAX_HEALTH
var hunger := MAX_HUNGER
var hunger_elapsed := 0.0
var starvation_elapsed := 0.0

func is_alive() -> bool:
	return health > 0

func take_damage(amount: int) -> int:
	if amount <= 0 or not is_alive():
		return health
	health = maxi(0, health - amount)
	return health

func heal(amount: int) -> int:
	if amount <= 0 or not is_alive():
		return health
	health = mini(MAX_HEALTH, health + amount)
	return health

func consume_food(amount: int) -> int:
	if amount <= 0:
		return hunger
	hunger = mini(MAX_HUNGER, hunger + amount)
	return hunger

func advance_survival(delta: float) -> void:
	if delta <= 0.0 or not is_alive():
		return
	hunger_elapsed += delta
	while hunger_elapsed >= HUNGER_INTERVAL:
		hunger_elapsed -= HUNGER_INTERVAL
		hunger = maxi(0, hunger - 1)
	if hunger == 0:
		starvation_elapsed += delta
		while starvation_elapsed >= STARVATION_INTERVAL:
			starvation_elapsed -= STARVATION_INTERVAL
			take_damage(1)
	else:
		starvation_elapsed = 0.0

func serialize() -> Dictionary:
	return {
		"version": VERSION,
		"health": health,
		"hunger": hunger,
		"hunger_elapsed": hunger_elapsed,
		"starvation_elapsed": starvation_elapsed
	}

func can_load_data(data: Variant) -> bool:
	if not data is Dictionary or int(data.get("version", -1)) != VERSION:
		return false
	if not data.get("health", null) is int or not data.get("hunger", null) is int:
		return false
	if int(data.health) < 0 or int(data.health) > MAX_HEALTH:
		return false
	if int(data.hunger) < 0 or int(data.hunger) > MAX_HUNGER:
		return false
	var hunger_time: Variant = data.get("hunger_elapsed", 0.0)
	var starvation_time: Variant = data.get("starvation_elapsed", 0.0)
	if not (hunger_time is int or hunger_time is float) or not (starvation_time is int or starvation_time is float):
		return false
	if float(hunger_time) < 0.0 or float(hunger_time) >= HUNGER_INTERVAL:
		return false
	if float(starvation_time) < 0.0 or float(starvation_time) >= STARVATION_INTERVAL:
		return false
	return true

func load_data(data: Variant) -> bool:
	if not can_load_data(data):
		return false
	health = int(data.health)
	hunger = int(data.hunger)
	hunger_elapsed = float(data.get("hunger_elapsed", 0.0))
	starvation_elapsed = float(data.get("starvation_elapsed", 0.0))
	return true
