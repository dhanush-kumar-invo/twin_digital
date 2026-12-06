extends GutTest

const ManagerScript = preload("res://viewer/component_manager.gd")
const TreeScript = preload("res://ui/component_tree.gd")

var _host: Node3D
var _slot: Node3D
var _manager: ComponentManager
var _model: Node3D
var _panel: MeshInstance3D


func before_each() -> void:
	_host = Node3D.new()
	add_child_autofree(_host)
	_slot = Node3D.new()
	_slot.name = "ModelSlot"
	_host.add_child(_slot)
	_manager = ManagerScript.new()
	_manager.name = "ComponentManager"
	_host.add_child(_manager)
	_model = Node3D.new()
	_model.name = "Vehicle"
	var assembly := Node3D.new()
	assembly.name = "Assembly"
	_model.add_child(assembly)
	_panel = MeshInstance3D.new()
	_panel.name = "Panel"
	_panel.mesh = BoxMesh.new()
	assembly.add_child(_panel)
	var wheel := MeshInstance3D.new()
	wheel.name = "Wheel"
	wheel.mesh = BoxMesh.new()
	_model.add_child(wheel)
	var helper := Node3D.new()
	helper.name = "Helper"
	_model.add_child(helper)
	_manager.accept_package(_model, [
		{"id": "assembly", "name": "Assembly", "node_path": "Assembly", "kind": "assembly"},
		{"id": "panel", "name": "Panel", "node_path": "Assembly/Panel", "parent_id": "assembly", "kind": "part"},
		{"id": "wheel", "name": "Wheel", "node_path": "Wheel", "kind": "part"},
		{"id": "helper", "name": "Helper", "node_path": "Helper", "kind": "helper"}
	])


func test_tree_data_is_nested_and_preserves_structural_kinds() -> void:
	var tree_data := _manager.get_tree_data()
	assert_eq(tree_data.size(), 3)
	assert_eq(tree_data[0].id, "assembly")
	assert_eq(tree_data[0].children[0].id, "panel")
	assert_eq(tree_data[1].kind, "part")
	var tree: ComponentTree = TreeScript.new()
	add_child_autofree(tree)
	tree.set_tree_data(tree_data)
	var assembly_item := _find_tree_item(tree, "assembly")
	assembly_item.collapsed = true
	assert_true(assembly_item.collapsed)
	assembly_item.collapsed = false
	assert_false(assembly_item.collapsed)


func test_tree_hides_helpers_until_toggled_and_filters_search() -> void:
	var tree: ComponentTree = TreeScript.new()
	add_child_autofree(tree)
	tree.set_tree_data(_manager.get_tree_data())
	assert_false(_tree_has_id(tree, "helper"))
	tree._helpers.button_pressed = true
	tree._helpers.toggled.emit(true)
	assert_true(_tree_has_id(tree, "helper"))
	tree._search.text = "wheel"
	tree._rebuild()
	assert_true(_tree_has_id(tree, "wheel"))
	assert_false(_tree_has_id(tree, "panel"))
	var selected: ComponentTree = TreeScript.new()
	add_child_autofree(selected)
	selected.set_tree_data(_manager.get_tree_data())
	selected.component_selected.connect(_manager.select_component)
	_manager.selection_changed.connect(selected.set_selected_component)
	var wheel_item := _find_tree_item(selected, "wheel")
	wheel_item.select(0)
	selected._on_item_selected()
	assert_eq(_manager.selected_component_id, "wheel")
	assert_eq(String(selected._tree.get_selected().get_metadata(0)), "wheel")


func test_selection_highlights_and_clear_restores_original_overlay() -> void:
	var original := StandardMaterial3D.new()
	_panel.material_overlay = original
	_manager.select_component("panel")
	assert_ne(_panel.material_overlay, original)
	var replacement := StandardMaterial3D.new()
	_panel.material_overlay = replacement
	_manager.select_component("wheel")
	assert_eq(_panel.material_overlay, original)
	_manager.select_component("panel")
	assert_ne(_panel.material_overlay, replacement)
	_manager.clear_selection()
	assert_eq(_panel.material_overlay, original)
	assert_eq(_manager.selected_component_id, "")


func test_visibility_show_all_and_reset_restore_original_state() -> void:
	assert_true(_manager.set_component_visibility("panel", false))
	assert_false(_panel.visible)
	assert_true(_manager.set_component_visibility("assembly", false))
	assert_false((_manager._component_nodes["assembly"] as Node3D).visible)
	_manager.show_all()
	assert_true(_panel.visible)
	assert_true((_manager._component_nodes["assembly"] as Node3D).visible)
	assert_true(_manager.set_component_visibility("wheel", false))
	_manager.reset_visual_state()
	assert_true(_panel.visible)
	assert_true((_manager._component_nodes["wheel"] as Node3D).visible)
	assert_false(_manager.set_component_visibility("helper", false))


func test_isolation_and_restore_preserve_visibility() -> void:
	_manager.set_component_visibility("wheel", false)
	_manager.select_component("assembly")
	assert_true(_manager.isolate_selected_assembly())
	assert_true((_manager._component_nodes["assembly"] as Node3D).visible)
	assert_false((_manager._component_nodes["wheel"] as Node3D).visible)
	assert_true((_manager._component_nodes["panel"] as Node3D).visible)
	_manager.restore_isolation()
	assert_true((_manager._component_nodes["assembly"] as Node3D).visible)
	assert_false((_manager._component_nodes["wheel"] as Node3D).visible)


func test_viewport_ray_selects_nearest_mesh_component() -> void:
	var wheel: MeshInstance3D = _manager._component_nodes["wheel"]
	wheel.position = Vector3(0, 0, -3)
	_panel.position = Vector3(0, 0, 3)
	_manager.pick_ray(Vector3.ZERO, Vector3(0, 0, -1))
	assert_eq(_manager.selected_component_id, "wheel")


func _tree_has_id(tree: ComponentTree, component_id: String) -> bool:
	return _find_tree_item(tree, component_id) != null


func _find_tree_item(tree: ComponentTree, component_id: String) -> TreeItem:
	var pending: Array[TreeItem] = []
	var root := tree._tree.get_root()
	if root == null:
		return null
	for child in root.get_children():
		pending.append(child)
	while not pending.is_empty():
		var item: TreeItem = pending.pop_back()
		if String(item.get_metadata(0)) == component_id:
			return item
		for child in item.get_children():
			pending.append(child)
	return null
