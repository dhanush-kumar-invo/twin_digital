extends GutTest

const LessonLibraryScript = preload("res://ui/lesson_library.gd")


func test_lesson_navigation_selects_component_and_requests_camera_focus() -> void:
	var library: LessonLibrary = LessonLibraryScript.new()
	add_child_autofree(library)
	library.set_lessons([
		{"id": "lesson-a", "title": "Locate: Body", "steps": [{"component_id": "body"}, {"component_id": "wheel"}], "next_lesson_id": "lesson-b"},
		{"id": "lesson-b", "title": "Locate: Wheel", "steps": [{"component_id": "wheel"}]}
	], [
		{"id": "body", "name": "Body"},
		{"id": "wheel", "name": "Wheel"}
	])
	var selections: Array[String] = []
	var focuses: Array[String] = []
	library.lesson_component_selected.connect(func(component_id: String) -> void: selections.append(component_id))
	library.lesson_focus_requested.connect(func(component_id: String) -> void: focuses.append(component_id))

	assert_true(library.start_lesson("lesson-a"))
	assert_eq(library.get_current_step_component_id(), "body")
	library._on_next_step()
	assert_eq(library.get_current_step_component_id(), "wheel")
	library._on_previous_step()
	assert_eq(library.get_current_step_component_id(), "body")
	library._on_next_lesson()
	assert_eq(library.get_current_step_component_id(), "wheel")
	assert_eq(selections, ["body", "wheel", "body", "wheel"])
	assert_eq(focuses, ["body", "wheel", "body", "wheel"])


func test_lesson_library_lists_package_titles() -> void:
	var library: LessonLibrary = LessonLibraryScript.new()
	add_child_autofree(library)
	var title := "Locate: complete structural assembly with a long visible title"
	library.set_lessons([{"id": "lesson-a", "title": title, "steps": [{"component_id": "body"}]}], [{"id": "body", "name": "Body"}])
	assert_eq(library._library.get_child_count(), 1)
	assert_eq((library._library.get_child(0) as Button).text, title)
	assert_eq((library._library.get_child(0) as Button).text_overrun_behavior, TextServer.OVERRUN_TRIM_ELLIPSIS)
	assert_eq((library._library.get_child(0) as Button).tooltip_text, title)


func test_library_open_and_close_signals_track_panel_visibility() -> void:
	var library: LessonLibrary = LessonLibraryScript.new()
	add_child_autofree(library)
	var opened: Array[bool] = []
	var closed: Array[bool] = []
	library.opened.connect(func() -> void: opened.append(true))
	library.closed.connect(func() -> void: closed.append(true))
	library.open_library()
	assert_true(library.visible)
	assert_eq(opened.size(), 1)
	library._on_close_pressed()
	assert_false(library.visible)
	assert_eq(closed.size(), 1)