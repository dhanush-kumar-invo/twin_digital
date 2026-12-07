class_name ExteriorControls
extends PanelContainer

signal explode_amount_requested(amount: float)
signal exterior_visibility_requested(component_ids: Array, hidden: bool)

var _slider: HSlider
var _assemblies: ItemList
var _hide_toggle: CheckButton


func _ready() -> void:
	custom_minimum_size = Vector2(300, 0)
	var layout := VBoxContainer.new()
	add_child(layout)
	var explode_label := Label.new()
	explode_label.text = "Explode assembly view"
	layout.add_child(explode_label)
	_slider = HSlider.new()
	_slider.min_value = 0.0
	_slider.max_value = 1.0
	_slider.step = 0.01
	_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_slider.value_changed.connect(_on_explode_value_changed)
	layout.add_child(_slider)
	_hide_toggle = CheckButton.new()
	_hide_toggle.text = "Hide selected assembly nodes"
	_hide_toggle.toggled.connect(_on_hide_toggled)
	layout.add_child(_hide_toggle)
	_assemblies = ItemList.new()
	_assemblies.select_mode = ItemList.SELECT_MULTI
	_assemblies.custom_minimum_size = Vector2(0, 140)
	_assemblies.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_assemblies.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_assemblies.multi_selected.connect(_on_assembly_selection_changed)
	layout.add_child(_assemblies)


func set_hideable_assemblies(assemblies: Array) -> void:
	if _assemblies == null:
		return
	_assemblies.clear()
	for assembly in assemblies:
		if typeof(assembly) != TYPE_DICTIONARY:
			continue
		var index := _assemblies.add_item(String(assembly.get("name", "")))
		_assemblies.set_item_metadata(index, String(assembly.get("id", "")))


func set_exterior_hidden(_component_ids: Array, hidden: bool) -> void:
	if _hide_toggle != null:
		_hide_toggle.set_pressed_no_signal(hidden)


func set_explode_amount(amount: float) -> void:
	if _slider != null:
		_slider.set_value_no_signal(amount)


func _selected_assembly_ids() -> Array:
	var ids: Array = []
	for index in _assemblies.get_selected_items():
		ids.append(String(_assemblies.get_item_metadata(index)))
	return ids


func _on_explode_value_changed(amount: float) -> void:
	explode_amount_requested.emit(amount)


func _on_hide_toggled(hidden: bool) -> void:
	exterior_visibility_requested.emit(_selected_assembly_ids(), hidden)


func _on_assembly_selection_changed(_index: int, _selected: bool) -> void:
	if _hide_toggle.button_pressed:
		exterior_visibility_requested.emit(_selected_assembly_ids(), true)
