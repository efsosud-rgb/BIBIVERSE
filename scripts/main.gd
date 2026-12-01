extends Node3D

const VoxelWorld = preload("res://scripts/voxel_world.gd")
const PlayerController = preload("res://scripts/player_controller.gd")
const BlockCatalog = preload("res://scripts/block_catalog.gd")
const PlayerInventory = preload("res://scripts/player_inventory.gd")
const GameRules = preload("res://scripts/game_rules.gd")
const PlayerVitals = preload("res://scripts/player_vitals.gd")
const CraftingSystem = preload("res://scripts/crafting_system.gd")
const ClimateSystem = preload("res://scripts/climate_system.gd")
const WildlifeManager = preload("res://scripts/wildlife_manager.gd")
const SAVE_PATH := "user://worlds/slot_1.json"

var world: VoxelWorld
var inventory = PlayerInventory.new()
var game_rules = GameRules.new()
var vitals = PlayerVitals.new()
var climate = ClimateSystem.new()
var wildlife: WildlifeManager
var sun_light: DirectionalLight3D
var world_environment: WorldEnvironment
var rain_particles: CPUParticles3D
var player_controller: PlayerController
var selected_block_id := VoxelChunk.BlockId.STONE
var hotbar_buttons: Array[Button] = []
var status_label: Label
var camera_button: Button
var lava_damage_elapsed := 0.0

func _ready() -> void:
	_setup_environment()
	world = VoxelWorld.new()
	world.name = "VoxelWorld"
	add_child(world)
	wildlife = WildlifeManager.new()
	wildlife.name = "Wildlife"
	wildlife.configure(world)
	add_child(wildlife)
	player_controller = PlayerController.new()
	var player = player_controller
	player.name = "Player"
	player.position = Vector3(8.0, 12.0, 8.0)
	player.block_interaction_requested.connect(_on_block_interaction_requested.bind(world))
	player.hotbar_slot_requested.connect(_select_hotbar_slot)
	player.game_mode_toggle_requested.connect(_toggle_game_mode)
	player.set_creative_mode(game_rules.is_creative())
	add_child(player)
	_create_mobile_controls()
	_select_hotbar_slot(2)
	_update_hud()

func _process(delta: float) -> void:
	climate.advance(delta)
	_apply_weather_visuals()
	if is_instance_valid(rain_particles) and is_instance_valid(player_controller):
		rain_particles.global_position = player_controller.global_position + Vector3(0.0, 8.0, 0.0)
	if not game_rules.is_creative() and vitals.is_alive():
		vitals.advance_survival(delta)
		_check_lava_contact(delta)
		_update_hud()
	if Input.is_action_just_pressed("save_world"):
		_save_world()
	if Input.is_action_just_pressed("load_world"):
		_load_world()

func _on_block_interaction_requested(world_position: Vector3i, place_block: bool, target_world: VoxelWorld) -> void:
	if place_block:
		if not BlockCatalog.is_placeable(selected_block_id):
			return
		if not game_rules.is_creative() and inventory.count(selected_block_id) < 1:
			_set_status("Sem " + BlockCatalog.display_name(selected_block_id).to_lower() + " no inventário")
			return
		if target_world.set_block(world_position, selected_block_id):
			if not game_rules.is_creative():
				inventory.remove_block(selected_block_id)
			_update_hud()
	else:
		var removed_block_id := target_world.get_block(world_position)
		if removed_block_id == VoxelChunk.BlockId.AIR:
			return
		if not game_rules.is_creative() and not inventory.can_add_block(removed_block_id):
			_set_status("Pilha cheia")
			return
		if target_world.set_block(world_position, VoxelChunk.BlockId.AIR):
			if not game_rules.is_creative():
				inventory.add_block(removed_block_id)
			_update_hud()

func _select_hotbar_slot(slot_index: int) -> void:
	var block_ids := BlockCatalog.hotbar_block_ids()
	if slot_index < 0 or slot_index >= block_ids.size():
		return
	selected_block_id = block_ids[slot_index]
	_update_hud()

func _toggle_game_mode() -> void:
	game_rules.toggle_mode()
	if is_instance_valid(player_controller):
		player_controller.set_creative_mode(game_rules.is_creative())
	_update_hud()

func _check_lava_contact(delta: float) -> void:
	if not is_instance_valid(player_controller) or not is_instance_valid(world):
		return
	var feet := Vector3i(floori(player_controller.global_position.x), floori(player_controller.global_position.y - 0.8), floori(player_controller.global_position.z))
	if not world.is_lava_at(feet):
		lava_damage_elapsed = 0.0
		return
	lava_damage_elapsed += delta
	if lava_damage_elapsed >= 1.0:
		lava_damage_elapsed = 0.0
		vitals.take_damage(3)
		_set_status("Lava! Afaste-se para não se queimar")

