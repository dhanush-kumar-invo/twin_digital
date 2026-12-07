extends SceneTree

const VIEWER_SCENE := preload("res://scenes/viewer.tscn")

var _viewer: Node
var _output_dir := "res://docs/evidence/ui-defects-before"
var _failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var resolution := Vector2i(1920, 1080)
	if args.size() > 0 and args[0] == "1366x768":
		resolution = Vector2i(1366, 768)
	if args.size() > 1:
		_output_dir = args[1]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_output_dir))
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(resolution)
	_viewer = VIEWER_SCENE.instantiate()
	root.add_child(_viewer)
	await process_frame
	await process_frame
	print("UI_DEFECT_REPRO resolution=%dx%d input=Input.parse_input_event" % [resolution.x, resolution.y])
	var about: Control = _viewer.get_node("Overlay/AboutPanel")
	await _click_control(_viewer.get_node("Overlay/AboutButton"))
	_check("about-button-opens-panel", about.visible, "About panel visible after real click")
	if about.visible:
		await _click_control(_viewer.get_node("Overlay/AboutButton"))
		_check("about-button-hides-panel", not about.visible, "About panel hidden after second real About click")
	else:
		await _save_capture("01-about-button-after.png")
	var package_picker: FileDialog = _viewer.get_node("PackagePicker")
	package_picker.current_dir = ProjectSettings.globalize_path("res://content/open-car")
	await _click_control(_viewer.get_node("Overlay/ChoosePackageButton"))
	print("PACKAGE_PICKER_OPEN: choose the current open-car folder with the visible Select Current Folder button.")
	while package_picker.visible:
		await process_frame
	await create_timer(2.0).timeout
	var status := String(_viewer.get_node("Overlay/PackageStatus").text)
	print("PACKAGE_STATUS_VISIBLE_TEXT=%s" % status.replace("\n", " | "))
	var tree: ComponentTree = _viewer.get_node("Overlay/ComponentTree")
	var manager: ComponentManager = _viewer.get_node("ComponentManager")
	_check("loaded-package-tree-status", tree._status.text != "No package loaded", "visible tree status: %s" % tree._status.text)
	_check("tree-text-is-loaded-state", tree._status.text == "Package ready", "visible tree status: %s" % tree._status.text)
	if _viewer.get_node("ModelSlot").get_child_count() > 0:
		await _save_capture("02-package-loaded-after.png")
		await _click_named_tree_part(tree, manager)
		var info: ComponentInfoPanel = _viewer.get_node("Overlay/ComponentInfoPanel")
		_check("empty-info-state-is-standard", info._approval_state.text == "No approved data", "visible empty state=%s" % info._approval_state.text)
		_check("selected-component-visible-text", info._component_id.visible and not info._component_id.text.is_empty(), "ID=%s path=%s state=%s" % [info._component_id.text, info._node_path.text, info._approval_state.text])
		_check("selected-pending-text", info._approval_state.text == "No approved data", "visible approval-state text=%s" % info._approval_state.text)
		_check("selected-tree-row-visible", _selected_tree_row_is_visible(tree), "selected ID=%s; tree selected ID=%s" % [manager.selected_component_id, tree._tree.get_selected().get_metadata(0) if tree._tree.get_selected() != null else ""])
		_debug_selected_tree_item(tree)
		await _save_capture("03-component-selected-after.png")
		_check("selected-id-single-line", info._component_id.get_line_count() <= 1, "visible label line count=%d width=%s" % [info._component_id.get_line_count(), info._component_id.size.x])
		_check("selected-node-path-single-line", info._node_path.get_line_count() <= 1, "visible label line count=%d width=%s" % [info._node_path.get_line_count(), info._node_path.size.x])
		await _click_control(_viewer.get_node("Overlay/LessonsButton"))
		await _save_capture("07-lesson-library-after.png")
		_check("lesson-tree-not-overlapped", not (_viewer.get_node("Overlay/ComponentTree").visible and _viewer.get_node("Overlay/LessonLibrary").visible), "tree and lesson rectangles are disjoint while lesson is shown")
		var first_lesson := _find_button(_viewer.get_node("Overlay/LessonLibrary"), "rigthdoor")
		if first_lesson == null:
			first_lesson = _find_first_lesson_button(_viewer.get_node("Overlay/LessonLibrary"))
		if first_lesson != null:
			await _click_control(first_lesson)
			await _save_capture("08-lesson-step-after.png")
		await _click_control(_find_button(_viewer.get_node("Overlay/LessonLibrary"), "Close"))
		var clear_button := _find_button(tree, "Clear")
		if clear_button != null:
			await _click_control(clear_button)
		await _click_control(_viewer.get_node("Overlay/AboutButton"))
		await _save_capture("09-about-screen-after.png")
		_check("about-hides-model-behind-attribution", manager._model_root != null and not manager._model_root.visible, "model is hidden while About is open so text cannot overlay visible geometry")
		_check("about-panel-disjoint-from-model", not _about_overlaps_model(manager), "About panel does not cover visible model geometry")
		await _click_control(_find_button(_viewer.get_node("Overlay/AboutPanel"), "Close"))
		_check("about-close-restores-model", manager._model_root != null and manager._model_root.visible, "Close restores the model visibility")
		var exterior_controls: ExteriorControls = _viewer.get_node("Overlay/ExteriorControls")
		var slider: HSlider = exterior_controls._slider
		print("EXPLODE_SLIDER_RECT=%s" % slider.get_global_rect())
		var slider_rect := slider.get_global_rect()
		await _mouse_click(slider_rect.get_center())
		await create_timer(1.0).timeout
		print("EXPLODE_SLIDER_VISIBLE_VALUE=%s" % slider.value)
		_check("explode-slider-can-reach-midpoint", slider.value >= 0.45 and slider.value <= 0.55, "slider value after real drag=%s" % slider.value)
		await _save_capture("06-exploded-after.png")
		_check("exploded-model-within-viewport", _model_bounds_fit(manager), "all current model AABB corners project inside the viewport")
		var original_transforms: Dictionary = manager._original_transforms.duplicate(true)
		var reset_button := _find_button(tree, "Reset all")
		print("RESET_BUTTON_RECT=%s" % reset_button.get_global_rect())
		await _click_control(reset_button)
		await process_frame
		print("RESET_VISIBLE_SLIDER=%s manager_amount=%s" % [slider.value, manager.get_explode_amount()])
		var restored_exactly := _transforms_match(manager, original_transforms, 0.00001)
		_check("exploded-reset-restores-original-transforms", restored_exactly and is_zero_approx(slider.value), "real Reset all click restored original component transforms and slider text state")
		var assembly_list := exterior_controls._assemblies
		var hideable: Array = manager._get_hideable_assemblies()
		_check("exterior-hide-list-offers-nested-groups", assembly_list.item_count > 1, "UI list item count=%d; structural hideable assembly count=%d" % [assembly_list.item_count, hideable.size()])
		print("STRUCTURAL_ASSEMBLIES count=%d" % hideable.size())
		for assembly in hideable:
			print("STRUCTURAL_NODE id=%s name=%s path=%s" % [assembly.id, assembly.name, manager._components[assembly.id].get("node_path", "")])
		if hideable.size() > 0 and assembly_list.item_count > 0:
			var before_hide := _visible_mesh_report(manager)
			print("VISIBLE_MESHES_BEFORE_USER_HIDE_SELECTION count=%d" % before_hide.size())
			var selected_index := mini(4, assembly_list.item_count - 1)
			var selected_id := String(assembly_list.get_item_metadata(selected_index))
			print("USER_SELECTED_HIDE_ID=%s name=%s" % [selected_id, assembly_list.get_item_text(selected_index)])
			var item_rect := assembly_list.get_item_rect(selected_index)
			var item_point := assembly_list.global_position + item_rect.position + item_rect.size * 0.5
			await _mouse_click(item_point)
			print("USER_HIDE_SELECTION_ITEMS=%s" % assembly_list.get_selected_items())
			await _mouse_click(exterior_controls._hide_toggle.get_global_rect().get_center())
			print("USER_HIDE_TOGGLE=%s" % exterior_controls._hide_toggle.button_pressed)
			var remaining := _visible_mesh_report(manager)
			print("VISIBLE_MESHES_AFTER_USER_HIDE_SELECTION hidden_ids=%s count=%d" % [manager._hidden_exterior_ids, remaining.size()])
			for item in remaining:
				print("REMAINING_VISIBLE id=%s path=%s parent_id=%s reason=no selected hidden ID appears in this node's parent chain" % [item.id, item.path, item.parent_id])
			await _save_capture("04-hide-exterior-after.png")
		var engine_group := _find_engine_group(manager._focus_groups)
		if engine_group.is_empty():
			print("SKIPPED 05-engine-bay-focus: Engine Bay group absent")
		elif Array(engine_group.get("component_ids", [])).is_empty():
			print("SKIPPED 05-engine-bay-focus: group empty")
		else:
			print("Engine Bay group has %d IDs; focus capture requires package state selection by UI." % Array(engine_group.get("component_ids", [])).size())
		_check("layout-control-bounds", _layout_controls_fit(resolution), "all fixed overlay controls fit inside window")
		_check("layout-active-panels-do-not-overlap", _active_panels_do_not_overlap(), "active panel rects are disjoint")
		var visible_nodes := _visible_mesh_report(manager)
		print("VISIBLE_MESHES_FINAL count=%d" % visible_nodes.size())
		await _open_package_via_picker("content/test-assembly")
		if _viewer.get_node("ModelSlot").get_child_count() > 0:
			await _save_capture("10-test-assembly-after.png")
		await _open_package_via_picker("content/demo-car")
		if _viewer.get_node("ModelSlot").get_child_count() > 0:
			await _save_capture("11-demo-car-after.png")
	else:
		_failures.append("open-car-package-did-not-load-through-picker")
	print("UI_FAIL_COUNT=%d" % _failures.size())
	for failure in _failures:
		print("UI_FAIL %s" % failure)
	quit(1 if not _failures.is_empty() else 0)


