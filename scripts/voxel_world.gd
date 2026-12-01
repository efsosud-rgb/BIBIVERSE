extends Node3D
class_name VoxelWorld

const WORLD_SIZE := 24
const MAX_HEIGHT := 5
const CHUNK_SIZE := VoxelChunk.CHUNK_SIZE
const SAVE_FORMAT := "bibiverse_world"
const SAVE_VERSION := 1
const MAX_SAVE_BYTES := 2 * 1024 * 1024

var chunks: Dictionary = {}
var chunk_nodes: Dictionary = {}
var last_loaded_metadata: Dictionary = {}

const FACE_DATA := [
	{"normal": Vector3i(0, 1, 0), "vertices": [Vector3(0,1,0), Vector3(0,1,1), Vector3(1,1,1), Vector3(1,1,0)]},
	{"normal": Vector3i(0, -1, 0), "vertices": [Vector3(0,0,0), Vector3(1,0,0), Vector3(1,0,1), Vector3(0,0,1)]},
	{"normal": Vector3i(0, 0, 1), "vertices": [Vector3(0,0,1), Vector3(1,0,1), Vector3(1,1,1), Vector3(0,1,1)]},
	{"normal": Vector3i(0, 0, -1), "vertices": [Vector3(1,0,0), Vector3(0,0,0), Vector3(0,1,0), Vector3(1,1,0)]},
	{"normal": Vector3i(1, 0, 0), "vertices": [Vector3(1,0,1), Vector3(1,0,0), Vector3(1,1,0), Vector3(1,1,1)]},
	{"normal": Vector3i(-1, 0, 0), "vertices": [Vector3(0,0,0), Vector3(0,0,1), Vector3(0,1,1), Vector3(0,1,0)]}
]

func _ready() -> void:
	_generate_chunks()
	_rebuild_all_chunk_meshes()

func _height_at(x: int, z: int) -> int:
	var wave := sin(float(x) * 0.32) * 1.2 + cos(float(z) * 0.27) * 1.1
	return clampi(2 + int(round(wave)), 1, MAX_HEIGHT)

func _generate_chunks() -> void:
	var chunk_count := ceili(float(WORLD_SIZE) / CHUNK_SIZE)
	for chunk_x in range(chunk_count):
		for chunk_z in range(chunk_count):
			var coordinate := Vector3i(chunk_x, 0, chunk_z)
			var chunk = VoxelChunk.new(coordinate)
			chunks[coordinate] = chunk
			for local_x in range(CHUNK_SIZE):
				for local_z in range(CHUNK_SIZE):
					var world_x := chunk_x * CHUNK_SIZE + local_x
					var world_z := chunk_z * CHUNK_SIZE + local_z
					if world_x >= WORLD_SIZE or world_z >= WORLD_SIZE:
						continue
					var height := _height_at(world_x, world_z)
					for y in range(height):
						var block_id := VoxelChunk.BlockId.GRASS if y == height - 1 else VoxelChunk.BlockId.DIRT
						chunk.set_block(Vector3i(local_x, y, local_z), block_id)
					_generate_volcano_column(chunk, local_x, local_z, world_x, world_z)
	_generate_volcano_cave()
	_generate_volcano_crystals()

func _volcano_height(world_x: int, world_z: int) -> int:
	var distance := Vector2(float(world_x - 20), float(world_z - 20)).length()
	if distance > 5.2:
		return 0
	return clampi(3 + int(round((5.2 - distance) * 1.35)), 3, 10)

func _generate_volcano_column(chunk: VoxelChunk, local_x: int, local_z: int, world_x: int, world_z: int) -> void:
	var distance := Vector2(float(world_x - 20), float(world_z - 20)).length()
	var height := _volcano_height(world_x, world_z)
	if height == 0:
		return
	var crater := distance <= 1.45
	var top_height := 6 if crater else height
	for y in range(1, top_height):
		var block_id := 4
		if y == top_height - 1 and not crater:
			block_id = 5
		elif y == 1:
			block_id = 6 if (world_x + world_z) % 7 == 0 else 4
		chunk.set_block(Vector3i(local_x, y, local_z), block_id)
	if crater:
		chunk.set_block(Vector3i(local_x, 5, local_z), 7)

func _generate_volcano_cave() -> void:
	for world_x in range(17, 20):
		for y in range(3, 5):
			var position := Vector3i(world_x, y, 20)
			var chunk_coordinate := VoxelChunk.world_to_chunk(position)
			if chunks.has(chunk_coordinate):
				var chunk: VoxelChunk = chunks[chunk_coordinate]
				chunk.set_world_block(position, VoxelChunk.BlockId.AIR)