func apply_player_damage(amount: int) -> void:
	if not game_rules.is_creative():
		vitals.take_damage(amount)
		_update_hud()

func feed_player(amount: int) -> void:
	vitals.consume_food(amount)
	_update_hud()

func craft_recipe(recipe_id: String) -> bool:
	if game_rules.is_creative() or not CraftingSystem.craft(recipe_id, inventory):
		_set_status("Materiais insuficientes ou crafting indisponível")
		return false
	_set_status("Item criado: " + str(CraftingSystem.recipe(recipe_id).get("name", recipe_id)))
	_update_hud()
	return true

func use_item(item_id: String) -> bool:
	if game_rules.is_creative() or inventory.item_count(item_id) < 1:
		_set_status("Item indisponível neste modo")
		return false
	var definition := CraftingSystem.recipe(item_id)
	if definition.is_empty():
		return false
	var effect := str(definition.get("effect", ""))
	if effect == "heal":
		if vitals.health >= PlayerVitals.MAX_HEALTH:
			_set_status("Vida já está cheia")
			return false
		vitals.heal(int(definition.get("amount", 0)))
	elif effect == "food":
		if vitals.hunger >= PlayerVitals.MAX_HUNGER:
			_set_status("Fome já está saciada")
			return false
		vitals.consume_food(int(definition.get("amount", 0)))
	else:
		return false
	inventory.remove_item(item_id)
	_set_status("Usado: " + str(definition.get("name", item_id)))
	_update_hud()
	return true

func _game_metadata() -> Dictionary:
	return {
		"inventory": inventory.serialize(),
		"mode": game_rules.mode,
		"vitals": vitals.serialize(),
		"climate": climate.serialize()
	}

func _save_world() -> void:
	var saved := world.save_world(SAVE_PATH, _game_metadata())
	_set_status("Mundo e inventário salvos" if saved else "Falha ao salvar")

func _load_world() -> void:
	if not world.load_world(SAVE_PATH):
		_set_status("Save não encontrado ou inválido")
		return
	var metadata := world.last_loaded_metadata
	var inventory_data: Variant = metadata.get("inventory", {"version": 1, "counts": {}})
	var vitals_data: Variant = metadata.get("vitals", PlayerVitals.new().serialize())
	var next_inventory = PlayerInventory.new()
	var next_vitals = PlayerVitals.new()
	var climate_data: Variant = metadata.get("climate", ClimateSystem.new().serialize())
	var next_climate = ClimateSystem.new()
	var next_rules = GameRules.new()
	if not next_inventory.load_data(inventory_data) or not next_vitals.load_data(vitals_data) or not next_climate.load_data(climate_data) or not next_rules.set_mode(int(metadata.get("mode", GameRules.Mode.SURVIVAL))):
		_set_status("Save contém dados inválidos; estado atual preservado")
		return
	inventory = next_inventory
	vitals = next_vitals
	game_rules = next_rules
	climate = next_climate
	_apply_weather_visuals()
	player_controller.set_creative_mode(game_rules.is_creative())
	_update_hud()

func _update_hud() -> void:
	var block_ids := BlockCatalog.hotbar_block_ids()
	for index in range(hotbar_buttons.size()):
		var block_id: int = block_ids[index]
		var amount := "∞" if game_rules.is_creative() else str(inventory.count(block_id))
		var selected_prefix := "▶ " if block_id == selected_block_id else ""
		hotbar_buttons[index].text = selected_prefix + BlockCatalog.display_name(block_id) + "\n" + amount
		hotbar_buttons[index].modulate = Color(1.0, 0.9, 0.55, 1.0) if block_id == selected_block_id else Color(1, 1, 1, 0.82)
	if camera_button and is_instance_valid(player_controller):
		camera_button.text = "CÂMERA: " + ["1ª PESSOA", "3ª ATRÁS", "3ª FRENTE"][player_controller.camera_mode]
	if status_label:
		status_label.text = "Clima: " + climate.display_name() + "  |  Modo: " + game_rules.display_name() + "  |  Vida: %d/20  |  Fome: %d/20  |  Cataplasma: %d  |  Ração: %d" % [vitals.health, vitals.hunger, inventory.item_count("healing_poultice"), inventory.item_count("trail_ration")]
		if not vitals.is_alive():
			status_label.text += "  |  SEM VIDA"

func _set_status(message: String) -> void:
	if status_label:
		status_label.text = message

func _setup_environment() -> void:
	sun_light = DirectionalLight3D.new()
	sun_light.rotation_degrees = Vector3(-55.0, -30.0, 0.0)
	sun_light.light_energy = 1.15
	add_child(sun_light)
	world_environment = WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.79, 0.9)
	environment.ambient_light_energy = 0.7
	world_environment.environment = environment
	add_child(world_environment)
	_create_rain_effect()
	_apply_weather_visuals()