func _find_engine_group(groups: Array) -> Dictionary:
	for group in groups:
		if typeof(group) == TYPE_DICTIONARY and String(group.get("label", "")).to_lower() == "engine bay":
			return group
	return {}


func _open_package_via_picker(package_path: String) -> void:
	var picker: FileDialog = _viewer.get_node("PackagePicker")
	picker.current_dir = ProjectSettings.globalize_path("res://" + package_path)
	await _click_control(_viewer.get_node("Overlay/ChoosePackageButton"))
	print("PACKAGE_PICKER_OPEN: select current folder for %s." % package_path)
	while picker.visible:
		await process_frame
	await create_timer(2.0).timeout
	print("PACKAGE_STATUS_VISIBLE_TEXT=%s" % String(_viewer.get_node("Overlay/PackageStatus").text).replace("\n", " | "))


func _check(label: String, condition: bool, detail: String) -> void:
	print("%s %s — %s" % ["PASS" if condition else "FAIL", label, detail])
	if not condition:
		_failures.append(label)


func _click_control(control: Control) -> void:
	var point := control.get_global_rect().get_center()
	await _mouse_click(point, control.get_window().get_window_id())


func _mouse_click(point: Vector2, window_id: int = 0) -> void:
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.position = point
	down.global_position = point
	down.window_id = window_id
	down.pressed = true
	Input.parse_input_event(down)
	await process_frame
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.position = point
	up.global_position = point
	up.window_id = window_id
	up.pressed = false
	Input.parse_input_event(up)
	await process_frame


