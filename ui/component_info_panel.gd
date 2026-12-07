class_name ComponentInfoPanel
extends PanelContainer

var _name: Label
var _category: Label
var _description: Label
var _approver: Label
var _approval_date: Label
var _approval_state: Label
var _image: TextureRect
var _package_status: Label
var _component_id: Label
var _node_path: Label
var _copy_id_button: Button
var _clipboard_writer: Callable


func _ready() -> void:
	_clipboard_writer = Callable(self, "_write_to_clipboard")
	custom_minimum_size = Vector2(400, 300)
	var layout := VBoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(layout)
	_package_status = Label.new()
	_package_status.name = "ContentStatusBanner"
	_package_status.text = "CONTENT STATUS: NOT LOADED"
	_package_status.add_theme_font_size_override("font_size", 17)
	_package_status.add_theme_color_override("font_color", Color(1.0, 0.72, 0.28))
	layout.add_child(_package_status)
	_name = Label.new()
	_name.add_theme_font_size_override("font_size", 20)
	_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(_name)
	_component_id = _add_field(layout, "Component ID")
	_node_path = _add_field(layout, "Node path")
	_component_id.name = "ComponentID"
	_node_path.name = "NodePath"
	_copy_id_button = Button.new()
	_copy_id_button.name = "CopyComponentID"
	_copy_id_button.text = "Copy component ID"
	_copy_id_button.disabled = true
	_copy_id_button.pressed.connect(_copy_component_id)
	layout.add_child(_copy_id_button)
	_category = _add_field(layout, "Category")
	_description = _add_field(layout, "Description")
	_description.custom_minimum_size.y = 38
	_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_approver = _add_field(layout, "Approver")
	_approval_date = _add_field(layout, "Approval date")
	_approval_state = Label.new()
	_approval_state.text = "No approved data"
	_approval_state.add_theme_color_override("font_color", Color(1.0, 0.58, 0.18))
	_approval_state.add_theme_font_size_override("font_size", 16)
	layout.add_child(_approval_state)
	_image = TextureRect.new()
	_image.custom_minimum_size = Vector2(240, 0)
	_image.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	layout.add_child(_image)
	show_component_data({}, "")
	set_package_status("")


func set_package_status(status: String) -> void:
	if _package_status == null:
		return
	var normalized := status.strip_edges()
	_package_status.text = "CONTENT STATUS: NOT LOADED" if normalized.is_empty() else "CONTENT STATUS: " + normalized.replace("_", " ").to_upper()


func show_component_data(component_data: Dictionary, package_folder: String) -> void:
	if _name == null:
		return
	var missing := component_data.is_empty()
	_component_id.text = String(component_data.get("component_id", component_data.get("id", "")))
	_node_path.text = String(component_data.get("node_path", ""))
	_component_id.tooltip_text = _component_id.text
	_node_path.tooltip_text = _node_path.text
	_copy_id_button.disabled = _component_id.text.is_empty()
	_name.text = String(component_data.get("name", ""))
	_category.text = String(component_data.get("category", ""))
	_description.text = String(component_data.get("description", ""))
	_approver.text = String(component_data.get("approver", ""))
	_approval_date.text = String(component_data.get("approval_date", ""))
	var description := String(component_data.get("description", "")).strip_edges()
	var pending := missing or description.is_empty() or description.to_lower() == "pending approval"
	_approval_state.text = "No approved data"
	_approval_state.visible = pending
	_image.texture = null
	_image.visible = false
	var image_path := String(component_data.get("reference_image", ""))
	if not image_path.is_empty() and not package_folder.is_empty():
		var image := Image.load_from_file(package_folder.path_join(image_path))
		if image != null:
			_image.texture = ImageTexture.create_from_image(image)
			_image.visible = true


func _copy_component_id() -> void:
	if not _component_id.text.is_empty() and _clipboard_writer.is_valid():
		_clipboard_writer.call(_component_id.text)


func _write_to_clipboard(value: String) -> void:
	DisplayServer.clipboard_set(value)


func _add_field(layout: VBoxContainer, label_text: String) -> Label:
	var row := HBoxContainer.new()
	var label := Label.new()
	label.text = label_text + ":"
	label.custom_minimum_size.x = 108
	row.add_child(label)
	var value := Label.new()
	value.autowrap_mode = TextServer.AUTOWRAP_OFF
	value.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	value.custom_minimum_size.y = 20
	row.add_child(value, true)
	layout.add_child(row)
	return value
