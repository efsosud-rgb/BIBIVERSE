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

	var persisted_position := Vector3i(4, 2, 4)
	var persisted_block := world.get_block(persisted_position)
	var snapshot := world.serialize_world({"mode": 0})
	_check(snapshot.get("format", "") == "bibiverse_world", "save data declares the BIBIVERSE format")
	_check(int(snapshot.get("version", 0)) == 1, "save data has a version number")
	_check(int(snapshot.get("metadata", {}).get("mode", -1)) == 0, "save data includes game metadata")
	_check(world.set_block(persisted_position, VoxelChunkScript.BlockId.AIR), "test can modify a persisted block")
	_check(world.load_world_data(snapshot), "valid in-memory world data loads")
	_check(world.get_block(persisted_position) == persisted_block, "loading restores edited block data")

	var invalid_snapshot: Dictionary = snapshot.duplicate(true)
	invalid_snapshot["version"] = 999
	var block_before_invalid_load := world.get_block(persisted_position)
	_check(not world.load_world_data(invalid_snapshot), "unsupported save versions are rejected")
	_check(world.get_block(persisted_position) == block_before_invalid_load, "rejected save leaves current world unchanged")

	var save_path := "user://test_bibiverse_world.json"
	_check(world.save_world(save_path, {"mode": 1}), "world can be saved to a local file")
	_check(world.set_block(persisted_position, VoxelChunkScript.BlockId.AIR), "world can be changed after saving")
	_check(world.load_world(save_path), "world can be loaded from the local file")
	_check(world.get_block(persisted_position) == persisted_block, "file load restores the saved block")
	_check(int(world.last_loaded_metadata.get("mode", -1)) == 1, "file load restores game metadata")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))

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
