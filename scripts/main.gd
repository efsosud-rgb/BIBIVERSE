extends Node3D

const VoxelWorld = preload("res://scripts/voxel_world.gd")
const PlayerController = preload("res://scripts/player_controller.gd")

func _ready() -> void:
	_setup_environment()
	var world = VoxelWorld.new()
	world.name = "VoxelWorld"
	add_child(world)
	var player = PlayerController.new()
	player.name = "Player"
	player.position = Vector3(8.0, 12.0, 8.0)
	player.block_interaction_requested.connect(_on_block_interaction_requested.bind(world))
	add_child(player)
	_create_mobile_controls()

func _on_block_interaction_requested(world_position: Vector3i, place_block: bool, world: VoxelWorld) -> void:
	if place_block:
		world.set_block(world_position, VoxelChunk.BlockId.STONE)
	else:
		world.set_block(world_position, VoxelChunk.BlockId.AIR)

func _setup_environment() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55.0, -30.0, 0.0)
	sun.light_energy = 1.15
	add_child(sun)
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.79, 0.9)
	environment.ambient_light_energy = 0.7
	world_environment.environment = environment
	add_child(world_environment)

func _create_mobile_controls() -> void:
	var layer := CanvasLayer.new()
	layer.name = "MobileControls"
	add_child(layer)
	var panel := Control.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(panel)
	_add_touch_button(panel, "◀", "move_left", Vector2(28, -112))
	_add_touch_button(panel, "▶", "move_right", Vector2(148, -112))
	_add_touch_button(panel, "▲", "move_forward", Vector2(88, -172))
	_add_touch_button(panel, "▼", "move_back", Vector2(88, -52))
	_add_touch_button(panel, "PULAR", "jump", Vector2(-132, -112), true)
	_add_touch_button(panel, "CÂMERA", "toggle_camera", Vector2(-132, -190), true)
	_add_touch_button(panel, "QUEBRAR", "break_block", Vector2(-132, -268), true)
	_add_touch_button(panel, "COLOCAR", "place_block", Vector2(-132, -346), true)

func _add_touch_button(parent: Control, caption: String, action: String, offset: Vector2, right_side := false) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(76, 56) if not right_side else Vector2(104, 64)
	button.modulate = Color(1, 1, 1, 0.78)
	if right_side:
		button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		button.position = offset
	else:
		button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		button.position = offset
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	parent.add_child(button)