func _press_key(key_code: Key) -> void:
	var down := InputEventKey.new()
	down.keycode = key_code
	down.physical_keycode = key_code
	down.pressed = true
	Input.parse_input_event(down)
	await process_frame
	var up := InputEventKey.new()
	up.keycode = key_code
	up.physical_keycode = key_code
	Input.parse_input_event(up)
	await process_frame


func _drag_mouse(from: Vector2, to: Vector2) -> void:
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.position = from
	down.global_position = from
	down.pressed = true
	Input.parse_input_event(down)
	await process_frame
	var motion := InputEventMouseMotion.new()
	motion.position = to
	motion.global_position = to
	motion.relative = to - from
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT
	Input.parse_input_event(motion)
	await process_frame
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.position = to
	up.global_position = to
	up.pressed = false
	Input.parse_input_event(up)
	await process_frame


func _find_button(parent: Node, text: String) -> Button:
	if parent is Button and String((parent as Button).text).contains(text):
		return parent as Button
	for child in parent.get_children():
		if child is Button and String((child as Button).text).contains(text):
			return child as Button
		var nested := _find_button(child, text)
		if nested != null:
			return nested
	return null


func _dump_dialog_buttons(parent: Node) -> void:
	if parent is Button:
		var button := parent as Button
		print("PICKER_BUTTON text=%s visible=%s rect=%s" % [button.text, button.visible, button.get_global_rect()])
	for child in parent.get_children():
		if child is Button and (child as Button).visible:
			print("PICKER_BUTTON text=%s rect=%s" % [(child as Button).text, (child as Control).get_global_rect()])
		_dump_dialog_buttons(child)


