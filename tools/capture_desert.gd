extends SceneTree

func _initialize() -> void:
	call_deferred("_capture_desert")

func _capture_desert() -> void:
	root.size = Vector2i(1280, 720)
	var packed := load("res://game/maps/desert_sand.tscn") as PackedScene
	if packed == null:
		push_error("Could not load desert scene.")
		quit(1)
		return

	var desert := packed.instantiate()
	root.add_child(desert)

	var camera := desert.get_node_or_null("Camera3D") as Camera3D
	if camera == null:
		push_error("Desert scene has no Camera3D.")
		quit(2)
		return
	camera.current = true
	camera.make_current()

	# Wait for procedural mesh generation and an actual completed render.
	for frame in range(8):
		await process_frame
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw

	var image := root.get_texture().get_image()
	if image == null or image.is_empty():
		push_error("Viewport capture returned an empty image.")
		quit(3)
		return

	var error := image.save_png("desert-preview.png")
	if error != OK:
		push_error("Could not save screenshot. Error: %s" % error)
		quit(4)
		return

	print("DESERT_SCREENSHOT_SAVED: desert-preview.png (%dx%d), terrain=%s, camera_current=%s" % [
		image.get_width(),
		image.get_height(),
		str(desert.get_node_or_null("SandDunes") != null),
		str(camera.current)
	])
	quit(0)
