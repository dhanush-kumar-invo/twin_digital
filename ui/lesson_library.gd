class_name LessonLibrary
extends PanelContainer

signal opened
signal closed
signal hands_on_requested
signal lesson_component_selected(component_id: String)
signal lesson_focus_requested(component_id: String)

var _lessons: Array = []
var _components_by_id: Dictionary = {}
var _lesson_indexes: Dictionary = {}
var _library: VBoxContainer
var _library_scroll: ScrollContainer
var _player: VBoxContainer
var _lesson_title: Label
var _step_status: Label
var _component_label: Label
var _narration: Label
var _video: VideoStreamPlayer
var _video_status: Label
var package_folder := ""
var _previous_button: Button
var _next_step_button: Button
var _next_lesson_button: Button
var _active_lesson_index := -1
var _step_index := 0
var _hands_on_button: Button
var _tutorial_mode := false


func _ready() -> void:
	custom_minimum_size = Vector2(300, 0)
	var layout := VBoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(layout)
	var header := HBoxContainer.new()
	var title := Label.new()
	title.text = "Lesson library"
	title.add_theme_font_size_override("font_size", 20)
	header.add_child(title, true)
	var close_button := Button.new()
	close_button.text = "Close"
	close_button.pressed.connect(_on_close_pressed)
	header.add_child(close_button)
	layout.add_child(header)
	_library = VBoxContainer.new()
	_library.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_library_scroll = ScrollContainer.new()
	_library_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_library_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_library_scroll.add_child(_library)
	layout.add_child(_library_scroll)
	_player = VBoxContainer.new()
	_player.visible = false
	layout.add_child(_player)
	_lesson_title = Label.new()
	_lesson_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_player.add_child(_lesson_title)
	_step_status = Label.new()
	_player.add_child(_step_status)
	_component_label = Label.new()
	_component_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_player.add_child(_component_label)
	_narration = Label.new()
	_narration.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_player.add_child(_narration)
	_video = VideoStreamPlayer.new()
	_video.expand = true
	_video.custom_minimum_size.y = 120
	_video.hide()
	_player.add_child(_video)
	_video_status = Label.new()
	_video_status.text = "Video unavailable. Step text remains available."
	_video_status.hide()
	_player.add_child(_video_status)
	var navigation := HBoxContainer.new()
	_previous_button = _add_button(navigation, "Previous", _on_previous_step)
	_next_step_button = _add_button(navigation, "Next step", _on_next_step)
	_player.add_child(navigation)
	var actions := HBoxContainer.new()
	_next_lesson_button = _add_button(actions, "Next lesson", _on_next_lesson)
	_add_button(actions, "Back to library", _show_library)
	_player.add_child(actions)
	_hands_on_button = Button.new()
	_hands_on_button.text = "Start hands on"
	_hands_on_button.hide()
	_hands_on_button.pressed.connect(_handover)
	_player.add_child(_hands_on_button)
	_build_library()


func set_lessons(lessons: Array, components: Array) -> void:
	_lessons = lessons.duplicate(true)
	if _lessons.all(func(lesson: Variant) -> bool: return typeof(lesson) == TYPE_DICTIONARY and lesson.has("module_order")):
		_lessons.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.module_order) < int(b.module_order))
	_components_by_id.clear()
	_lesson_indexes.clear()
	for component in components:
		if typeof(component) == TYPE_DICTIONARY:
			_components_by_id[String(component.get("id", ""))] = component
	for index in _lessons.size():
		var lesson: Variant = _lessons[index]
		if typeof(lesson) == TYPE_DICTIONARY:
			_lesson_indexes[String(lesson.get("id", ""))] = index
	_active_lesson_index = -1
	if _library != null:
		_show_library()


func open_library() -> void:
	visible = true
	_show_library()
	opened.emit()