func _create_rain_effect() -> void:
	rain_particles = CPUParticles3D.new()
	rain_particles.name = "RainParticles"
	rain_particles.amount = 180
	rain_particles.lifetime = 1.2
	rain_particles.emitting = false
	rain_particles.position = Vector3(0.0, 8.0, 0.0)
	rain_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain_particles.emission_box_extents = Vector3(12.0, 1.0, 12.0)
	rain_particles.direction = Vector3(0.0, -1.0, 0.0)
	rain_particles.spread = 4.0
	rain_particles.gravity = Vector3(0.0, -18.0, 0.0)
	rain_particles.initial_velocity_min = 13.0
	rain_particles.initial_velocity_max = 17.0
	var drop := BoxMesh.new()
	drop.size = Vector3(0.025, 0.22, 0.025)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.55, 0.72, 0.9, 0.72)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	drop.material = material
	rain_particles.mesh = drop
	add_child(rain_particles)

func _apply_weather_visuals() -> void:
	if not is_instance_valid(world_environment) or not is_instance_valid(sun_light):
		return
	var environment := world_environment.environment
	var weather: int = climate.weather
	rain_particles.emitting = weather == ClimateSystem.Weather.RAIN or weather == ClimateSystem.Weather.STORM
	environment.fog_enabled = weather == ClimateSystem.Weather.FOG
	environment.fog_density = 0.035 if weather == ClimateSystem.Weather.FOG else 0.0
	match weather:
		ClimateSystem.Weather.CLEAR:
			sun_light.light_energy = 1.15
			environment.ambient_light_energy = 0.7
		ClimateSystem.Weather.RAIN:
			sun_light.light_energy = 0.72
			environment.ambient_light_energy = 0.55
		ClimateSystem.Weather.STORM:
			sun_light.light_energy = 0.42
			environment.ambient_light_energy = 0.38
		ClimateSystem.Weather.FOG:
			sun_light.light_energy = 0.62
			environment.ambient_light_energy = 0.58
		ClimateSystem.Weather.HEATWAVE:
			sun_light.light_energy = 1.4
			environment.ambient_light_energy = 0.85
	if is_instance_valid(player_controller):
		player_controller.set_weather_multiplier(climate.movement_multiplier())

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
	_add_touch_button(panel, "SUBIR / PULAR", "jump", Vector2(-132, -112), true)
	_add_touch_button(panel, "DESCER", "descend", Vector2(-132, -496), true)
	camera_button = _add_touch_button(panel, "CÂMERA: 1ª PESSOA", "toggle_camera", Vector2(-132, -190), true)
	_add_touch_button(panel, "QUEBRAR", "break_block", Vector2(-132, -268), true)
	_add_touch_button(panel, "COLOCAR", "place_block", Vector2(-132, -346), true)
	_add_touch_button(panel, "MODO", "toggle_game_mode", Vector2(-132, -424), true)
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
	_create_crafting_controls(parent)

func _add_touch_button(parent: Control, caption: String, action: String, offset: Vector2, right_side := false) -> Button:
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
	return button

func _create_crafting_controls(parent: Control) -> void:
	var poultice_button := Button.new()
	poultice_button.text = "CRIAR CATAPLASMA (3 GRAMA)"
	poultice_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	poultice_button.position = Vector2(-330, 72)
	poultice_button.custom_minimum_size = Vector2(210, 42)
	poultice_button.pressed.connect(craft_recipe.bind("healing_poultice"))
	parent.add_child(poultice_button)

	var ration_button := Button.new()
	ration_button.text = "CRIAR RAÇÃO (2 GRAMA + TERRA)"
	ration_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	ration_button.position = Vector2(-330, 120)
	ration_button.custom_minimum_size = Vector2(210, 42)
	ration_button.pressed.connect(craft_recipe.bind("trail_ration"))
	parent.add_child(ration_button)

	var use_poultice_button := Button.new()
	use_poultice_button.text = "USAR CATAPLASMA"
	use_poultice_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	use_poultice_button.position = Vector2(-330, 168)
	use_poultice_button.custom_minimum_size = Vector2(210, 42)
	use_poultice_button.pressed.connect(use_item.bind("healing_poultice"))
	parent.add_child(use_poultice_button)

	var use_ration_button := Button.new()
	use_ration_button.text = "COMER RAÇÃO"
	use_ration_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	use_ration_button.position = Vector2(-330, 216)
	use_ration_button.custom_minimum_size = Vector2(210, 42)
	use_ration_button.pressed.connect(use_item.bind("trail_ration"))
	parent.add_child(use_ration_button)
