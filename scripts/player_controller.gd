extends CharacterBody3D
class_name PlayerController

signal camera_mode_changed(camera_mode: int)
signal block_interaction_requested(world_position: Vector3i, place_block: bool)
signal hotbar_slot_requested(slot_index: int)
signal game_mode_toggle_requested

const MOVE_SPEED := 5.5
const FLY_SPEED := 5.5
const JUMP_VELOCITY := 5.0
const LOOK_SENSITIVITY := 0.003
const THIRD_PERSON_DISTANCE := 4.5
const CAMERA_FIRST_PERSON := 0
const CAMERA_THIRD_PERSON_BACK := 1
const CAMERA_THIRD_PERSON_FRONT := 2
const PLACE_BLOCK_ID := VoxelChunk.BlockId.STONE

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var camera: Camera3D
var camera_pivot: Node3D
var camera_arm: SpringArm3D
var camera_mode := CAMERA_FIRST_PERSON
var block_raycast: RayCast3D
var selection_marker: MeshInstance3D
var selected_block_position := Vector3i.ZERO
var has_block_target := false
var creative_mode := false
var weather_multiplier := 1.0

func _ready() -> void:
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.8
	var collision := CollisionShape3D.new()
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)

	camera_pivot = Node3D.new()
	camera_pivot.name = "CameraPivot"
	camera_pivot.position.y = 1.55
	add_child(camera_pivot)

	camera_arm = SpringArm3D.new()
	camera_arm.name = "CameraCollisionArm"
	camera_arm.spring_length = 0.0
	camera_arm.margin = 0.2
	camera_arm.collision_mask = 1
	camera_pivot.add_child(camera_arm)

	camera = Camera3D.new()
	camera.name = "PlayerCamera"
	camera.current = true
	camera_arm.add_child(camera)
	_set_camera_mode(CAMERA_FIRST_PERSON)

	block_raycast = RayCast3D.new()
	block_raycast.name = "BlockRaycast"
	block_raycast.target_position = Vector3(0.0, 0.0, -6.0)
	block_raycast.collision_mask = 1
	block_raycast.enabled = true
	camera.add_child(block_raycast)
	_create_selection_marker()

func set_weather_multiplier(multiplier: float) -> void:
	weather_multiplier = clampf(multiplier, 0.5, 1.5)

func set_creative_mode(enabled: bool) -> void:
	creative_mode = enabled
	if creative_mode:
		velocity.y = 0.0

func _physics_process(delta: float) -> void:
	if creative_mode:
		var vertical_input := float(Input.is_action_pressed("jump")) - float(Input.is_action_pressed("descend"))
		velocity.y = vertical_input * FLY_SPEED
	elif not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = JUMP_VELOCITY

	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
	if direction.length_squared() > 0.001:
		velocity.x = direction.x * MOVE_SPEED * weather_multiplier
		velocity.z = direction.z * MOVE_SPEED * weather_multiplier
	else:
		velocity.x = move_toward(velocity.x, 0.0, MOVE_SPEED)
		velocity.z = move_toward(velocity.z, 0.0, MOVE_SPEED)
	move_and_slide()

func _process(_delta: float) -> void:
	_update_block_target()
	if Input.is_action_just_pressed("toggle_camera"):
		cycle_camera_mode()
	if Input.is_action_just_pressed("break_block"):
		_perform_block_action(false)
	if Input.is_action_just_pressed("place_block"):
		_perform_block_action(true)
	if Input.is_action_just_pressed("toggle_game_mode"):
		game_mode_toggle_requested.emit()
	for slot_index in range(3):
		if Input.is_action_just_pressed("hotbar_slot_%d" % (slot_index + 1)):
			hotbar_slot_requested.emit(slot_index)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_rotate_view(event.relative)
	elif event is InputEventScreenDrag:
		_rotate_view(event.relative)

func _create_selection_marker() -> void:
	selection_marker = MeshInstance3D.new()
	selection_marker.name = "BlockSelection"
	var box := BoxMesh.new()
	box.size = Vector3.ONE * 1.025
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(1.0, 0.82, 0.18, 1.0)
	material.wireframe = true
	box.material = material
	selection_marker.mesh = box
	selection_marker.visible = false
	add_child(selection_marker)

func _update_block_target() -> void:
	block_raycast.force_raycast_update()
	has_block_target = block_raycast.is_colliding()
	selection_marker.visible = has_block_target
	if not has_block_target:
		return
	var point := block_raycast.get_collision_point()
	var normal := block_raycast.get_collision_normal()
	selected_block_position = Vector3i((point - normal * 0.01).floor())
	selection_marker.global_position = Vector3(selected_block_position) + Vector3.ONE * 0.5

func _perform_block_action(place_block: bool) -> void:
	_update_block_target()
	if not has_block_target:
		return
	var target := selected_block_position
	if place_block:
		var normal := block_raycast.get_collision_normal()
		target = Vector3i((block_raycast.get_collision_point() + normal * 0.01).floor())
	block_interaction_requested.emit(target, place_block)

func cycle_camera_mode() -> int:
	_set_camera_mode((camera_mode + 1) % 3)
	return camera_mode

func set_camera_mode(mode: int) -> bool:
	if mode < CAMERA_FIRST_PERSON or mode > CAMERA_THIRD_PERSON_FRONT:
		return false
	_set_camera_mode(mode)
	return true

func camera_mode_name() -> String:
	match camera_mode:
		CAMERA_FIRST_PERSON:
			return "Primeira pessoa"
		CAMERA_THIRD_PERSON_BACK:
			return "Terceira pessoa — atrás"
		CAMERA_THIRD_PERSON_FRONT:
			return "Terceira pessoa — frente"
	return "Câmera desconhecida"

func _set_camera_mode(mode: int) -> void:
	camera_mode = mode
	camera_arm.spring_length = 0.0 if mode == CAMERA_FIRST_PERSON else THIRD_PERSON_DISTANCE
	camera.rotation = Vector3.ZERO
	if mode == CAMERA_THIRD_PERSON_FRONT:
		camera.rotation.y = PI
	camera.near = 0.05
	camera_mode_changed.emit(camera_mode)

func _rotate_view(relative: Vector2) -> void:
	rotate_y(-relative.x * LOOK_SENSITIVITY)
	camera_pivot.rotate_x(-relative.y * LOOK_SENSITIVITY)
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x, deg_to_rad(-80), deg_to_rad(80))