func _find_first_lesson_button(parent: Node) -> Button:
	for child in parent.get_children():
		if child is Button and String((child as Button).text) != "Close":
			return child as Button
		var nested := _find_first_lesson_button(child)
		if nested != null:
			return nested
	return null


func _visible_mesh_report(manager: ComponentManager) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for component_id in manager._component_order:
		var node: Node = manager._component_nodes[component_id]
		if node is MeshInstance3D and (node as MeshInstance3D).mesh != null and manager._visible_through_model_root(node):
			result.append({
				"id": component_id,
				"path": String(manager._components[component_id].get("node_path", "")),
				"parent_id": String(manager._components[component_id].get("parent_id", ""))
			})
	return result


func _click_named_tree_part(tree: ComponentTree, manager: ComponentManager) -> void:
	for component_id in manager._component_order:
		var record: Dictionary = manager._components[component_id]
		var node_name := String(record.get("name", "")).to_lower()
		if not (node_name.contains("wheel") or node_name.contains("door")):
			continue
		var item := _find_tree_item(tree._tree.get_root(), component_id)
		if item == null:
			continue
		tree._tree.scroll_to_item(item, true)
		await process_frame
		var item_rect := tree._tree.get_item_area_rect(item)
		var point := tree._tree.get_global_rect().position + item_rect.get_center()
		await _mouse_click(point)
		await process_frame
		print("TREE_ROW_CLICK id=%s name=%s path=%s selected=%s" % [component_id, record.get("name", ""), record.get("node_path", ""), manager.selected_component_id])
		if manager.selected_component_id == component_id:
			return
	_failures.append("no-door-or-wheel-tree-row-selected-by-real-click")


func _find_tree_item(item: TreeItem, component_id: String) -> TreeItem:
	if item == null:
		return null
	var metadata: Variant = item.get_metadata(0)
	if metadata != null and str(metadata) == component_id:
		return item
	for child in item.get_children():
		var found := _find_tree_item(child, component_id)
		if found != null:
			return found
	return null


func _transforms_match(manager: ComponentManager, original: Dictionary, tolerance: float) -> bool:
	for component_id in original:
		var node: Node = manager._component_nodes.get(component_id)
		if not node is Node3D:
			return false
		var current := (node as Node3D).global_transform
		if current.origin.distance_to(original[component_id].origin) > tolerance:
			print("TRANSFORM_POSITION_MISMATCH id=%s current=%s original=%s delta=%s" % [component_id, current.origin, original[component_id].origin, current.origin.distance_to(original[component_id].origin)])
			return false
		if not current.basis.is_equal_approx(original[component_id].basis):
			print("TRANSFORM_BASIS_MISMATCH id=%s" % component_id)
			return false
	return true


func _selected_tree_row_is_visible(tree: ComponentTree) -> bool:
	var selected := tree._tree.get_selected()
	if selected == null:
		return false
	var cursor := selected.get_parent()
	while cursor != null and cursor != tree._tree.get_root():
		if cursor.collapsed:
			return false
		cursor = cursor.get_parent()
	var rect := tree._tree.get_item_area_rect(selected)
	return rect.position.y >= 0.0 and rect.end.y <= tree._tree.size.y


