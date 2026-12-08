extends GutTest

const ManagerScript = preload("res://viewer/component_manager.gd")
const TreeScript = preload("res://ui/component_tree.gd")
const CameraScript = preload("res://viewer/model_camera.gd")

var _host: Node3D
var _slot: Node3D
var _manager: ComponentManager
var _model: Node3D
var _wrapper: Node3D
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
	_wrapper = Node3D.new()
	_wrapper.name = "Wrapper"
	_model.add_child(_wrapper)
	_wrapper.add_child(assembly)
	_panel = MeshInstance3D.new()
	_panel.name = "Panel"
	_panel.mesh = BoxMesh.new()
	assembly.add_child(_panel)
	var second_part := MeshInstance3D.new()
	second_part.name = "SecondPart"
	second_part.mesh = BoxMesh.new()
	assembly.add_child(second_part)
	var wheel := MeshInstance3D.new()
	wheel.name = "Wheel"
	wheel.mesh = BoxMesh.new()
	_model.add_child(wheel)
	var helper := Node3D.new()
	helper.name = "Helper"
	_model.add_child(helper)
	_manager.accept_package(_model, [
		{"id": "wrapper", "name": "Wrapper", "node_path": "Wrapper", "kind": "assembly"},
		{"id": "assembly", "name": "Assembly", "node_path": "Wrapper/Assembly", "parent_id": "wrapper", "kind": "assembly"},
		{"id": "panel", "name": "Panel", "node_path": "Wrapper/Assembly/Panel", "parent_id": "assembly", "kind": "part", "display_name": "Approved panel", "description": "Approved fixture description", "source_url": "https://example.invalid/panel", "approver": "Reviewer", "approval_date": "2026-12-06"},
		{"id": "second-part", "name": "SecondPart", "node_path": "Wrapper/Assembly/SecondPart", "parent_id": "assembly", "kind": "part"},
		{"id": "wheel", "name": "Wheel", "node_path": "Wheel", "kind": "part"},
		{"id": "helper", "name": "Helper", "node_path": "Helper", "kind": "helper"}
	], "")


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
	assert_null(_find_tree_item(tree, "wrapper"), "A single-child meshless wrapper is collapsed from the tree.")
	assembly_item.collapsed = true
	assert_true(assembly_item.collapsed)
	assembly_item.collapsed = false
	assert_false(assembly_item.collapsed)
	assert_eq(tree._status.text, "Package ready")


func test_selected_tree_item_expands_ancestors_and_scrolls_into_visible_rows() -> void:
	var tree: ComponentTree = TreeScript.new()
	tree.custom_minimum_size = Vector2(300, 120)
	add_child_autofree(tree)
	await get_tree().process_frame
	tree._tree.custom_minimum_size = Vector2(280, 80)
	tree.set_tree_data(_manager.get_tree_data())
	tree.set_selected_component("panel")
	await get_tree().process_frame
	var item := _find_tree_item(tree, "panel")
	assert_not_null(item)
	assert_false(_find_tree_item(tree, "assembly").collapsed)
	assert_true(Rect2(Vector2.ZERO, tree._tree.size).intersects(tree._tree.get_item_area_rect(item)))
	assert_eq(item.get_text(0), "Approved panel")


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


func test_tree_uses_approved_display_name_and_filters_to_approved_entries() -> void:
	var tree: ComponentTree = TreeScript.new()
	add_child_autofree(tree)
	tree.set_tree_data(_manager.get_tree_data())
	assert_eq(_find_tree_item(tree, "panel").get_text(0), "Approved panel")
	tree._approved_only.button_pressed = true
	tree._rebuild()
	assert_not_null(_find_tree_item(tree, "panel"))
	assert_null(_find_tree_item(tree, "wheel"))


