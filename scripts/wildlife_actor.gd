extends Node3D
class_name WildlifeActor

var species_id := "rabbit"
var move_speed := 1.2
var wander_timer := 0.0
var direction := Vector3.ZERO
var world: Node
var rng := RandomNumberGenerator.new()

func configure(next_species: String, terrain: Node, start_position: Vector3, seed_value: int) -> void:
	species_id = next_species
	world = terrain
	position = start_position
	rng.seed = seed_value
	_build_visual()
	_choose_direction()

func _process(delta: float) -> void:
	wander_timer -= delta
	if wander_timer <= 0.0 or direction.length_squared() < 0.001:
		_choose_direction()
	var next_position := global_position + direction * move_speed * delta
	next_position.x = clampf(next_position.x, 1.0, 22.0)
	next_position.z = clampf(next_position.z, 1.0, 22.0)
	if is_instance_valid(world) and world.has_method("get_surface_height"):
		next_position.y = float(world.call("get_surface_height", floori(next_position.x), floori(next_position.z))) + 0.05
	global_position = next_position
	if direction.length_squared() > 0.001:
		rotation.y = atan2(direction.x, direction.z)

func _choose_direction() -> void:
	direction = Vector3(rng.randf_range(-1.0, 1.0), 0.0, rng.randf_range(-1.0, 1.0)).normalized()
	wander_timer = rng.randf_range(2.0, 5.0)

func _build_visual() -> void:
	var colors := {
		"rabbit": Color(0.72, 0.62, 0.5),
		"deer": Color(0.55, 0.34, 0.19),
		"fox": Color(0.86, 0.34, 0.12),
		"capybara": Color(0.48, 0.34, 0.22),
		"parrot": Color(0.15, 0.68, 0.32),
		"turtle": Color(0.25, 0.48, 0.25)
	}
	var body := MeshInstance3D.new()
	var body_mesh := SphereMesh.new()
	body_mesh.radius = 0.38 if species_id != "deer" else 0.48
	body_mesh.height = body_mesh.radius * 1.8
	body.mesh = body_mesh
	var body_material := StandardMaterial3D.new()
	body_material.albedo_color = colors.get(species_id, Color(0.76, 0.62, 0.42))
	body.mesh.material = body_material
	body.position.y = 0.38
	add_child(body)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.2
	head_mesh.height = 0.4
	head.mesh = head_mesh
	head.mesh.material = body_material
	head.position = Vector3(0.0, 0.58, 0.3)
	add_child(head)
	var eye_material := StandardMaterial3D.new()
	eye_material.albedo_color = Color(0.08, 0.06, 0.04)
	for side in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.035
		eye.mesh = eye_mesh
		eye.mesh.material = eye_material
		eye.position = Vector3(side * 0.105, 0.62, 0.47)
		add_child(eye)
