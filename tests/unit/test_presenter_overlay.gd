extends GutTest

func test_presenter_real_key_events_toggle_and_advance() -> void:
	var viewer := preload("res://scenes/viewer.tscn").instantiate()
	add_child_autofree(viewer)
	var overlay := viewer.get_child(viewer.get_child_count() - 1)
	assert_false(overlay.visible)
	await _press(KEY_F5)
	assert_true(overlay.visible)
	assert_true(overlay._caption.text.begins_with("1/10"))
	for index in range(2, 11):
		await _press(KEY_F7)
		assert_true(overlay._caption.text.begins_with("%d/10" % index))
	await _press(KEY_F8)
	assert_false(viewer.get_node("Overlay/ComponentTree").visible)
	await _press(KEY_F9)
	assert_false(viewer.get_node("Overlay/ComponentInfoPanel").visible)
	await _press(KEY_F5)
	assert_false(overlay.visible)

func _press(key: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.pressed = pressed
		Input.parse_input_event(event)
		await get_tree().process_frame