func _generate_volcano_crystals() -> void:
	for position in [Vector3i(18, 4, 18), Vector3i(22, 3, 20), Vector3i(20, 4, 22)]:
		var chunk_coordinate := VoxelChunk.world_to_chunk(position)
		if chunks.has(chunk_coordinate):
			var chunk: VoxelChunk = chunks[chunk_coordinate]
			chunk.set_world_block(position, 8)

func is_lava_at(world_position: Vector3i) -> bool:
	return get_block(world_position) == 7

func get_surface_height(world_x: int, world_z: int) -> int:
	for y in range(CHUNK_SIZE - 1, -1, -1):
		if get_block(Vector3i(world_x, y, world_z)) != VoxelChunk.BlockId.AIR:
			return y + 1
	return 0

func get_block(world_position: Vector3i) -> int:
	var chunk_coordinate := VoxelChunk.world_to_chunk(world_position)
	if not chunks.has(chunk_coordinate):
		return VoxelChunk.BlockId.AIR
	return chunks[chunk_coordinate].get_world_block(world_position)

func set_block(world_position: Vector3i, block_id: int) -> bool:
	var chunk_coordinate := VoxelChunk.world_to_chunk(world_position)
	if not chunks.has(chunk_coordinate):
		return false
	var chunk: VoxelChunk = chunks[chunk_coordinate]
	if not chunk.set_world_block(world_position, block_id):
		return false
	_rebuild_chunk_mesh(chunk_coordinate)
	var local_position := VoxelChunk.world_to_local(world_position)
	if local_position.x == 0:
		_rebuild_chunk_mesh(chunk_coordinate + Vector3i(-1, 0, 0))
	elif local_position.x == CHUNK_SIZE - 1:
		_rebuild_chunk_mesh(chunk_coordinate + Vector3i(1, 0, 0))
	if local_position.z == 0:
		_rebuild_chunk_mesh(chunk_coordinate + Vector3i(0, 0, -1))
	elif local_position.z == CHUNK_SIZE - 1:
		_rebuild_chunk_mesh(chunk_coordinate + Vector3i(0, 0, 1))
	return true

func _is_solid(world_position: Vector3i) -> bool:
	return get_block(world_position) != VoxelChunk.BlockId.AIR

func _rebuild_all_chunk_meshes() -> void:
	for coordinate in chunks:
		_rebuild_chunk_mesh(coordinate)

func _rebuild_chunk_mesh(coordinate: Vector3i) -> void:
	if not chunks.has(coordinate):
		return
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var has_vertices := false
	var chunk: VoxelChunk = chunks[coordinate]
	for x in range(CHUNK_SIZE):
		for y in range(CHUNK_SIZE):
			for z in range(CHUNK_SIZE):
				var block_id := chunk.get_block(Vector3i(x, y, z))
				if block_id == VoxelChunk.BlockId.AIR:
					continue
				var world_position := coordinate * CHUNK_SIZE + Vector3i(x, y, z)
				var color := _color_for_block(block_id)
				for face in FACE_DATA:
					var neighbor: Vector3i = face.normal
					if _is_solid(world_position + neighbor):
						continue
					var vertices: Array = face.vertices
					for index in [0, 1, 2, 0, 2, 3]:
						surface.set_color(color)
						surface.add_vertex(Vector3(x, y, z) + vertices[index])
						has_vertices = true

	var mesh_instance: MeshInstance3D
	if chunk_nodes.has(coordinate):
		mesh_instance = chunk_nodes[coordinate]
		var old_body := mesh_instance.get_node_or_null("CollisionBody")
		if old_body:
			mesh_instance.remove_child(old_body)
			old_body.queue_free()
	else:
		mesh_instance = MeshInstance3D.new()
		mesh_instance.name = "Chunk_%d_%d_%d" % [coordinate.x, coordinate.y, coordinate.z]
		mesh_instance.position = Vector3(coordinate * CHUNK_SIZE)
		add_child(mesh_instance)
		chunk_nodes[coordinate] = mesh_instance

	if not has_vertices:
		mesh_instance.mesh = null
		return
	surface.generate_normals()
	var mesh := surface.commit()
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 1.0
	mesh.surface_set_material(0, material)
	mesh_instance.mesh = mesh

	var body := StaticBody3D.new()
	body.name = "CollisionBody"
	var collision := CollisionShape3D.new()
	collision.shape = mesh.create_trimesh_shape()
	body.add_child(collision)
	mesh_instance.add_child(body)

