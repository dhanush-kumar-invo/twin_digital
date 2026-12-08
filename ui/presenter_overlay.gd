extends CanvasLayer

const CAPTIONS := "res://content/demo-captions.json"

var _caption: Label
var _moments: Array = []
var _index := 0

func _ready() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CAPTIONS))
	if parsed is Array:
		_moments = parsed
	var panel := PanelContainer.new()
	add_child(panel)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	panel.offset_left = -210
	panel.offset_right = 210
	panel.offset_top = -74
	panel.offset_bottom = -12
	_caption = Label.new()
	_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(_caption)
	visible = bool(get_tree().get_meta("demo_presenter", OS.get_cmdline_user_args().has("--presenter")))
	_refresh()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_F5:
		visible = not visible
		get_tree().set_meta("demo_presenter", visible)
		get_viewport().set_input_as_handled()
		return
	if not visible:
		return
	var viewer := get_parent()
	match event.keycode:
		KEY_F6:
			get_viewport().set_input_as_handled()
			get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
			return
		KEY_F7:
			if not _moments.is_empty():
				_index = (_index + 1) % _moments.size()
			_refresh()
		KEY_F8:
			var tree_panel: Control = viewer.get_node("Overlay/ComponentTree")
			if not viewer.get_node("Overlay/LessonLibrary").visible and not viewer.get_node("Overlay/AboutPanel").visible:
				tree_panel.visible = not tree_panel.visible
		KEY_F9:
			var info: Control = viewer.get_node("Overlay/ComponentInfoPanel")
			if not viewer.get_node("Overlay/AboutPanel").visible:
				info.visible = not info.visible
		KEY_F10:
			viewer.call("_on_choose_package_pressed")
		KEY_F11:
			var window := get_window()
			window.mode = Window.MODE_WINDOWED if window.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		_:
			return
	get_viewport().set_input_as_handled()

func _refresh() -> void:
	var instruction := "Presenter captions unavailable."
	if not _moments.is_empty():
		instruction = "%d/%d  %s" % [_index + 1, _moments.size(), str(_moments[_index])]
	_caption.text = instruction + "\nF7 next  ·  F5 hide"

