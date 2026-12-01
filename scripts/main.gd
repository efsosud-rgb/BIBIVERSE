extends Node3D

const VoxelWorld = preload("res://scripts/voxel_world.gd")
const PlayerController = preload("res://scripts/player_controller.gd")
const BlockCatalog = preload("res://scripts/block_catalog.gd")

var world: VoxelWorld
var selected_block_id := VoxelChunk.BlockId.STONE
var hotbar_buttons: Array[Button] = []
var status_label: Label

func _ready() -> void:
	_setup_environment()
	world = VoxelWorld.new()
	world.name = "VoxelWorld"
	add_child(world)
	var player = PlayerController.new()
	player.name = "Player"
	player.position = Vector3(8.0, 12.0, 8.0)
	player.block_interaction_requested.connect(_on_block_interaction_requested.bind(world))
	player.hotbar_slot_requested.connect(_select_hotbar_slot)
	add_child(player)
	_create_mobile_controls()
	_select_hotbar_slot(2)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("save_world"):
		_save_world()
	if Input.is_action_just_pressed("load_world"):
		_load_world()

func _on_block_interaction_requested(world_position: Vector3i, place_block: bool, target_world: VoxelWorld) -> void:
	if place_block:
		if BlockCatalog.is_placeable(selected_block_id):
			target_world.set_block(world_position, selected_block_id)
	else:
		target_world.set_block(world_position, VoxelChunk.BlockId.AIR)

func _select_hotbar_slot(slot_index: int) -> void:
	var block_ids := BlockCatalog.hotbar_block_ids()
	if slot_index < 0 or slot_index >= block_ids.size():
		return
	selected_block_id = block_ids[slot_index]
	for index in range(hotbar_buttons.size()):
		var button := hotbar_buttons[index]
		button.text = ("▶ " if index == slot_index else "") + BlockCatalog.display_name(block_ids[index])
		button.modulate = Color(1.0, 0.9, 0.55, 1.0) if index == slot_index else Color(1, 1, 1, 0.82)

func _save_world() -> void:
	var saved := world.save_world()
	_set_status("Mundo salvo" if saved else "Falha ao salvar")

func _load_world() -> void:
	var loaded := world.load_world()
	_set_status("Mundo carregado" if loaded else "Save não encontrado ou inválido")

func _set_status(message: String) -> void:
	if status_label:
		status_label.text = message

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
	_create_hotbar(panel)
	_create_save_controls(panel)

func _create_hotbar(parent: Control) -> void:
	var container := HBoxContainer.new()
	container.name = "Hotbar"
	container.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	container.position = Vector2(-174, -82)
	container.mouse_filter = Control.MOUSE_FILTER_STOP
	container.add_theme_constant_override("separation", 6)
	parent.add_child(container)
	var block_ids := BlockCatalog.hotbar_block_ids()
	for index in range(block_ids.size()):
		var button := Button.new()
		button.custom_minimum_size = Vector2(108, 54)
		button.pressed.connect(_select_hotbar_slot.bind(index))
		container.add_child(button)
		hotbar_buttons.append(button)

func _create_save_controls(parent: Control) -> void:
	var save_button := Button.new()
	save_button.text = "SALVAR"
	save_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	save_button.position = Vector2(-220, 18)
	save_button.custom_minimum_size = Vector2(96, 44)
	save_button.pressed.connect(_save_world)
	parent.add_child(save_button)

	var load_button := Button.new()
	load_button.text = "CARREGAR"
	load_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	load_button.position = Vector2(-116, 18)
	load_button.custom_minimum_size = Vector2(104, 44)
	load_button.pressed.connect(_load_world)
	parent.add_child(load_button)

	status_label = Label.new()
	status_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	status_label.position = Vector2(18, 18)
	status_label.text = "BIBIVERSE"
	parent.add_child(status_label)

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