func _color_for_block(block_id: int) -> Color:
	return BlockCatalog.color_for(block_id)

func serialize_world(metadata: Dictionary = {}) -> Dictionary:
	var serialized_chunks: Array[Dictionary] = []
	for coordinate in chunks:
		var chunk: VoxelChunk = chunks[coordinate]
		var serialized_blocks: Array[Array] = []
		for z in range(CHUNK_SIZE):
			for y in range(CHUNK_SIZE):
				for x in range(CHUNK_SIZE):
					var block_id := chunk.get_block(Vector3i(x, y, z))
					if block_id != VoxelChunk.BlockId.AIR:
						serialized_blocks.append([x, y, z, block_id])
		serialized_chunks.append({
				"coordinate": [coordinate.x, coordinate.y, coordinate.z],
				"blocks": serialized_blocks
			})
	return {
		"format": SAVE_FORMAT,
		"version": SAVE_VERSION,
		"world_size": WORLD_SIZE,
		"chunk_size": CHUNK_SIZE,
		"chunks": serialized_chunks,
		"metadata": metadata
	}

func load_world_data(data: Dictionary) -> bool:
	if data.get("format", "") != SAVE_FORMAT:
		return false
	if int(data.get("version", -1)) != SAVE_VERSION:
		return false
	if int(data.get("world_size", -1)) != WORLD_SIZE:
		return false
	if int(data.get("chunk_size", -1)) != CHUNK_SIZE:
		return false
	var serialized_chunks: Variant = data.get("chunks", null)
	var metadata: Variant = data.get("metadata", {})
	if not serialized_chunks is Array or serialized_chunks.size() != chunks.size():
		return false
	if not metadata is Dictionary:
		return false

	var staged_chunks: Dictionary = {}
	for existing_coordinate in chunks:
		staged_chunks[existing_coordinate] = VoxelChunk.new(existing_coordinate)
	var seen_chunks: Dictionary = {}
	for chunk_data in serialized_chunks:
		if not chunk_data is Dictionary:
			return false
		var coordinate_data: Variant = chunk_data.get("coordinate", null)
		var blocks_data: Variant = chunk_data.get("blocks", null)
		if not coordinate_data is Array or coordinate_data.size() != 3:
			return false
		if not blocks_data is Array:
			return false
		var coordinate := Vector3i(int(coordinate_data[0]), int(coordinate_data[1]), int(coordinate_data[2]))
		if not staged_chunks.has(coordinate) or seen_chunks.has(coordinate):
			return false
		seen_chunks[coordinate] = true
		var seen_blocks: Dictionary = {}
		var staged_chunk: VoxelChunk = staged_chunks[coordinate]
		for block_data in blocks_data:
			if not block_data is Array or block_data.size() != 4:
				return false
			var local_position := Vector3i(int(block_data[0]), int(block_data[1]), int(block_data[2]))
			var block_id := int(block_data[3])
			if local_position.x < 0 or local_position.x >= CHUNK_SIZE:
				return false
			if local_position.y < 0 or local_position.y >= CHUNK_SIZE:
				return false
			if local_position.z < 0 or local_position.z >= CHUNK_SIZE:
				return false
			if not BlockCatalog.is_known(block_id) or block_id == VoxelChunk.BlockId.AIR:
				return false
			if seen_blocks.has(local_position):
				return false
			seen_blocks[local_position] = true
			staged_chunk.set_block(local_position, block_id)

	if seen_chunks.size() != chunks.size():
		return false
	chunks = staged_chunks
	last_loaded_metadata = metadata.duplicate(true)
	_rebuild_all_chunk_meshes()
	return true

func save_world(path: String = "user://worlds/slot_1.json", metadata: Dictionary = {}) -> bool:
	var directory := ProjectSettings.globalize_path(path.get_base_dir())
	var directory_error := DirAccess.make_dir_recursive_absolute(directory)
	if directory_error != OK:
		return false
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(serialize_world(metadata)))
	var write_error := file.get_error()
	file.close()
	return write_error == OK

func load_world(path: String = "user://worlds/slot_1.json") -> bool:
	if not FileAccess.file_exists(path):
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	if file.get_length() > MAX_SAVE_BYTES:
		file.close()
		return false
	var source := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(source)
	if not parsed is Dictionary:
		return false
	return load_world_data(parsed)
