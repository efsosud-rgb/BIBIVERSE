extends RefCounted
class_name WildlifeSystem

const SPECIES := ["rabbit", "deer", "fox", "capybara", "parrot", "turtle"]

static func is_supported_species(species_id: String) -> bool:
	return SPECIES.has(species_id)

static func spawn_plan(seed_value: int, count: int) -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var result: Array[Dictionary] = []
	for index in range(clampi(count, 0, 24)):
		result.append({
			"species": SPECIES[rng.randi_range(0, SPECIES.size() - 1)],
			"x": rng.randf_range(1.0, 22.0),
			"z": rng.randf_range(1.0, 22.0)
		})
	return result
