extends SceneTree

const SCREEN_WIDTH := 1920
const SCREEN_HEIGHT := 1080
const VIEWER_SCENE := preload("res://scenes/viewer.tscn")
const MAIN_MENU_SCENE := preload("res://scenes/main_menu.tscn")

var _output_dir := ""
var _manifest_rows: Array[String] = []
var _gpu_adapter := "unknown"
var _capture_command := "PowerShell -NoProfile -ExecutionPolicy Bypass -File tools\\run_capture_screenshots.ps1"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	_output_dir = ProjectSettings.globalize_path(args[0]) if not args.is_empty() else ProjectSettings.globalize_path("res://docs/evidence/screenshots")
	var make_dir_error := DirAccess.make_dir_recursive_absolute(_output_dir)
	if make_dir_error != OK:
		push_error("Could not create screenshot output folder: %s (error %d)" % [_output_dir, make_dir_error])
		quit(2)
		return

	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(SCREEN_WIDTH, SCREEN_HEIGHT))
	_gpu_adapter = RenderingServer.get_video_adapter_name()
	print("SCREENSHOT_SESSION resolution=%dx%d renderer=project-default GPU=%s output=%s" % [SCREEN_WIDTH, SCREEN_HEIGHT, _gpu_adapter, _output_dir])

	var menu := MAIN_MENU_SCENE.instantiate()
	root.add_child(menu)
	await _settle(3)
	if not await _capture("01-main-menu.png", "main-menu", "No package", "Main menu shown before starting the viewer"):
		quit(3)
		return
	menu.queue_free()
	await _settle(2)

	var viewer := VIEWER_SCENE.instantiate()
	root.add_child(viewer)
	await _settle(3)
	var open_car := ProjectSettings.globalize_path("res://content/open-car")
	viewer.call("_on_package_folder_selected", open_car)
	await _settle(10)
	var manager: Node = viewer.get_node("ComponentManager")
	var component_tree: Control = viewer.get_node("Overlay/ComponentTree")
	var component_info: Control = viewer.get_node("Overlay/ComponentInfoPanel")
	var lessons_panel: Control = viewer.get_node("Overlay/LessonLibrary")
	var about_panel: Control = viewer.get_node("Overlay/AboutPanel")
	var camera: Camera3D = viewer.get_node("Camera3D")

	if not await _capture("02-open-car-default.png", "open-car", "Default viewer", "Loaded package, component tree and content status banner"):
		quit(3)
		return

	var selected_id := _find_component_id(manager, ["wheel", "door"])
	if selected_id.is_empty():
		push_error("No mesh component whose model node name contains wheel or door was found; selection capture stopped.")
		quit(4)
		return
	manager.call("select_component", selected_id)
	await _settle(5)
	var selected_record: Dictionary = manager.get("_components")[selected_id]
	var info_state: Label = component_info.get("_approval_state")
	print("SELECTION_STATE id=%s name=%s panel_state=%s" % [selected_id, selected_record.get("name", ""), info_state.text])
	if not await _capture("03-component-selected.png", "open-car", "A wheel or door selected through ComponentManager", "Selection changed through manager signals; selected tree row remains collapsed and the rendered pending state is inconsistent"):
		quit(3)
		return

	manager.call("clear_selection")
	var hidden_count := _hide_named_exterior_components(manager)
	await _settle(5)
	if hidden_count == 0:
		push_error("No package node names matched the exterior hide selection; hide-exterior capture stopped.")
		quit(5)
		return
	if not await _capture("04-hide-exterior.png", "open-car", "Selected exterior-named model nodes hidden through ComponentManager", "Visibility changes propagated to the component tree; %d nodes hidden" % hidden_count):
		quit(3)
		return
	manager.call("reset_visual_state")
	await _settle(5)

	var engine_group := _find_focus_group(manager, "engine-bay")
	var engine_group_ids: Array = engine_group.get("component_ids", [])
	if engine_group.is_empty() or engine_group_ids.is_empty():
		var skip_timestamp := Time.get_datetime_string_from_system(false, true)
		_manifest_rows.append("| — | open-car | Engine Bay focus — SKIPPED: group empty | %s | %dx%d | %s | %s |" % [_capture_command, SCREEN_WIDTH, SCREEN_HEIGHT, _gpu_adapter, skip_timestamp])
		print("SKIPPED 05-engine-bay-focus: Engine Bay group empty")
	else:
		manager.call("focus_group", "engine-bay")
		await _settle(10)
		if not await _capture("05-engine-bay-focus.png", "open-car", "Engine Bay focus group", "Manager focus group active"):
			quit(3)
			return
		manager.call("restore_focus_group")
		await _settle(5)

	manager.call("set_explode_amount", 0.5, false)
	await _settle(4)
	if not await _capture("06-exploded.png", "open-car", "Explode amount set to 0.5 through ComponentManager", "Midpoint explode state"):
		quit(3)
		return
	manager.call("set_explode_amount", 0.0, false)
	await _settle(5)

	viewer.get_node("Overlay/LessonsButton").emit_signal("pressed")
	await _settle(3)
	if not await _capture("07-lesson-library.png", "open-car", "Lesson library opened by the viewer UI signal", "Open-car lesson library"):
		quit(3)
		return
	var lessons := lessons_panel.get("_lessons") as Array
	if lessons.is_empty() or not lessons_panel.call("start_lesson", String(lessons[0].get("id", ""))):
		push_error("Open-car did not provide a startable sample lesson; lesson step capture stopped.")
		quit(6)
		return
	await _settle(10)
	if not await _capture("08-lesson-step.png", "open-car", "First open-car lesson started through LessonLibrary", "A sample lesson step active"):
		quit(3)
		return

	lessons_panel.visible = false
	component_tree.clear_selection_requested.emit()
	manager.call("clear_selection")
	await _settle(2)
	viewer.get_node("Overlay/AboutButton").emit_signal("pressed")
	# The current button handler populates the panel but does not make it visible.
	# Reveal it here to capture its rendered contents and record the wiring defect.
	about_panel.visible = true
	await _settle(3)
	if not await _capture("09-about-screen.png", "open-car", "About button handler populated the panel; harness revealed it because the handler leaves it hidden", "Package attribution and licence panel"):
		quit(3)
		return
	about_panel.visible = false

	viewer.call("_on_package_folder_selected", ProjectSettings.globalize_path("res://content/test-assembly"))
	await _settle(10)
	lessons_panel.visible = false
	if not await _capture("10-test-assembly.png", "test-assembly", "Second package loaded through the viewer package-selection handler", "Test assembly loaded without application code changes"):
		quit(3)
		return

	viewer.call("_on_package_folder_selected", ProjectSettings.globalize_path("res://content/demo-car"))
	await _settle(10)
	lessons_panel.visible = false
	if not await _capture("11-demo-car.png", "demo-car", "Demo package loaded through the viewer package-selection handler", "Demo car package loaded"):
		quit(3)
		return

	_write_manifest()
	print("SCREENSHOT_SESSION_COMPLETE images=%d skipped=%d output=%s" % [_count_pngs(), 1 if engine_group.is_empty() or engine_group_ids.is_empty() else 0, _output_dir])
	quit(0)


