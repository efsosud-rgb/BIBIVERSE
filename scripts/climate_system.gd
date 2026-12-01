extends RefCounted
class_name ClimateSystem

enum Weather { CLEAR, RAIN, STORM, FOG, HEATWAVE }

const SAVE_VERSION := 1
const WEATHER_NAMES := {
	Weather.CLEAR: "Céu limpo",
	Weather.RAIN: "Chuva",
	Weather.STORM: "Tempestade",
	Weather.FOG: "Neblina",
	Weather.HEATWAVE: "Onda de calor"
}
const WEATHER_DURATIONS := {
	Weather.CLEAR: 180.0,
	Weather.RAIN: 120.0,
	Weather.STORM: 75.0,
	Weather.FOG: 90.0,
	Weather.HEATWAVE: 150.0
}
const WEATHER_CYCLE := [Weather.CLEAR, Weather.RAIN, Weather.FOG, Weather.STORM, Weather.HEATWAVE]

var weather: int = Weather.CLEAR
var elapsed := 0.0
var cycle_index := 0

func advance(delta: float) -> int:
	if delta <= 0.0:
		return weather
	elapsed += delta
	while elapsed >= float(WEATHER_DURATIONS[weather]):
		elapsed -= float(WEATHER_DURATIONS[weather])
		cycle_index = (cycle_index + 1) % WEATHER_CYCLE.size()
		weather = WEATHER_CYCLE[cycle_index]
	return weather

func set_weather(next_weather: int) -> bool:
	if not WEATHER_NAMES.has(next_weather):
		return false
	weather = next_weather
	cycle_index = WEATHER_CYCLE.find(weather)
	elapsed = 0.0
	return true

func display_name() -> String:
	return str(WEATHER_NAMES.get(weather, "Desconhecido"))

func movement_multiplier() -> float:
	return 0.9 if weather == Weather.STORM else 1.0

func serialize() -> Dictionary:
	return {"version": SAVE_VERSION, "weather": weather, "elapsed": elapsed, "cycle_index": cycle_index}

func can_load_data(data: Variant) -> bool:
	if not data is Dictionary or int(data.get("version", -1)) != SAVE_VERSION:
		return false
	var next_weather: Variant = data.get("weather", -1)
	var next_elapsed: Variant = data.get("elapsed", -1.0)
	var next_index: Variant = data.get("cycle_index", -1)
	if not next_weather is int or not WEATHER_NAMES.has(next_weather):
		return false
	if not (next_elapsed is float or next_elapsed is int) or float(next_elapsed) < 0.0 or float(next_elapsed) >= float(WEATHER_DURATIONS[next_weather]):
		return false
	if not next_index is int or next_index < 0 or next_index >= WEATHER_CYCLE.size():
		return false
	return WEATHER_CYCLE[next_index] == next_weather

func load_data(data: Variant) -> bool:
	if not can_load_data(data):
		return false
	weather = int(data.weather)
	elapsed = float(data.elapsed)
	cycle_index = int(data.cycle_index)
	return true
