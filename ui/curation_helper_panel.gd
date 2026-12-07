class_name CurationHelperPanel
extends PanelContainer

signal export_visible_requested
signal export_selected_requested

var _visible_button: Button
var _selected_button: Button
var _status: Label


func _ready() -> void:
	var layout := VBoxContainer.new()
	add_child(layout)
	_visible_button = Button.new()
	_visible_button.text = "Export visible components"
	_visible_button.pressed.connect(func() -> void: export_visible_requested.emit())
	layout.add_child(_visible_button)
	_selected_button = Button.new()
	_selected_button.text = "Export selected"
	_selected_button.pressed.connect(func() -> void: export_selected_requested.emit())
	layout.add_child(_selected_button)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.text = "Curation helper is disabled."
	layout.add_child(_status)
	set_helper_mode_enabled(false)


func set_helper_mode_enabled(enabled: bool) -> void:
	visible = enabled
	if _status != null:
		_status.text = "Curation helper enabled." if enabled else "Curation helper is disabled."


func set_status(message: String) -> void:
	if _status != null:
		_status.text = message
