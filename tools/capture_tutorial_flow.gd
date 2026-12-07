extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2:
		quit(2)
		return
	if args[0] == "course":
		await _record_course(args[1])
		return
	var movie := args[0] == "movie"
	var menu := preload("res://scenes/main_menu.tscn").instantiate()
	root.add_child(menu)
	current_scene = menu
	await process_frame
	await process_frame
	if not movie:
		await _save(args[1], "01-opening")
	await _click(menu.get_node("TutorialButton"))
	await process_frame
	await process_frame
	var viewer := current_scene
	if viewer == null or not viewer.has_node("Overlay/LessonLibrary"):
		quit(3)
		return
	var library: LessonLibrary = viewer.get_node("Overlay/LessonLibrary")
	if not library.visible or library._lessons.is_empty():
		quit(4)
		return
	if not movie:
		await _save(args[1], "02-module-list")
	var model: Node = viewer.get_node("ModelSlot").get_child(0)
	var index := 0 if movie else library._lessons.size() - 1
	var button: Button = library._library.get_child(index)
	library._library_scroll.ensure_control_visible(button)
	await process_frame
	await _click(button)
	if not library._player.visible:
		quit(5)
		return
	if not movie:
		await _save(args[1], "03-module-step")
	var wait := 2.0 if movie else 0.15
	await create_timer(wait).timeout
	while not library._next_step_button.disabled:
		await _click(library._next_step_button)
		await create_timer(wait).timeout
	if not movie:
		if not library._hands_on_button.is_visible_in_tree():
			quit(6)
			return
		await _save(args[1], "04-hand-over")
		library._hands_on_button.grab_focus()
		for pressed in [true, false]:
			var event := InputEventKey.new()
			event.keycode = KEY_ENTER
			event.pressed = pressed
			Input.parse_input_event(event)
			await process_frame
		if library.visible or viewer.get_node("ModelSlot").get_child(0) != model:
			quit(7)
			return
		await create_timer(0.5).timeout
		await _save(args[1], "05-experience")
	print("PASS tutorial flow viewport=", root.size, " mode=", args[0])
	quit(0)

func _click(control: Control) -> void:
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = control.get_global_rect().get_center()
		event.global_position = event.position
		Input.parse_input_event(event)
		await process_frame

func _save(folder: String, label: String) -> void:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var error := image.save_png(folder.path_join(label + ".png"))
	print(label, " ", image.get_size(), " save=", error)




func _record_course(path: String) -> void:
	var settings = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not settings is Dictionary:
		push_error("Invalid scene definition JSON.")
		quit(2)
		return
	var scene := str(settings.get("scene", ""))
	var course_csv = preload("res://tools/course_script.gd")
	var imported: Dictionary = course_csv.read_csv(ProjectSettings.globalize_path("res://content/open-car/course_script.csv"))
	if imported.has("error"):
		push_error(imported.error)
		quit(2)
		return
	var duration := float(settings.get("duration", 0))
	var line := int(settings.get("line_no", 1))
	var points = settings.get("camera_path", [])
	var ids = settings.get("highlighted_component_ids", [])
	if not course_csv.SCENES.has(scene) or duration <= 0 or line < 1 or not points is Array or points.size() < 2 or not ids is Array or ids.size() > 1:
		push_error("Invalid course scene, duration, line, camera path, or highlight count.")
		quit(2)
		return
	for point in points:
		if not point is Array or point.size() != 3:
			push_error("Camera path points must have three coordinates.")
			quit(2)
			return
		for coordinate in point:
			if not (coordinate is float or coordinate is int) or not is_finite(float(coordinate)):
				push_error("Camera coordinates must be finite numbers.")
				quit(2)
				return
		if Vector2(float(point[0]), float(point[2])).length() < 0.1:
			push_error("Camera point is too close to the vertical axis.")
			quit(2)
			return
	var caption: String = course_csv.caption(imported.lines, scene, line)
	if caption == "No approved text":
		print("No approved text: ", scene, " line ", line)
	if scene in ["S4b", "S8"] and (ids.is_empty() or caption == "No approved text"):
		push_error("Approved caption and component ID required for this scene.")
		quit(2)
		return
	for id in ids:
		if not id is String or str(id).is_empty():
			push_error("Highlight component ID must be a non-empty string.")
			quit(2)
			return
	var viewer := preload("res://scenes/viewer.tscn").instantiate()
	root.add_child(viewer)
	current_scene = viewer
	viewer.call("_on_package_folder_selected", ProjectSettings.globalize_path("res://content/open-car"))
	var model: Node3D = viewer.get_node("ModelSlot").get_child(0)
	if model == null:
		push_error("The recording package did not load.")
		quit(2)
		return
	var manager: ComponentManager = viewer.get_node("ComponentManager")
	var mapped: Dictionary = manager.get("_component_nodes")
	for id in ids:
		if not mapped.get(id) is MeshInstance3D or mapped[id].mesh == null:
			push_error("Highlight ID has no mapped mesh: " + str(id))
			quit(2)
			return
		var component: Dictionary = manager.get("_components").get(id, {})
		if str(component.get("approver", "")).strip_edges().is_empty():
			push_error("Highlight ID needs approved component metadata: " + id)
			quit(2)
			return
		manager.select_component(id)
	var camera: ModelCamera = viewer.get_node("Camera3D")
	camera.set_process(false)
	var target := camera.get_model_bounds(model).get_center()
	if not ids.is_empty():
		target = manager.call("_subtree_bounds", mapped[ids[0]]).get_center()
	viewer.get_node("Overlay").visible = false
	var layer := CanvasLayer.new()
	viewer.add_child(layer)
	var banner := ColorRect.new()
	banner.color = Color(0.04, 0.05, 0.07, 0.96)
	layer.add_child(banner)
	banner.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	banner.offset_top = -140
	var label := Label.new()
	label.text = caption
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 32)
	banner.add_child(label)
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 20)
	if scene == "S9":
		label.text = "Start hands on\n" + caption
	var elapsed := 0.0
	while elapsed < duration:
		var segment: float = clampf(elapsed / duration, 0, 1) * (points.size() - 1)
		var i := mini(floori(segment), points.size() - 2)
		var a: Array = points[i]
		var b: Array = points[i + 1]
		var offset := Vector3(float(a[0]), float(a[1]), float(a[2])).lerp(Vector3(float(b[0]), float(b[1]), float(b[2])), segment - i)
		camera.look_at_from_position(target + offset, target)
		if scene == "S9" and elapsed >= duration * 0.5:
			banner.visible = false
			viewer.get_node("Overlay").visible = true
			viewer.get_node("Overlay/ChoosePackageButton").visible = false
		await process_frame
		elapsed += root.get_process_delta_time()
	var subtitle: String = course_csv.srt(imported.lines, scene, line, duration * 0.5 if scene == "S9" else duration)
	if not subtitle.is_empty():
		var srt_file := FileAccess.open("C:/dev/twin-video-output/tutorial/%s-line-%d.srt" % [scene, line], FileAccess.WRITE)
		if srt_file == null:
			push_error("Could not write approved captions.")
			quit(2)
			return
		srt_file.store_string(subtitle)
	print("COURSE_RECORDING scene=", scene, " viewport=", root.size, " model_unchanged=", viewer.get_node("ModelSlot").get_child(0) == model)
	quit(0)

