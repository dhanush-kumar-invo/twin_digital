class_name ComponentTree
extends PanelContainer

signal component_selected(component_id: String)
signal visibility_requested(component_id: String, visible: bool)
signal show_all_requested
signal reset_requested
signal clear_selection_requested
signal isolate_requested
signal restore_isolation_requested

var _tree: Tree
var _search: LineEdit
var _helpers: CheckButton
var _status: Label
var _records: Array = []
var _selected_id := ""
var _building := false
var _isolation_active := false


func _ready() -> void:
	custom_minimum_size = Vector2(300, 0)
	var layout := VBoxContainer.new()
	add_child(layout)
	_search = LineEdit.new()
	_search.placeholder_text = "Search components"
	_search.text_changed.connect(_on_filter_changed)
	layout.add_child(_search)
	_helpers = CheckButton.new()
	_helpers.text = "Show helpers"
	_helpers.toggled.connect(_on_filter_changed.bind(_search.text))
	layout.add_child(_helpers)
	_tree = Tree.new()
	_tree.columns = 2
	_tree.hide_root = true
	_tree.column_titles_visible = true
	_tree.set_column_title(0, "Components")
	_tree.set_column_title(1, "Visible")
	_tree.set_column_expand(0, true)
	_tree.set_column_custom_minimum_width(1, 62)
	_tree.item_selected.connect(_on_item_selected)
	_tree.item_edited.connect(_on_item_edited)
	layout.add_child(_tree, true)
	var row := HBoxContainer.new()
	for item in [["Show all", _on_show_all], ["Reset all", _on_reset], ["Clear", _on_clear], ["Isolate", _on_isolate], ["Restore", _on_restore]]:
		var button := Button.new()
		button.text = item[0]
		button.pressed.connect(item[1])
		row.add_child(button)
	layout.add_child(row)
	_status = Label.new()
	_status.text = "No package loaded"
	layout.add_child(_status)


func set_tree_data(data: Array) -> void:
	_records = data
	_rebuild()


func set_selected_component(component_id: String) -> void:
	_selected_id = component_id
	_select_tree_item(component_id)


func set_isolation_active(active: bool) -> void:
	_isolation_active = active
	_status.text = "Assembly isolated" if active else ("No package loaded" if _records.is_empty() else "Package ready")
	_rebuild()


func _rebuild() -> void:
	if _tree == null:
		return
	_building = true
	_tree.clear()
	var root := _tree.create_item()
	var filter_text := _search.text.strip_edges().to_lower()
	for record in _records:
		_add_visible_record(root, record, filter_text)
	_building = false
	_select_tree_item(_selected_id)


func _add_visible_record(parent: TreeItem, record: Dictionary, filter_text: String) -> bool:
	var children: Array = record.get("children", [])
	var child_matches := false
	for child in children:
		child_matches = _record_matches(child, filter_text) or child_matches
	var is_helper := String(record.get("kind", "")) == "helper"
	var own_matches := filter_text.is_empty() or String(record.get("name", "")).to_lower().contains(filter_text)
	var include := (not is_helper or _helpers.button_pressed) and (filter_text.is_empty() or own_matches or child_matches)
	if not include:
		return false
	var item := _tree.create_item(parent)
	item.set_text(0, String(record.get("name", "")))
	item.set_metadata(0, String(record.get("id", "")))
	item.set_metadata(1, String(record.get("kind", "")))
	item.set_selectable(0, true)
	var kind := String(record.get("kind", ""))
	if kind == "assembly" or kind == "part":
		item.set_cell_mode(1, TreeItem.CELL_MODE_CHECK)
		item.set_checked(1, bool(record.get("visible", true)))
		item.set_editable(1, not _isolation_active)
	else:
		item.set_text(1, "")
	for child in children:
		_add_visible_record(item, child, filter_text)
	if not filter_text.is_empty():
		item.collapsed = false
	return true


func _record_matches(record: Dictionary, filter_text: String) -> bool:
	if filter_text.is_empty() or String(record.get("name", "")).to_lower().contains(filter_text):
		return true
	for child in record.get("children", []):
		if _record_matches(child, filter_text):
			return true
	return false


func _select_tree_item(component_id: String) -> void:
	if _tree == null:
		return
	var pending: Array[TreeItem] = []
	var root := _tree.get_root()
	if root == null:
		return
	for child in root.get_children():
		pending.append(child)
	while not pending.is_empty():
		var item: TreeItem = pending.pop_back()
		if String(item.get_metadata(0)) == component_id:
			item.select(0)
			return
		for child in item.get_children():
			pending.append(child)


func _on_filter_changed(_value: Variant = null, _bound_value: Variant = null) -> void:
	_rebuild()


func _on_item_selected() -> void:
	if _building:
		return
	var item := _tree.get_selected()
	if item != null:
		component_selected.emit(String(item.get_metadata(0)))


func _on_item_edited() -> void:
	if _building:
		return
	var item := _tree.get_edited()
	if item != null:
		visibility_requested.emit(String(item.get_metadata(0)), item.is_checked(1))


func _on_show_all() -> void: show_all_requested.emit()
func _on_reset() -> void: reset_requested.emit()
func _on_clear() -> void: clear_selection_requested.emit()
func _on_isolate() -> void: isolate_requested.emit()
func _on_restore() -> void: restore_isolation_requested.emit()
