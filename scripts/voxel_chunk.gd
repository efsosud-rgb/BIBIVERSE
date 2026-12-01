extends RefCounted
class_name VoxelChunk

signal block_changed(local_position: Vector3i, previous_id: int, new_id: int)

const CHUNK_SIZE := 16
const BLOCK_COUNT := CHUNK_SIZE * CHUNK_SIZE * CHUNK_SIZE

enum BlockId {
	AIR = 0,
	GRASS = 1,
	DIRT = 2,
	STONE = 3,
}

var chunk_coordinate: Vector3i
var _blocks := PackedByteArray()

func _init(coordinate: Vector3i = Vector3i.ZERO) -> void:
	chunk_coordinate = coordinate
	_blocks.resize(BLOCK_COUNT)

func get_block(local_position: Vector3i) -> int:
	if not _is_local_position_valid(local_position):
		return -1
	return int(_blocks[_to_index(local_position)])

func set_block(local_position: Vector3i, block_id: int) -> bool:
	if not _is_local_position_valid(local_position):
		return false
	if block_id < BlockId.AIR or block_id > 255:
		return false

	var index := _to_index(local_position)
	var previous_id := int(_blocks[index])
	if previous_id == block_id:
		return true

	_blocks[index] = block_id
	block_changed.emit(local_position, previous_id, block_id)
	return true

func get_world_block(world_position: Vector3i) -> int:
	var expected_chunk := world_to_chunk(world_position)
	if expected_chunk != chunk_coordinate:
		return -1
	return get_block(world_to_local(world_position))

func set_world_block(world_position: Vector3i, block_id: int) -> bool:
	var expected_chunk := world_to_chunk(world_position)
	if expected_chunk != chunk_coordinate:
		return false
	return set_block(world_to_local(world_position), block_id)

static func world_to_chunk(world_position: Vector3i) -> Vector3i:
	return Vector3i(
		floori(float(world_position.x) / CHUNK_SIZE),
		floori(float(world_position.y) / CHUNK_SIZE),
		floori(float(world_position.z) / CHUNK_SIZE)
	)

static func world_to_local(world_position: Vector3i) -> Vector3i:
	var chunk := world_to_chunk(world_position)
	return world_position - chunk * CHUNK_SIZE

static func _is_local_position_valid(local_position: Vector3i) -> bool:
	return (
		local_position.x >= 0 and local_position.x < CHUNK_SIZE
		and local_position.y >= 0 and local_position.y < CHUNK_SIZE
		and local_position.z >= 0 and local_position.z < CHUNK_SIZE
	)

static func _to_index(local_position: Vector3i) -> int:
	return local_position.x + CHUNK_SIZE * (local_position.y + CHUNK_SIZE * local_position.z)