func start_lesson(lesson_id: String) -> bool:
	if not _lesson_indexes.has(lesson_id):
		return false
	_active_lesson_index = int(_lesson_indexes[lesson_id])
	_step_index = 0
	_show_player()
	_play_module_video(_lessons[_active_lesson_index])
	_present_current_step()
	return true


func get_current_step_component_id() -> String:
	if _active_lesson_index < 0:
		return ""
	var lesson: Dictionary = _lessons[_active_lesson_index]
	if _step_index < 0 or _step_index >= lesson.steps.size():
		return ""
	return String(lesson.steps[_step_index].get("component_id", ""))


func _build_library() -> void:
	if _library == null:
		return
	for child in _library.get_children():
		_library.remove_child(child)
		child.free()
	if _lessons.is_empty():
		var empty := Label.new()
		empty.text = "No lessons in this package"
		_library.add_child(empty)
		return
	for lesson in _lessons:
		if typeof(lesson) != TYPE_DICTIONARY:
			continue
		var button := Button.new()
		button.text = String(lesson.get("title", ""))
		button.tooltip_text = button.text
		button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var lesson_id := String(lesson.get("id", ""))
		button.pressed.connect(start_lesson.bind(lesson_id))
		_library.add_child(button)


func _show_library() -> void:
	if _video != null:
		_video.stop()
		_video.hide()
	if _library != null:
		_build_library()
		_library.visible = true
		_player.visible = false


func _show_player() -> void:
	_library.visible = false
	_player.visible = true


func _present_current_step() -> void:
	if _active_lesson_index < 0:
		return
	var lesson: Dictionary = _lessons[_active_lesson_index]
	var component_id := get_current_step_component_id()
	var component: Dictionary = _components_by_id.get(component_id, {})
	_lesson_title.text = String(lesson.get("title", ""))
	_step_status.text = "Step %d of %d" % [_step_index + 1, lesson.steps.size()]
	_component_label.text = "Locate: %s" % String(component.get("name", component_id))
	_narration.text = String(lesson.steps[_step_index].get("narration_text", "No approved text"))
	_previous_button.disabled = _step_index == 0
	_next_step_button.disabled = _step_index >= lesson.steps.size() - 1
	var next_id := String(lesson.get("next_lesson_id", ""))
	_next_lesson_button.disabled = next_id.is_empty() or not _lesson_indexes.has(next_id)
	_hands_on_button.visible = _tutorial_mode and _active_lesson_index == _lessons.size() - 1 and _next_step_button.disabled
	lesson_component_selected.emit(component_id)
	lesson_focus_requested.emit(component_id)


func _on_previous_step() -> void:
	if _active_lesson_index < 0 or _step_index <= 0:
		return
	_step_index -= 1
	_present_current_step()


func _on_next_step() -> void:
	if _active_lesson_index < 0:
		return
	var lesson: Dictionary = _lessons[_active_lesson_index]
	if _step_index >= lesson.steps.size() - 1:
		return
	_step_index += 1
	_present_current_step()


func _on_next_lesson() -> void:
	if _active_lesson_index < 0:
		return
	var next_id := String(_lessons[_active_lesson_index].get("next_lesson_id", ""))
	if not next_id.is_empty():
		start_lesson(next_id)


func _add_button(parent: HBoxContainer, text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.pressed.connect(callback)
	parent.add_child(button)
	return button


func _on_close_pressed() -> void:
	_video.stop()
	visible = false
	closed.emit()


func enable_handover() -> void:
	_tutorial_mode = true


func _play_module_video(lesson: Dictionary) -> void:
	_video.stop()
	_video.hide()
	_video_status.hide()
	var relative := String(lesson.get("video_path", ""))
	if package_folder.is_empty() or relative.is_empty():
		return
	var path := package_folder.path_join(relative)
	if not FileAccess.file_exists(path):
		_video_status.show()
		return
	var stream := VideoStreamTheora.new()
	stream.file = path
	_video.stream = stream
	_video.show()
	_video.play()

func _handover() -> void:
	_on_close_pressed()
	hands_on_requested.emit()

