extends Node3D
class_name VoxelWorld

const WORLD_SIZE := 24
const MAX_HEIGHT := 5

func _ready() -> void:
	_build_terrain()

func _height_at(x: int, z: int) -> int:
	var wave := sin(float(x) * 0.32) * 1.2 + cos(float(z) * 0.27) * 1.1
	return clampi(2 + int(round(wave)), 1, MAX_HEIGHT)

func _build_terrain() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var block_colors := [Color(0.25, 0.62, 0.28), Color(0.42, 0.29, 0.18)]
	for x in range(WORLD_SIZE):
		for z in range(WORLD_SIZE):
			var height := _height_at(x, z)
			for y in range(height):
				var block_color: Color = block_colors[0] if y == height - 1 else block_colors[1]
				_add_exposed_faces(surface, x, y, z, height, block_color)
	surface.generate_normals()
	var mesh := surface.commit()
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 1.0
	mesh.surface_set_material(0, material)
	var terrain := MeshInstance3D.new()
	terrain.mesh = mesh
	terrain.name = "TerrainMesh"
	add_child(terrain)
	var body := StaticBody3D.new()
	body.name = "TerrainCollision"
	var collision := CollisionShape3D.new()
	collision.shape = mesh.create_trimesh_shape()
	body.add_child(collision)
	add_child(body)

func _add_exposed_faces(surface: SurfaceTool, x: int, y: int, z: int, column_height: int, color: Color) -> void:
	var faces := [
		{"neighbor": Vector3i(0, 1, 0), "verts": [Vector3(0,1,0), Vector3(0,1,1), Vector3(1,1,1), Vector3(1,1,0)]},
		{"neighbor": Vector3i(0, -1, 0), "verts": [Vector3(0,0,0), Vector3(1,0,0), Vector3(1,0,1), Vector3(0,0,1)]},
		{"neighbor": Vector3i(0, 0, 1), "verts": [Vector3(0,0,1), Vector3(1,0,1), Vector3(1,1,1), Vector3(0,1,1)]},
		{"neighbor": Vector3i(0, 0, -1), "verts": [Vector3(1,0,0), Vector3(0,0,0), Vector3(0,1,0), Vector3(1,1,0)]},
		{"neighbor": Vector3i(1, 0, 0), "verts": [Vector3(1,0,1), Vector3(1,0,0), Vector3(1,1,0), Vector3(1,1,1)]},
		{"neighbor": Vector3i(-1, 0, 0), "verts": [Vector3(0,0,0), Vector3(0,0,1), Vector3(0,1,1), Vector3(0,1,0)]}
	]
	for face in faces:
		var neighbor: Vector3i = face.neighbor
		var nx := x + neighbor.x
		var nz := z + neighbor.z
		var ny := y + neighbor.y
		var exposed := false
		if ny < 0:
			exposed = false
		elif neighbor.y == 1:
			exposed = y == column_height - 1
		elif neighbor.y == -1:
			exposed = y == 0
		elif nx < 0 or nz < 0 or nx >= WORLD_SIZE or nz >= WORLD_SIZE:
			exposed = true
		else:
			exposed = ny >= _height_at(nx, nz)
		if exposed:
			var vertices: Array = face.verts
			for index in [0, 1, 2, 0, 2, 3]:
				surface.set_color(color)
				surface.add_vertex(Vector3(x, y, z) + vertices[index])