func test_selection_highlights_and_clear_restores_original_overlay() -> void:
	var original := StandardMaterial3D.new()
	_panel.material_overlay = original
	_manager.select_component("panel")
	assert_ne(_panel.material_overlay, original)
	assert_eq(_manager._highlight_material.albedo_color, Color(0.0, 0.88, 1.0, 0.78), "Selection uses the high-contrast cyan overlay.")
	assert_eq(_manager._highlight_material.emission, Color(0.0, 0.95, 1.0))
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
	assert_true(_wrapper.visible, "An ancestor wrapper remains visible so the isolated assembly can render.")
	assert_true((_manager._component_nodes["assembly"] as Node3D).visible)
	assert_true((_manager._component_nodes["panel"] as Node3D).visible)
	assert_false((_manager._component_nodes["wheel"] as Node3D).visible)
	_manager.restore_isolation()
	assert_true((_manager._component_nodes["assembly"] as Node3D).visible)
	assert_false((_manager._component_nodes["wheel"] as Node3D).visible)


func test_explode_moves_assemblies_and_reset_restores_exact_transforms() -> void:
	var original: Dictionary = _manager._original_transforms.duplicate(true)
	_manager.set_explode_amount(1.0, false)
	var moved := false
	for component_id in original:
		var node: Node3D = _manager._component_nodes[component_id]
		if node.global_position.distance_to(original[component_id].origin) > 0.00001:
			moved = true
	assert_true(moved, "At least one assembly and its descendants move at full explode amount.")
	_manager.reset_visual_state()
	for component_id in original:
		var node: Node3D = _manager._component_nodes[component_id]
		assert_true(_transform_within_tolerance(node.global_transform, original[component_id], 0.00001), "Transform restored for %s" % component_id)
	assert_eq(_manager.get_explode_amount(), 0.0)


func test_exterior_toggle_hides_selected_top_level_assembly_and_restores_visibility() -> void:
	var assembly: Node3D = _manager._component_nodes["wrapper"]
	assert_true(_manager.set_exterior_hidden(["wrapper"], true))
	assert_false(assembly.visible)
	assert_true(_manager.set_exterior_hidden(["wrapper"], false))
	assert_true(assembly.visible)
	assert_true(_manager.set_exterior_hidden(["wrapper"], true))
	assert_false(assembly.visible)
	_manager.reset_visual_state()
	assert_true(assembly.visible)


func test_hide_list_accepts_nested_structural_assemblies_only_when_user_selected() -> void:
	var candidates := _manager._get_hideable_assemblies()
	assert_eq(candidates.size(), 2)
	assert_true(_manager.set_exterior_hidden(["assembly"], true))
	assert_false((_manager._component_nodes["assembly"] as Node3D).visible)
	assert_true((_manager._component_nodes["wrapper"] as Node3D).visible)
	assert_true(_manager._component_nodes["wheel"].visible)
	assert_true(_manager.set_exterior_hidden(["assembly"], false))
	assert_true((_manager._component_nodes["assembly"] as Node3D).visible)


func test_exploded_bounds_update_camera_and_reset_bounds_to_original() -> void:
	var camera: ModelCamera = CameraScript.new()
	_host.add_child(camera)
	_manager.model_bounds_ready.connect(camera.frame_bounds)
	_manager.model_bounds_ready.emit(_manager._model_bounds(_model))
	var initial_distance: float = camera._wanted_distance
	_manager.set_explode_amount(0.5, false)
	var exploded_distance: float = camera._wanted_distance
	assert_gt(exploded_distance, initial_distance, "Camera framing expands to the actual exploded model bounds.")
	_manager.reset_visual_state()
	assert_almost_eq(camera._wanted_distance, initial_distance, 0.00001)


func test_explode_request_uses_smooth_tween() -> void:
	_manager.set_explode_amount(1.0, true)
	assert_true(_manager._explode_tween != null)
	assert_true(_manager._explode_tween.is_running())
	await get_tree().create_timer(0.6).timeout
	assert_eq(_manager.get_explode_amount(), 1.0)
	_manager.set_explode_amount(0.0, true)
	await get_tree().create_timer(0.6).timeout
	assert_eq(_manager.get_explode_amount(), 0.0)