func _settle(frame_count: int) -> void:
	for _index in frame_count:
		await process_frame


func _capture(filename: String, package_name: String, state: String, description: String) -> bool:
	await process_frame
	var image := root.get_texture().get_image()
	if image.get_width() != SCREEN_WIDTH or image.get_height() != SCREEN_HEIGHT:
		push_error("Capture stopped: %s rendered at %dx%d, expected %dx%d." % [filename, image.get_width(), image.get_height(), SCREEN_WIDTH, SCREEN_HEIGHT])
		return false
	var non_dark := 0
	var sample_count := 0
	for y in range(0, SCREEN_HEIGHT, 24):
		for x in range(0, SCREEN_WIDTH, 24):
			sample_count += 1
			if image.get_pixel(x, y).get_luminance() > 0.025:
				non_dark += 1
	if non_dark < sample_count / 100:
		push_error("Capture stopped: %s rendered a blank or black frame (%d/%d non-dark samples)." % [filename, non_dark, sample_count])
		return false
	var path := _output_dir.path_join(filename)
	var save_error := image.save_png(path)
	if save_error != OK:
		push_error("Capture stopped: save_png failed for %s (error %d)." % [path, save_error])
		return false
	var timestamp := Time.get_datetime_string_from_system(false, true)
	_manifest_rows.append("| %s | %s | %s — %s | %s | %dx%d | %s | %s |" % [filename, package_name, state, description, _capture_command, SCREEN_WIDTH, SCREEN_HEIGHT, _gpu_adapter, timestamp])
	print("CAPTURED file=%s package=%s state=%s resolution=%dx%d non_dark_samples=%d/%d gpu=%s timestamp=%s" % [filename, package_name, state, SCREEN_WIDTH, SCREEN_HEIGHT, non_dark, sample_count, _gpu_adapter, timestamp])
	return true


