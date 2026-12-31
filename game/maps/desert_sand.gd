extends Node3D
## Standalone procedural sand-dune prototype for Vorn.
## The terrain is generated at runtime so the scene stays lightweight in Git.

@export_range(256.0, 4096.0, 64.0) var terrain_size: float = 2048.0
@export_range(64, 512, 16) var grid_resolution: int = 256
@export var dune_height: float = 8.0
@export var noise_seed: int = 31

func _ready() -> void:
	_build_sand()

func _build_sand() -> void:
	var noise := FastNoiseLite.new()
	noise.seed = noise_seed
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.0018
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = 4
	noise.fractal_lacunarity = 2.0
	noise.fractal_gain = 0.48

	var vertices := PackedVector3Array()
	var indices := PackedInt32Array()
	var uvs := PackedVector2Array()
	var half := terrain_size * 0.5

	for z in range(grid_resolution + 1):
		for x in range(grid_resolution + 1):
			var px := (float(x) / grid_resolution) * terrain_size - half
			var pz := (float(z) / grid_resolution) * terrain_size - half
			var broad := noise.get_noise_2d(px, pz)
			var long_dune := noise.get_noise_2d(px * 0.42 + 170.0, pz * 0.42)
			var height := broad * dune_height + long_dune * dune_height * 0.48
			vertices.append(Vector3(px, height, pz))
			uvs.append(Vector2(float(x) / grid_resolution * 48.0, float(z) / grid_resolution * 48.0))

	for z in range(grid_resolution):
		for x in range(grid_resolution):
			var i := z * (grid_resolution + 1) + x
			indices.append_array(PackedInt32Array([i, i + grid_resolution + 1, i + 1,
				i + 1, i + grid_resolution + 1, i + grid_resolution + 2]))

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices

	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var terrain := MeshInstance3D.new()
	terrain.name = "SandDunes"
	terrain.mesh = mesh
	terrain.material_override = preload("res://game/maps/desert_sand.gdshader").duplicate()
	add_child(terrain)