func _debug_selected_tree_item(tree: ComponentTree) -> void:
	var selected := tree._tree.get_selected()
	if selected == null:
		print("SELECTED_TREE_DEBUG no selected TreeItem")
		return
	var cursor := selected
	while cursor != null:
		print("SELECTED_TREE_DEBUG text=%s id=%s collapsed=%s rect=%s" % [cursor.get_text(0), cursor.get_metadata(0), cursor.collapsed, tree._tree.get_item_area_rect(cursor) if tree._tree.has_method("get_item_area_rect") else "API_UNAVAILABLE"])
		cursor = cursor.get_parent()


func _layout_controls_fit(size: Vector2i) -> bool:
	var controls: Array[Control] = [
		_viewer.get_node("Overlay/ChoosePackageButton"),
		_viewer.get_node("Overlay/LessonsButton"),
		_viewer.get_node("Overlay/AboutButton"),
		_viewer.get_node("Overlay/PackageStatus"),
		_viewer.get_node("Overlay/ComponentTree"),
		_viewer.get_node("Overlay/ComponentInfoPanel"),
		_viewer.get_node("Overlay/ExteriorControls"),
		_viewer.get_node("Overlay/CameraHelp"),
		_viewer.get_node("Overlay/CurationHelperPanel")
	]
	for control in controls:
		if not control.visible:
			continue
		var rect := control.get_global_rect()
		if rect.position.x < 0.0 or rect.position.y < 0.0 or rect.end.x > float(size.x) or rect.end.y > float(size.y):
			print("LAYOUT_OUT_OF_BOUNDS control=%s rect=%s viewport=%s" % [control.name, rect, size])
			return false
	return true


func _active_panels_do_not_overlap() -> bool:
	var overlay: Node = _viewer.get_node("Overlay")
	var candidates: Array[Control] = [
		overlay.get_node("ComponentTree"),
		overlay.get_node("LessonLibrary"),
		overlay.get_node("ComponentInfoPanel"),
		overlay.get_node("AboutPanel")
	]
	var visible_panels: Array[Control] = []
	for panel in candidates:
		if panel.visible:
			visible_panels.append(panel)
	for i in visible_panels.size():
		for j in range(i + 1, visible_panels.size()):
			if visible_panels[i].get_global_rect().intersects(visible_panels[j].get_global_rect()):
				print("LAYOUT_OVERLAP first=%s second=%s" % [visible_panels[i].name, visible_panels[j].name])
				return false
	return true

func _model_bounds_fit(manager: ComponentManager) -> bool:
	if manager._model_root == null:
		return false
	var camera: Camera3D = _viewer.get_node("Camera3D")
	var size := get_root().size
	var box := manager._model_bounds(manager._model_root)
	for x in [box.position.x, box.end.x]:
		for y in [box.position.y, box.end.y]:
			for z in [box.position.z, box.end.z]:
				var point := camera.unproject_position(Vector3(x, y, z))
				if camera.is_position_behind(Vector3(x, y, z)) or not Rect2(Vector2.ZERO, Vector2(size)).has_point(point):
					print("MODEL_BOUNDS_OUTSIDE projected=%s viewport=%s" % [point, size])
					return false
	return true


func _about_overlaps_model(manager: ComponentManager) -> bool:
	if manager._model_root == null or not manager._model_root.visible:
		return false
	var camera: Camera3D = _viewer.get_node("Camera3D")
	var bounds := manager._model_bounds(manager._model_root)
	var projected := Rect2()
	var first := true
	for x in [bounds.position.x, bounds.end.x]:
		for y in [bounds.position.y, bounds.end.y]:
			for z in [bounds.position.z, bounds.end.z]:
				var screen := camera.unproject_position(Vector3(x, y, z))
				if first:
					projected = Rect2(screen, Vector2.ZERO)
					first = false
				else:
					projected = projected.expand(screen)
	return _viewer.get_node("Overlay/AboutPanel").get_global_rect().intersects(projected)


func _save_capture(file_name: String) -> void:
	await process_frame
	await process_frame
	var image := get_root().get_texture().get_image()
	var path := ProjectSettings.globalize_path(_output_dir.path_join(file_name))
	var error := image.save_png(path)
	print("CAPTURE %s size=%dx%d save_error=%d" % [path, image.get_width(), image.get_height(), error])
