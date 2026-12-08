class_name ComponentTree
extends PanelContainer

signal component_selected(component_id: String)
signal visibility_requested(component_id: String, visible: bool)
signal show_all_requested
signal reset_requested
signal clear_selection_requested
signal isolate_requested
signal restore_isolation_requested
signal focus_group_requested(group_id: String)

var _tree: Tree
var _search: LineEdit
var _helpers: CheckButton
var _approved_only: CheckButton
var _focus_groups: OptionButton
var _status: Label
var _records: Array = []
var _selected_id := ""
var _building := false
var _isolation_active := false


func _ready() -> void:
	custom_minimum_size = Vector2(300, 0)
	var layout := VBoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(layout)
	_search = LineEdit.new()
	_search.placeholder_text = "Search components"
	_search.text_changed.connect(_on_filter_changed)
	layout.add_child(_search)
	_helpers = CheckButton.new()
	_helpers.text = "Show helpers"
	_helpers.toggled.connect(_on_filter_changed.bind(_search.text))
	layout.add_child(_helpers)
	_approved_only = CheckButton.new()
	_approved_only.text = "Approved components only"
	_approved_only.toggled.connect(_on_filter_changed.bind(_search.text))
	layout.add_child(_approved_only)
	_focus_groups = OptionButton.new()
	_focus_groups.item_selected.connect(_on_focus_group_selected)
	layout.add_child(_focus_groups)
	_tree = Tree.new()
	_tree.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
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
	_status.text = "Package ready" if not _records.is_empty() else "No package loaded"
	_rebuild()


func set_focus_groups(groups: Array) -> void:
	_focus_groups.clear()
	_focus_groups.add_item("Choose focus group")
	_focus_groups.set_item_metadata(0, "")
	for group in groups:
		if typeof(group) == TYPE_DICTIONARY:
			var empty: bool = group.get("component_ids", []).is_empty()
			_focus_groups.add_item("No engine group defined" if empty and group.get("id") == "engine-bay" else String(group.get("label", "")))
			_focus_groups.set_item_disabled(_focus_groups.item_count - 1, empty)
			_focus_groups.set_item_metadata(_focus_groups.item_count - 1, String(group.get("id", "")))


func set_selected_component(component_id: String) -> void:
	_selected_id = component_id
	_select_tree_item(component_id)


func set_isolation_active(active: bool) -> void:
	_isolation_active = active
	_status.text = "Assembly isolated" if active else ("No package loaded" if _records.is_empty() else "Package ready")
	_rebuild()


func set_focus_group_status(message: String) -> void:
	_status.text = message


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
	var approved := _is_approved(record)
	var node_name := String(record.get("name", ""))
	var display_name := String(record.get("display_name", "")).strip_edges()
	var shown_name := display_name if approved and not display_name.is_empty() else node_name
	var own_matches := filter_text.is_empty() or node_name.to_lower().contains(filter_text) or shown_name.to_lower().contains(filter_text)
	var own_allowed := (not is_helper or _helpers.button_pressed) and (not _approved_only.button_pressed or approved)
	var include := (own_allowed and own_matches) or child_matches
	if not include:
		return false
	var item := _tree.create_item(parent)
	item.set_text(0, shown_name)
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
	var approved := _is_approved(record)
	var kind := String(record.get("kind", ""))
	var allowed := (kind != "helper" or _helpers.button_pressed) and (not _approved_only.button_pressed or approved)
	var node_name := String(record.get("name", ""))
	var display_name := String(record.get("display_name", "")).strip_edges()
	var shown_name := display_name if approved and not display_name.is_empty() else node_name
	if allowed and (filter_text.is_empty() or node_name.to_lower().contains(filter_text) or shown_name.to_lower().contains(filter_text)):
		return true
	for child in record.get("children", []):
		if _record_matches(child, filter_text):
			return true
	return false


func _is_approved(record: Dictionary) -> bool:
	if record.has("approved"):
		return bool(record.approved)
	var description := String(record.get("description", "")).strip_edges().to_lower()
	return not description.is_empty() and description != "pending approval" \
		and not String(record.get("source_url", "")).strip_edges().is_empty() \
		and not String(record.get("approver", "")).strip_edges().is_empty() \
		and not String(record.get("approval_date", "")).strip_edges().is_empty()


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
			var ancestor := item.get_parent()
			while ancestor != null and ancestor != root:
				ancestor.collapsed = false
				ancestor = ancestor.get_parent()
			item.select(0)
			_tree.scroll_to_item(item, true)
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


func _on_focus_group_selected(index: int) -> void:
	var group_id := String(_focus_groups.get_item_metadata(index))
	if not group_id.is_empty():
		focus_group_requested.emit(group_id)
