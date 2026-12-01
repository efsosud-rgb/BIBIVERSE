extends SceneTree

const VoxelWorldScript = preload("res://scripts/voxel_world.gd")
const BlockCatalog = preload("res://scripts/block_catalog.gd")

var checks := 0
var failures := 0

func _initialize() -> void:
	var world = VoxelWorldScript.new()
	root.add_child(world)
	await process_frame
	_check(BlockCatalog.is_known(4) and BlockCatalog.display_name(4) == "Basalto", "basalt block is catalogued")
	_check(BlockCatalog.is_known(5), "volcanic ash block is catalogued")
	_check(BlockCatalog.is_known(6), "obsidian block is catalogued")
	_check(BlockCatalog.is_known(7) and not BlockCatalog.is_placeable(7), "lava is known but cannot be placed")
	_check(BlockCatalog.is_known(8), "red crystal block is catalogued")
	var lava_count := 0
	var crystal_count := 0
	var basalt_count := 0
	var ash_count := 0
	for x in range(VoxelWorldScript.WORLD_SIZE):
		for z in range(VoxelWorldScript.WORLD_SIZE):
			for y in range(VoxelChunk.CHUNK_SIZE):
				var block_id: int = world.get_block(Vector3i(x, y, z))
				if block_id == 7:
					lava_count += 1
				elif block_id == 8:
					crystal_count += 1
				elif block_id == 4:
					basalt_count += 1
				elif block_id == 5:
					ash_count += 1
	_check(lava_count >= 4, "volcano crater contains a lava pool")
	_check(crystal_count == 3, "three red crystals spawn at fixed locations")
	_check(basalt_count > 20 and ash_count > 0, "volcanic slopes contain basalt and ash")
	_check(world.is_lava_at(Vector3i(20, 5, 20)), "lava contact query identifies the crater")
	_check(world.get_block(Vector3i(18, 3, 20)) == 0, "volcano cave passage is carved")
	_check(world.get_block(Vector3i(8, 2, 8)) != 7, "starter area remains free of lava")
	var snapshot := world.serialize_world()
	var restored = VoxelWorldScript.new()
	root.add_child(restored)
	await process_frame
	_check(restored.load_world_data(snapshot), "volcano region survives world serialization")
	_check(restored.is_lava_at(Vector3i(20, 5, 20)), "lava remains after save data reload")
	_check(restored.get_block(Vector3i(18, 4, 18)) == 8, "crystal remains after save data reload")
	print("VOLCANO_REGION_TESTS: %d checks, %d failures" % [checks, failures])
	world.queue_free()
	restored.queue_free()
	quit(1 if failures > 0 else 0)

func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + description)