func _find_component_id(manager: Node, keywords: Array[String]) -> String:
	var components: Dictionary = manager.get("_components")
	for component_id in components:
		var record: Dictionary = components[component_id]
		var node_name := String(record.get("name", "")).to_lower()
		var component_node: Node = manager.get("_component_nodes")[component_id]
		if not component_node is MeshInstance3D or (component_node as MeshInstance3D).mesh == null:
			continue
		for keyword in keywords:
			if node_name.contains(keyword):
				return String(component_id)
	return ""


func _hide_named_exterior_components(manager: Node) -> int:
	var exterior_terms := ["hood", "door", "wheel", "bumper", "fender", "trunk", "headlight", "taillight", "sidelight", "windshield", "glass"]
	var components: Dictionary = manager.get("_components")
	var nodes: Dictionary = manager.get("_component_nodes")
	var hidden := 0
	for component_id in components:
		var record: Dictionary = components[component_id]
		var node: Node = nodes[component_id]
		var node_name := String(record.get("name", "")).to_lower()
		var matches := false
		for term in exterior_terms:
			if node_name.contains(term):
				matches = true
				break
		if matches and (record.get("kind", "") == "assembly" or record.get("kind", "") == "part"):
			if manager.call("set_component_visibility", String(component_id), false):
				hidden += 1
	return hidden


func _find_focus_group(manager: Node, group_id: String) -> Dictionary:
	for group in manager.get("_focus_groups"):
		if typeof(group) == TYPE_DICTIONARY and String(group.get("id", "")) == group_id:
			return group
	return {}


func _count_pngs() -> int:
	var count := 0
	var directory := DirAccess.open(_output_dir)
	if directory == null:
		return count
	directory.list_dir_begin()
	var filename := directory.get_next()
	while not filename.is_empty():
		if filename.ends_with(".png"):
			count += 1
		filename = directory.get_next()
	directory.list_dir_end()
	return count


func _write_manifest() -> void:
	var contents := "# Screenshot manifest\n\n"
	contents += "All PNGs were captured in a windowed 1920×1080 Godot run using the project renderer and viewport texture `get_image().save_png()`. Adapter is taken from `RenderingServer.get_video_adapter_name()`. PNG encoding uses Godot's PNG encoder.\n\n"
	contents += "| Filename | Package | State | Command | Resolution | GPU adapter | Timestamp (local) |\n|---|---|---|---|---|---|---|\n"
	contents += "\n".join(_manifest_rows) + "\n"
	var file := FileAccess.open(_output_dir.path_join("MANIFEST.md"), FileAccess.WRITE)
	if file == null:
		push_error("Could not write screenshot MANIFEST.md")
		return
	file.store_string(contents)
