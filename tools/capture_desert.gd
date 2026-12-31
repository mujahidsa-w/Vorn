extends SceneTree

func _initialize() -> void:
	call_deferred("_capture_desert")

func _capture_desert() -> void:
	var packed := load("res://game/maps/desert_sand.tscn") as PackedScene
	if packed == null:
		push_error("Could not load desert scene.")
		quit(1)
		return

	var desert := packed.instantiate()
	root.add_child(desert)

	# Let the scene build its procedural mesh and render several frames.
	for frame in range(45):
		await process_frame

	var image := root.get_texture().get_image()
	if image == null or image.is_empty():
		push_error("Viewport capture returned an empty image.")
		quit(2)
		return

	var error := image.save_png("desert-preview.png")
	if error != OK:
		push_error("Could not save screenshot. Error: %s" % error)
		quit(3)
		return

	print("DESERT_SCREENSHOT_SAVED: desert-preview.png (%dx%d)" % [image.get_width(), image.get_height()])
	quit(0)
