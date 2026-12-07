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


func _ready() -> void:
	custom_minimum_size = Vector2(360, 260)
	var layout := VBoxContainer.new()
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
	_category = _add_field(layout, "Category")
	_description = _add_field(layout, "Description")
	_description.custom_minimum_size.y = 54
	_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_approver = _add_field(layout, "Approver")
	_approval_date = _add_field(layout, "Approval date")
	_approval_state = Label.new()
	_approval_state.text = "No component data available"
	_approval_state.add_theme_color_override("font_color", Color(1.0, 0.58, 0.18))
	_approval_state.add_theme_font_size_override("font_size", 16)
	layout.add_child(_approval_state)
	_image = TextureRect.new()
	_image.custom_minimum_size = Vector2(240, 120)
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
	_name.text = String(component_data.get("name", ""))
	_category.text = String(component_data.get("category", ""))
	_description.text = String(component_data.get("description", ""))
	_approver.text = String(component_data.get("approver", ""))
	_approval_date.text = String(component_data.get("approval_date", ""))
	var description := String(component_data.get("description", "")).strip_edges()
	var pending := missing or description.is_empty() or description.to_lower() == "pending approval"
	_approval_state.text = "No component data available" if missing else "No approved data"
	_approval_state.visible = pending
	_image.texture = null
	_image.visible = false
	var image_path := String(component_data.get("reference_image", ""))
	if not image_path.is_empty() and not package_folder.is_empty():
		var image := Image.load_from_file(package_folder.path_join(image_path))
		if image != null:
			_image.texture = ImageTexture.create_from_image(image)
			_image.visible = true


func _add_field(layout: VBoxContainer, label_text: String) -> Label:
	var row := HBoxContainer.new()
	var label := Label.new()
	label.text = label_text + ":"
	label.custom_minimum_size.x = 108
	row.add_child(label)
	var value := Label.new()
	value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(value, true)
	layout.add_child(row)
	return value