func test_component_focus_bounds_are_derived_from_component_subtree() -> void:
	var camera: ModelCamera = CameraScript.new()
	_host.add_child(camera)
	_manager.component_focus_ready.connect(camera.frame_bounds)
	var expected: AABB = _manager._subtree_bounds(_manager._component_nodes["assembly"])
	assert_true(_manager.focus_component("assembly"))
	assert_eq(camera._wanted_target, expected.get_center())
	assert_eq(camera._home_target, expected.get_center())


func test_focus_group_frames_isolates_and_restores_prior_visibility() -> void:
	var camera: ModelCamera = CameraScript.new()
	_host.add_child(camera)
	_manager.component_focus_ready.connect(camera.frame_bounds)
	var other_part: Node3D = _manager._component_nodes["second-part"]
	other_part.visible = false
	var expected: AABB = _manager._subtree_bounds(_manager._component_nodes["panel"])
	_manager._focus_groups = [{"id": "engine-bay", "label": "Engine Bay", "component_ids": ["panel"]}]
	assert_true(_manager.focus_group("engine-bay"))
	assert_eq(camera._wanted_target, expected.get_center())
	assert_true((_manager._component_nodes["panel"] as Node3D).visible)
	assert_false(other_part.visible)
	assert_false((_manager._component_nodes["wheel"] as Node3D).visible)
	_manager.restore_isolation()
	assert_true((_manager._component_nodes["panel"] as Node3D).visible)
	assert_false(other_part.visible, "Restore keeps pre-focus visibility state.")
	assert_true((_manager._component_nodes["wheel"] as Node3D).visible)


func test_empty_focus_group_does_not_change_visibility() -> void:
	_manager._focus_groups = [{"id": "engine-bay", "label": "Engine Bay", "component_ids": []}]
	var messages: Array[String] = []
	_manager.focus_group_status.connect(func(message: String) -> void: messages.append(message))
	assert_false(_manager.focus_group("engine-bay"))
	assert_true((_manager._component_nodes["wheel"] as Node3D).visible)
	assert_string_contains("\n".join(messages), "has no component IDs")


func test_tree_lists_focus_group_labels_and_emits_selected_id() -> void:
	var tree: ComponentTree = TreeScript.new()
	add_child_autofree(tree)
	var requested: Array[String] = []
	tree.focus_group_requested.connect(func(group_id: String) -> void: requested.append(group_id))
	tree.set_focus_groups([{"id": "engine-bay", "label": "Engine Bay", "component_ids": ["wheel"]}])
	assert_eq(tree._focus_groups.get_item_text(1), "Engine Bay")
	tree._on_focus_group_selected(1)
	assert_eq(requested, ["engine-bay"])
	tree.set_focus_groups([{ "id": "engine-bay", "label": "Engine Bay", "component_ids": [] }])
	assert_eq(tree._focus_groups.get_item_text(1), "No engine group defined")
	assert_true(tree._focus_groups.is_item_disabled(1))


func test_viewport_ray_selects_nearest_mesh_component() -> void:
	var wheel: MeshInstance3D = _manager._component_nodes["wheel"]
	wheel.position = Vector3(0, 0, -3)
	_panel.position = Vector3(0, 0, 3)
	(_manager._component_nodes["second-part"] as Node3D).position = Vector3(0, 0, 3)
	_manager.pick_ray(Vector3.ZERO, Vector3(0, 0, -1))
	assert_eq(_manager.selected_component_id, "wheel")


func _tree_has_id(tree: ComponentTree, component_id: String) -> bool:
	return _find_tree_item(tree, component_id) != null


func _transform_within_tolerance(actual: Transform3D, expected: Transform3D, tolerance: float) -> bool:
	return actual.origin.distance_to(expected.origin) <= tolerance \
		and actual.basis.x.distance_to(expected.basis.x) <= tolerance \
		and actual.basis.y.distance_to(expected.basis.y) <= tolerance \
		and actual.basis.z.distance_to(expected.basis.z) <= tolerance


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

