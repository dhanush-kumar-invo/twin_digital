extends SceneTree

const ANGLES := {
	"front-three-quarter": Vector3(1, 0.45, 1),
	"side": Vector3(1, 0, 0),
	"rear-three-quarter": Vector3(-1, 0.45, -1),
	"top": Vector3(0, 1, 0.02),
	"low": Vector3(1, 0.10, 1),
}

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or not args[0].is_absolute_path() or not args[1] in ["probe", "all"]:
		quit(2)
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	var viewer := preload("res://scenes/viewer.tscn").instantiate()
	root.add_child(viewer)
	viewer.get_node("Overlay").hide()
	var camera: ModelCamera = viewer.get_node("Camera3D")
	camera.set_process(false)
	var environment: Environment = viewer.get_node("WorldEnvironment").environment.duplicate()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.07, 0.08, 0.09)
	viewer.get_node("WorldEnvironment").environment = environment
	var packages := ["demo-car"] if args[1] == "probe" else ["demo-car", "test-assembly", "open-car"]
	for package in packages:
		viewer.call("_on_package_folder_selected", ProjectSettings.globalize_path("res://content/" + package))
		var slot := viewer.get_node("ModelSlot")
		if slot.get_child_count() != 1:
			push_error("Expected one loaded model: " + package)
			quit(3)
			return
		var model: Node3D = slot.get_child(0)
		for angle in ANGLES:
			var label: String = "probe" if args[1] == "probe" else package + "-" + angle
			if not await _capture(camera, camera.get_model_bounds(model), ANGLES[angle], args[0], label):
				quit(3)
				return
			if args[1] == "probe":
				quit(0)
				return
		if package == "open-car":
			var manager := viewer.get_node("ComponentManager")
			manager.set_explode_amount(0.5, false)
			if not await _capture(camera, camera.get_model_bounds(model), ANGLES["front-three-quarter"], args[0], "open-car-exploded-50"):
				quit(3)
				return
			manager.set_explode_amount(0.0, false)
			if manager.focus_group("engine-bay"):
				if not await _capture(camera, camera.get_model_bounds(model), ANGLES["front-three-quarter"], args[0], "open-car-engine-bay"):
					quit(3)
					return
			else:
				print("SKIPPED Engine Bay: focus group could not be activated")
	quit(0)

func _capture(camera: Camera3D, bounds: AABB, direction: Vector3, folder: String, label: String) -> bool:
	var distance := bounds.size.length() * 0.62 / sin(deg_to_rad(camera.fov * 0.5))
	camera.look_at_from_position(bounds.get_center() + direction.normalized() * distance, bounds.get_center())
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image == null or image.get_size() != Vector2i(1920, 1080):
		push_error("Missing or wrong-size viewport frame: " + label)
		return false
	var background := image.get_pixel(0, 0)
	var foreground := 0
	for y in range(0, 1080, 16):
		for x in range(0, 1920, 16):
			if absf(image.get_pixel(x, y).get_luminance() - background.get_luminance()) > 0.025:
				foreground += 1
	if foreground < 20:
		push_error("Blank or black viewport frame: " + label)
		return false
	var path := folder.path_join(label + ".png")
	if image.save_png(path) != OK:
		push_error("PNG save failed: " + path)
		return false
	print("CAPTURED ", path, " 1920x1080 foreground_samples=", foreground)
	return true

