extends "res://tools/reproduce_ui_defects.gd"

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	_output_dir = args[0]
	DirAccess.make_dir_recursive_absolute(_output_dir)
	var menu := preload("res://scenes/main_menu.tscn").instantiate()
	root.add_child(menu)
	current_scene = menu
	await process_frame
	await _save_capture("00-opening.png")
	await _click_control(menu.get_node("StartButton"))
	for frame in 5:
		await process_frame
	_viewer = current_scene
	var manager: ComponentManager = _viewer.get_node("ComponentManager")
	var camera: ModelCamera = _viewer.get_node("Camera3D")
	var tree: ComponentTree = _viewer.get_node("Overlay/ComponentTree")
	var size := Vector2i(root.get_visible_rect().size)
	await _press_key(KEY_F5)
	await create_timer(0.5).timeout
	var original := camera.global_transform
	var center := Vector2(size) * 0.5
	await _drag_mouse(center, center + Vector2(75, 38))
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel.position = center
	wheel.pressed = true
	Input.parse_input_event(wheel)
	await create_timer(0.4).timeout
	_check("orbit-zoom", not camera.global_transform.is_equal_approx(original), "camera moved after drag and wheel")
	await _save_capture("01-orbit-zoom.png")
	await _press_key(KEY_R)
	await create_timer(0.5).timeout
	await _press_key(KEY_F7)
	await _click_named_tree_part(tree, manager)
	_check("tree-pick", not manager.selected_component_id.is_empty(), "tree selection")
	await _save_capture("02-tree.png")
	await _press_key(KEY_F7)
	await _click_control(_find_button(tree, "Clear"))
	for value in manager._component_nodes.values():
		if value is MeshInstance3D and value.is_visible_in_tree() and value.mesh != null:
			var position: Vector3 = value.global_transform * value.get_aabb().get_center()
			if not camera.is_position_behind(position):
				var pixel := camera.unproject_position(position)
				if pixel.x > 460 and pixel.x < size.x - 450 and pixel.y > 135 and pixel.y < size.y - 85:
					await _mouse_click(pixel)
					if not manager.selected_component_id.is_empty():
						break
	_check("viewport-pick", not manager.selected_component_id.is_empty(), "mesh picked through viewport")
	await _save_capture("03-viewport.png")
	await _press_key(KEY_F7)
	var exterior: ExteriorControls = _viewer.get_node("Overlay/ExteriorControls")
	var list := exterior._assemblies
	var item := list.get_item_rect(mini(4, list.item_count - 1))
	await _mouse_click(list.global_position + item.get_center())
	await _click_control(exterior._hide_toggle)
	_check("hide", not manager._hidden_exterior_ids.is_empty(), "chosen structural assemblies hidden")
	await _save_capture("04-hide.png")
	await _click_control(exterior._hide_toggle)
	await _press_key(KEY_F7)
	await _click_named_tree_part(tree, manager)
	await _click_control(_find_button(tree, "Isolate"))
	_check("isolation-active", manager._isolation_active, "isolation activated from tree button")
	await _save_capture("05-isolate.png")
	await _click_control(_find_button(tree, "Restore"))
	_check("isolation-restored", not manager._isolation_active, "restore cleared isolation")
	await _save_capture("05-restore.png")
	await _press_key(KEY_F7)
	await _click_control(exterior._slider)
	await create_timer(0.8).timeout
	_check("explode-fits", exterior._slider.value > 0 and _model_bounds_fit(manager), "exploded bounds within viewport")
	await _save_capture("06-explode.png")
	await _click_control(_find_button(tree, "Reset all"))
	_check("explode-reset", is_zero_approx(manager.get_explode_amount()), "reset returns explode amount to zero")
	await _press_key(KEY_F7)
	await _click_control(_viewer.get_node("Overlay/LessonsButton"))
	var library := _viewer.get_node("Overlay/LessonLibrary") as LessonLibrary
	_check("layout-active-panels", _active_panels_do_not_overlap(), "active panel rects disjoint")
	await _save_capture("07-library.png")
	await _click_control(_find_first_lesson_button(library))
	_check("lesson-step", not library.get_current_step_component_id().is_empty(), "step active")
	await _save_capture("07-step.png")
	await _click_control(_find_button(library, "Close"))
	await _press_key(KEY_F7)
	var picker: FileDialog = _viewer.get_node("PackagePicker")
	picker.current_dir = ProjectSettings.globalize_path("res://content/test-assembly")
	await _press_key(KEY_F10)
	_check("picker-open", picker.visible, "developer shortcut")
	picker.get_ok_button().grab_focus()
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_ENTER
		event.pressed = pressed
		picker.push_input(event)
		await process_frame
	await create_timer(0.7).timeout
	_check("swap", str(_viewer._active_package_folder).ends_with("test-assembly"), "second package selected")
	await _save_capture("08-swap.png")
	await _press_key(KEY_F7)
	picker.current_dir = ProjectSettings.globalize_path("res://content/open-car")
	await _press_key(KEY_F10)
	picker.get_ok_button().grab_focus()
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_ENTER
		event.pressed = pressed
		picker.push_input(event)
		await process_frame
	await _click_control(_viewer.get_node("Overlay/AboutButton"))
	_check("about", _viewer.get_node("Overlay/AboutPanel").visible, "credits panel visible")
	await _save_capture("09-about.png")
	await _press_key(KEY_F7)
	await _press_key(KEY_F6)
	await process_frame
	_check("return", current_scene.has_node("StartButton"), "opening screen restored")
	await _save_capture("10-return.png")
	print("FINAL_FAILURES=", _failures)
	quit(1 if not _failures.is_empty() else 0)

