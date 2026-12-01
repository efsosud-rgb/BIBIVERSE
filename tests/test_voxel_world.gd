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
	_check(not world.set_block(Vector3i(100, 0, 100), VoxelChunkScript.BlockId.STONE), "writes outside generated chunks are rejected")
	print("VOXEL_WORLD_TESTS: %d checks, %d failures" % [checks, failures])
	world.queue_free()
	quit(1 if failures > 0 else 0)

func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + description)
