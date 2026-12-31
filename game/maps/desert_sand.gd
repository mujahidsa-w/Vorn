extends Node3D
## Standalone procedural sand-dune prototype for Vorn.
## Lightweight generated terrain; the existing game entry scene is untouched.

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

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half := terrain_size * 0.5

	for z in range(grid_resolution):
		for x in range(grid_resolution):
			var x0 := (float(x) / grid_resolution) * terrain_size - half
			var x1 := (float(x + 1) / grid_resolution) * terrain_size - half
			var z0 := (float(z) / grid_resolution) * terrain_size - half
			var z1 := (float(z + 1) / grid_resolution) * terrain_size - half
			var a := _point(noise, x0, z0)
			var b := _point(noise, x0, z1)
			var c := _point(noise, x1, z0)
			var d := _point(noise, x1, z1)
			_add_vertex(st, a, x0, z0)
			_add_vertex(st, b, x0, z1)
			_add_vertex(st, c, x1, z0)
			_add_vertex(st, c, x1, z0)
			_add_vertex(st, b, x0, z1)
			_add_vertex(st, d, x1, z1)

	st.generate_normals()
	var terrain := MeshInstance3D.new()
	terrain.name = "SandDunes"
	terrain.mesh = st.commit()
	var material := ShaderMaterial.new()
	material.shader = preload("res://game/maps/desert_sand.gdshader")
	terrain.material_override = material
	add_child(terrain)

func _point(noise: FastNoiseLite, x: float, z: float) -> Vector3:
	var broad := noise.get_noise_2d(x, z)
	var long_dune := noise.get_noise_2d(x * 0.42 + 170.0, z * 0.42)
	return Vector3(x, broad * dune_height + long_dune * dune_height * 0.48, z)

func _add_vertex(st: SurfaceTool, point: Vector3, x: float, z: float) -> void:
	st.set_uv(Vector2((x / terrain_size + 0.5) * 48.0, (z / terrain_size + 0.5) * 48.0))
	st.add_vertex(point)
