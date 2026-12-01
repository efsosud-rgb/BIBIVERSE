extends SceneTree

const VoxelWorldScript = preload("res://scripts/voxel_world.gd")
const VoxelChunkScript = preload("res://scripts/voxel_chunk.gd")

var checks := 0
var failures := 0

func _initialize() -> void:
	var world = VoxelWorldScript.new()
	root.add_child(world)
	await process_frame
	_check(world.chunks.size() == 4, "24x24 terrain creates four 16x16 chunks")
	_check(world.get_block(Vector3i(0, 0, 0)) != VoxelChunkScript.BlockId.AIR, "generated terrain contains ground blocks")
	_check(world.get_block(Vector3i(23, 0, 23)) != VoxelChunkScript.BlockId.AIR, "last terrain column is generated")
	_check(world.get_block(Vector3i(24, 0, 24)) == VoxelChunkScript.BlockId.AIR, "outside terrain is empty")
	_check(world.chunk_nodes.size() == 4, "each generated chunk has a mesh node")

	var removed_position := Vector3i(8, 0, 8)
	_check(world.get_block(removed_position) != VoxelChunkScript.BlockId.AIR, "test position starts occupied")
	_check(world.set_block(removed_position, VoxelChunkScript.BlockId.AIR), "world accepts block removal")
	_check(world.get_block(removed_position) == VoxelChunkScript.BlockId.AIR, "removed block reads as air")
	_check(_collision_body_count(world.chunk_nodes[Vector3i.ZERO]) == 1, "rebuild leaves exactly one collision body")
	_check(world.set_block(removed_position, VoxelChunkScript.BlockId.STONE), "world accepts block placement")
	_check(world.get_block(removed_position) == VoxelChunkScript.BlockId.STONE, "placed block is readable")
	_check(_collision_body_count(world.chunk_nodes[Vector3i.ZERO]) == 1, "repeated rebuild does not duplicate collision bodies")

	var neighbor_coordinate := Vector3i(1, 0, 0)
	var neighbor_mesh_before: ArrayMesh = world.chunk_nodes[neighbor_coordinate].mesh
	_check(world.set_block(Vector3i(15, 8, 8), VoxelChunkScript.BlockId.STONE), "world accepts a block on a chunk boundary")
	_check(world.chunk_nodes[neighbor_coordinate].mesh != neighbor_mesh_before, "editing a chunk edge rebuilds its neighbor mesh")
	_check(not world.set_block(Vector3i(100, 0, 100), VoxelChunkScript.BlockId.STONE), "writes outside generated chunks are rejected")
	print("VOXEL_WORLD_TESTS: %d checks, %d failures" % [checks, failures])
	world.queue_free()
	quit(1 if failures > 0 else 0)

func _collision_body_count(chunk_node: Node) -> int:
	var count := 0
	for child in chunk_node.get_children():
		if child.name == "CollisionBody":
			count += 1
	return count

func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + description)
