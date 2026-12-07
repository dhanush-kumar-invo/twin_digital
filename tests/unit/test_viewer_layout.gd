extends GutTest

const ViewerScene := preload("res://scenes/viewer.tscn")


func test_viewer_controls_fit_and_visible_panels_do_not_overlap_at_1920x1080() -> void:
	await _assert_layout(Vector2(1920, 1080))


func test_viewer_controls_fit_and_visible_panels_do_not_overlap_at_1366x768() -> void:
	await _assert_layout(Vector2(1366, 768))


func _assert_layout(viewport_size: Vector2) -> void:
	var original_viewport_size: Vector2i = get_viewport().size
	get_viewport().size = Vector2i(viewport_size)
	var viewer := ViewerScene.instantiate()
	add_child_autofree(viewer)
	await get_tree().process_frame
	viewer._layout_overlay(viewport_size)
	await get_tree().process_frame
	var overlay: Node = viewer.get_node("Overlay")
	var controls: Array[Control] = [
		overlay.get_node("ChoosePackageButton"),
		overlay.get_node("LessonsButton"),
		overlay.get_node("AboutButton"),
		overlay.get_node("CameraHelp"),
		overlay.get_node("PackageStatus"),
		overlay.get_node("ExteriorControls"),
		overlay.get_node("ComponentInfoPanel"),
		overlay.get_node("ComponentTree"),
		overlay.get_node("LessonLibrary"),
		overlay.get_node("AboutPanel"),
		overlay.get_node("CurationHelperPanel")
	]
	for control in controls:
		if not control.visible:
			continue
		var rect := control.get_global_rect()
		assert_gte(rect.position.x, 0.0, "%s left edge at %s" % [control.name, viewport_size])
		assert_gte(rect.position.y, 0.0, "%s top edge at %s" % [control.name, viewport_size])
		assert_lte(rect.end.x, viewport_size.x, "%s right edge at %s" % [control.name, viewport_size])
		assert_lte(rect.end.y, viewport_size.y, "%s bottom edge at %s" % [control.name, viewport_size])
	var active := _visible_controls(controls)
	for first_index in active.size():
		for second_index in range(first_index + 1, active.size()):
			assert_false(active[first_index].get_global_rect().intersects(active[second_index].get_global_rect()), "%s overlaps %s at %s" % [active[first_index].name, active[second_index].name, viewport_size])
	var tree: Control = overlay.get_node("ComponentTree")
	var lessons: Control = overlay.get_node("LessonLibrary")
	tree.hide()
	lessons.show()
	var lesson_rect := lessons.get_global_rect()
	assert_true(Rect2(Vector2.ZERO, viewport_size).encloses(lesson_rect))
	assert_false(lesson_rect.intersects(overlay.get_node("ComponentInfoPanel").get_global_rect()))
	lessons.hide()
	tree.show()
	var about: Control = overlay.get_node("AboutPanel")
	tree.hide()
	about.show()
	var about_rect := about.get_global_rect()
	assert_true(Rect2(Vector2.ZERO, viewport_size).encloses(about_rect))
	assert_false(about_rect.intersects(overlay.get_node("ComponentInfoPanel").get_global_rect()))
	get_viewport().size = original_viewport_size


func _visible_controls(controls: Array[Control]) -> Array[Control]:
	var result: Array[Control] = []
	for control in controls:
		if control.visible:
			result.append(control)
	return result
