extends Node3D
class_name WildlifeManager

const Actor = preload("res://scripts/wildlife_actor.gd")
const SPAWN_SPECIES := ["rabbit", "deer", "fox", "capybara", "parrot", "turtle"]

var terrain: Node

func configure(world: Node) -> void:
	terrain = world

func _ready() -> void:
	if not is_instance_valid(terrain):
		return
	var spawn_points := [
		Vector2(4.0, 5.0), Vector2(8.0, 17.0), Vector2(15.0, 6.0),
		Vector2(19.0, 18.0), Vector2(11.0, 10.0), Vector2(21.0, 10.0)
	]
	for index in range(SPAWN_SPECIES.size()):
		var point: Vector2 = spawn_points[index]
		var actor = Actor.new()
		actor.name = SPAWN_SPECIES[index].capitalize()
		var height: int = int(terrain.call("get_surface_height", floori(point.x), floori(point.y)))
		actor.configure(SPAWN_SPECIES[index], terrain, Vector3(point.x, float(height) + 0.05, point.y), 8100 + index * 97)
		add_child(actor)
