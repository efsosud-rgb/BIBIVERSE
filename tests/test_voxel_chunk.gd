extends SceneTree

const VoxelChunkScript = preload("res://scripts/voxel_chunk.gd")

var checks := 0
var failures := 0

func _initialize() -> void:
	_test_empty_chunk()
	_test_local_block_write_and_read()
	_test_reject_out_of_bounds()
	_test_world_coordinates()
	_test_negative_world_coordinates()
	_test_block_change_signal()
	print("VOXEL_CHUNK_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + description)

func _test_empty_chunk() -> void:
	var chunk = VoxelChunkScript.new()
	_check(chunk.get_block(Vector3i.ZERO) == VoxelChunkScript.BlockId.AIR, "new chunk starts as air")

func _test_local_block_write_and_read() -> void:
	var chunk = VoxelChunkScript.new()
	var position := Vector3i(3, 7, 12)
	_check(chunk.set_block(position, VoxelChunkScript.BlockId.GRASS), "valid local write succeeds")
	_check(chunk.get_block(position) == VoxelChunkScript.BlockId.GRASS, "local read returns written block")

func _test_reject_out_of_bounds() -> void:
	var chunk = VoxelChunkScript.new()
	_check(not chunk.set_block(Vector3i(16, 0, 0), VoxelChunkScript.BlockId.STONE), "out-of-bounds write is rejected")
	_check(chunk.get_block(Vector3i(-1, 0, 0)) == -1, "out-of-bounds read returns sentinel")
	_check(not chunk.set_block(Vector3i.ZERO, 256), "block id above byte range is rejected")

func _test_world_coordinates() -> void:
	var chunk = VoxelChunkScript.new(Vector3i(1, 0, 2))
	var world_position := Vector3i(17, 4, 35)
	_check(chunk.set_world_block(world_position, VoxelChunkScript.BlockId.DIRT), "world write inside chunk succeeds")
	_check(chunk.get_world_block(world_position) == VoxelChunkScript.BlockId.DIRT, "world read maps to local storage")
	_check(not chunk.set_world_block(Vector3i(0, 4, 35), VoxelChunkScript.BlockId.STONE), "world write outside chunk is rejected")

func _test_negative_world_coordinates() -> void:
	var world_position := Vector3i(-1, -16, -17)
	_check(VoxelChunkScript.world_to_chunk(world_position) == Vector3i(-1, -1, -2), "negative world coordinates use floor division")
	_check(VoxelChunkScript.world_to_local(world_position) == Vector3i(15, 0, 15), "negative world coordinates map to valid local coordinates")

func _test_block_change_signal() -> void:
	var chunk = VoxelChunkScript.new()
	var observed := []
	chunk.block_changed.connect(func(local_position, previous_id, new_id):
		observed.append([local_position, previous_id, new_id])
	)
	chunk.set_block(Vector3i(1, 2, 3), VoxelChunkScript.BlockId.STONE)
	_check(observed.size() == 1, "block change emits one signal")
	_check(observed[0][1] == VoxelChunkScript.BlockId.AIR and observed[0][2] == VoxelChunkScript.BlockId.STONE, "signal includes previous and new block ids")
