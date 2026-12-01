extends Node3D
class_name VoxelWorld

const WORLD_SIZE := 24
const MAX_HEIGHT := 5
const CHUNK_SIZE := VoxelChunk.CHUNK_SIZE

var chunks: Dictionary = {}
var chunk_nodes: Dictionary = {}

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
	match block_id:
		VoxelChunk.BlockId.GRASS:
			return Color(0.25, 0.62, 0.28)
		VoxelChunk.BlockId.DIRT:
			return Color(0.42, 0.29, 0.18)
		VoxelChunk.BlockId.STONE:
			return Color(0.42, 0.45, 0.48)
		_:
			return Color.WHITE
