class_name ComponentManager
extends Node

signal tree_data_changed(tree_data: Array)
signal selection_changed(component_id: String)
signal isolation_changed(active: bool)
signal model_bounds_ready(bounds: AABB)
signal component_info_changed(component_data: Dictionary, package_folder: String)
signal top_level_assemblies_changed(assemblies: Array)
signal exterior_visibility_changed(component_ids: Array, hidden: bool)
signal explode_amount_changed(amount: float)
signal component_focus_ready(bounds: AABB)
signal focus_groups_changed(groups: Array)
signal focus_group_status(message: String)

@onready var _model_slot: Node3D = get_node("../ModelSlot")

var selected_component_id := ""
var _model_root: Node3D
var _package_folder := ""
var _components: Dictionary = {}
var _component_nodes: Dictionary = {}
var _component_order: Array[String] = []
var _children_by_id: Dictionary = {}
var _original_visibility: Dictionary = {}
var _original_transforms: Dictionary = {}
var _assembly_explode_deltas: Dictionary = {}
var _hidden_exterior_ids: Array[String] = []
var _exterior_visibility: Dictionary = {}
var _explode_amount := 0.0
var _explode_tween: Tween
var _isolation_visibility: Dictionary = {}
var _isolation_active := false
var _highlighted_meshes: Dictionary = {}
var _highlight_material: StandardMaterial3D
var _pickables: Array[Dictionary] = []
var _focus_groups: Array = []
var _focus_group_visibility: Dictionary = {}
var _active_focus_group_id := ""


func _ready() -> void:
	_highlight_material = StandardMaterial3D.new()
	_highlight_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_highlight_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_highlight_material.albedo_color = Color(1.0, 0.62, 0.08, 0.42)
	_highlight_material.emission_enabled = true
	_highlight_material.emission = Color(1.0, 0.4, 0.02)


func accept_package(model_root: Node3D, component_records: Array, package_folder: String, focus_groups: Array = []) -> void:
	if model_root == null:
		return
	restore_focus_group()
	clear_selection()
	restore_isolation()
	if is_instance_valid(_model_root):
		if _model_root.get_parent() != null:
			_model_root.get_parent().remove_child(_model_root)
		_model_root.free()
	_model_root = model_root
	_package_folder = package_folder
	_focus_groups = focus_groups.duplicate(true)
	_model_slot.add_child(_model_root)
	_components.clear()
	_component_nodes.clear()
	_component_order.clear()
	_children_by_id.clear()
	_original_visibility.clear()
	_original_transforms.clear()
	_assembly_explode_deltas.clear()
	_hidden_exterior_ids.clear()
	_exterior_visibility.clear()
	_explode_amount = 0.0
	_pickables.clear()

	for raw_record in component_records:
		if typeof(raw_record) != TYPE_DICTIONARY:
			continue
		var record: Dictionary = raw_record.duplicate(true)
		var component_id := String(record.get("id", ""))
		var node := _model_root.get_node_or_null(NodePath(String(record.get("node_path", ""))))
		if component_id.is_empty() or node == null:
			push_error("Component manager could not resolve a validated component node.")
			continue
		_components[component_id] = record
		_component_nodes[component_id] = node
		_component_order.append(component_id)
		_children_by_id[component_id] = []
		if node is Node3D:
			_original_visibility[component_id] = (node as Node3D).visible
		if node is MeshInstance3D:
			_pickables.append({"id": component_id, "node": node})

	for component_id in _component_order:
		var record: Dictionary = _components[component_id]
		var parent_id := String(record.get("parent_id", ""))
		if not parent_id.is_empty() and _children_by_id.has(parent_id):
			_children_by_id[parent_id].append(component_id)
		if _component_nodes[component_id] is Node3D:
			_original_transforms[component_id] = (_component_nodes[component_id] as Node3D).global_transform

	_prepare_assembly_explode_deltas()

	tree_data_changed.emit(get_tree_data())
	var bounds := _model_bounds(_model_root)
	model_bounds_ready.emit(bounds)
	top_level_assemblies_changed.emit(_get_top_level_assemblies())
	focus_groups_changed.emit(_focus_groups.duplicate(true))
	component_info_changed.emit({}, _package_folder)


func get_tree_data() -> Array:
	var roots: Array = []
	for component_id in _component_order:
		var record: Dictionary = _components[component_id]
		var parent_id := String(record.get("parent_id", ""))
		if parent_id.is_empty() or not _components.has(parent_id):
			roots.append(_snapshot_node(component_id))
	return roots


func select_component(component_id: String) -> void:
	if not _components.has(component_id):
		clear_selection()
		return
	if selected_component_id == component_id:
		return
	_restore_highlight()
	selected_component_id = component_id
	_apply_highlight(component_id)
	selection_changed.emit(selected_component_id)
	var selected_record: Dictionary = _components[component_id].duplicate(true)
	selected_record["component_id"] = component_id
	component_info_changed.emit(selected_record, _package_folder)


func clear_selection() -> void:
	if not selected_component_id.is_empty():
		_restore_highlight()
		selected_component_id = ""
		selection_changed.emit("")
	component_info_changed.emit({}, _package_folder)


func visible_mesh_components() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for component_id in _component_order:
		var node: Node = _component_nodes[component_id]
		if node is MeshInstance3D and (node as MeshInstance3D).mesh != null and _visible_through_model_root(node):
			result.append(_export_record(component_id, node))
	return result


func selected_mesh_component() -> Array[Dictionary]:
	if selected_component_id.is_empty() or not _component_nodes.has(selected_component_id):
		return []
	var node: Node = _component_nodes[selected_component_id]
	if not node is MeshInstance3D or (node as MeshInstance3D).mesh == null:
		return []
	return [_export_record(selected_component_id, node)]


func _visible_through_model_root(node: Node) -> bool:
	var cursor: Node = node
	while cursor != null:
		if cursor is CanvasItem and not (cursor as CanvasItem).visible:
			return false
		if cursor is Node3D and not (cursor as Node3D).visible:
			return false
		if cursor == _model_root:
			return true
		cursor = cursor.get_parent()
	return false


func _export_record(component_id: String, node: Node) -> Dictionary:
	return {"component_id": component_id, "node_name": String(node.name)}


func set_component_visibility(component_id: String, visible: bool) -> bool:
	if _isolation_active or not _active_focus_group_id.is_empty() or not _components.has(component_id):
		return false
	var record: Dictionary = _components[component_id]
	if not ["assembly", "part"].has(record.get("kind", "")):
		return false
	var node: Node = _component_nodes[component_id]
	if not node is Node3D:
		return false
	(node as Node3D).visible = visible
	tree_data_changed.emit(get_tree_data())
	return true


func show_all() -> void:
	if not _active_focus_group_id.is_empty():
		restore_focus_group()
	if _isolation_active:
		restore_isolation()
	_restore_exterior_visibility()
	for component_id in _component_order:
		var node: Node = _component_nodes[component_id]
		if node is Node3D:
			(node as Node3D).visible = true
	tree_data_changed.emit(get_tree_data())


func reset_visual_state() -> void:
	if not _active_focus_group_id.is_empty():
		restore_focus_group()
	if _isolation_active:
		restore_isolation()
	_restore_exterior_visibility()
	set_explode_amount(0.0, false)
	for component_id in _component_order:
		var node: Node = _component_nodes[component_id]
		if node is Node3D:
			(node as Node3D).visible = bool(_original_visibility.get(component_id, true))
	clear_selection()
	tree_data_changed.emit(get_tree_data())


func set_explode_amount(amount: float, animate: bool = true) -> void:
	var target := clampf(amount, 0.0, 1.0)
	if _explode_tween != null and _explode_tween.is_running():
		_explode_tween.kill()
	if animate and is_inside_tree() and not is_equal_approx(_explode_amount, target):
		_explode_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		_explode_tween.tween_method(_apply_explode_amount, _explode_amount, target, 0.45)
	else:
		_apply_explode_amount(target)


func get_explode_amount() -> float:
	return _explode_amount


func focus_component(component_id: String) -> bool:
	if not _component_nodes.has(component_id):
		return false
	var node: Node = _component_nodes[component_id]
	if not node is Node3D:
		return false
	var bounds := _subtree_bounds(node)
	if bounds.size.length_squared() <= 0.000001:
		return false
	component_focus_ready.emit(bounds)
	return true


func focus_group(group_id: String) -> bool:
	if _isolation_active or not _active_focus_group_id.is_empty():
		return false
	var group: Dictionary = {}
	for candidate in _focus_groups:
		if typeof(candidate) == TYPE_DICTIONARY and String(candidate.get("id", "")) == group_id:
			group = candidate
			break
	if group.is_empty():
		focus_group_status.emit("Unknown focus group: %s" % group_id)
		return false
	var members: Array = group.get("component_ids", [])
	if members.is_empty():
		focus_group_status.emit("Focus group '%s' has no component IDs." % String(group.get("label", group_id)))
		return false
	var included: Dictionary = {}
	var bounds_found := false
	var combined_bounds := AABB()
	for raw_id in members:
		var component_id := String(raw_id)
		if not _component_nodes.has(component_id):
			continue
		included[component_id] = true
		var cursor_id := component_id
		while _components.has(cursor_id):
			var parent_id := String(_components[cursor_id].get("parent_id", ""))
			if parent_id.is_empty():
				break
			included[parent_id] = true
			cursor_id = parent_id
		if String(_components[component_id].get("kind", "")) == "assembly":
			for descendant_id in _component_order:
				if _is_descendant_of(descendant_id, component_id):
					included[descendant_id] = true
		var node: Node = _component_nodes[component_id]
		if node is Node3D:
			var node_bounds := _subtree_bounds(node)
			if node_bounds.size.length_squared() > 0.000001:
				combined_bounds = node_bounds if not bounds_found else combined_bounds.merge(node_bounds)
				bounds_found = true
	if not bounds_found:
		return false
	_focus_group_visibility.clear()
	for component_id in _component_order:
		var node: Node = _component_nodes[component_id]
		if node is Node3D:
			_focus_group_visibility[component_id] = (node as Node3D).visible
			(node as Node3D).visible = included.has(component_id)
	_active_focus_group_id = group_id
	component_focus_ready.emit(combined_bounds)
	isolation_changed.emit(true)
	tree_data_changed.emit(get_tree_data())
	return true


func restore_focus_group() -> void:
	if _active_focus_group_id.is_empty():
		return
	for component_id in _focus_group_visibility:
		if _component_nodes.has(component_id):
			var node: Node = _component_nodes[component_id]
			if node is Node3D:
				(node as Node3D).visible = bool(_focus_group_visibility[component_id])
	_focus_group_visibility.clear()
	_active_focus_group_id = ""
	isolation_changed.emit(false)
	tree_data_changed.emit(get_tree_data())


func set_exterior_hidden(component_ids: Array, hidden: bool) -> bool:
	if _isolation_active or not _active_focus_group_id.is_empty():
		return false
	_restore_exterior_visibility(false)
	if hidden:
		for raw_id in component_ids:
			var component_id := String(raw_id)
			if not _components.has(component_id) or not _is_top_level_assembly(component_id):
				continue
			var node: Node = _component_nodes[component_id]
			if not node is Node3D:
				continue
			_exterior_visibility[component_id] = (node as Node3D).visible
			(node as Node3D).visible = false
			_hidden_exterior_ids.append(component_id)
	exterior_visibility_changed.emit(_hidden_exterior_ids.duplicate(), hidden)
	tree_data_changed.emit(get_tree_data())
	return true


func _apply_explode_amount(amount: float) -> void:
	_explode_amount = clampf(amount, 0.0, 1.0)
	for component_id in _component_order:
		if not _original_transforms.has(component_id):
			continue
		var node: Node = _component_nodes[component_id]
		if not node is Node3D:
			continue
		var base_transform: Transform3D = _original_transforms[component_id]
		if is_zero_approx(_explode_amount):
			(node as Node3D).global_transform = base_transform
			continue
		var offset := Vector3.ZERO
		var cursor_id := component_id
		while _components.has(cursor_id):
			if _assembly_explode_deltas.has(cursor_id):
				offset += _assembly_explode_deltas[cursor_id]
			var parent_id := String(_components[cursor_id].get("parent_id", ""))
			if parent_id.is_empty():
				break
			cursor_id = parent_id
		var target_transform := base_transform
		target_transform.origin += offset * _explode_amount
		(node as Node3D).global_transform = target_transform
	explode_amount_changed.emit(_explode_amount)


func _prepare_assembly_explode_deltas() -> void:
	_assembly_explode_deltas.clear()
	if not is_instance_valid(_model_root):
		return
	var model_bounds := _model_bounds(_model_root)
	var model_center := model_bounds.get_center()
	var default_distance := maxf(model_bounds.size.length() * 0.12, 0.01)
	for component_id in _component_order:
		if String(_components[component_id].get("kind", "")) != "assembly":
			continue
		var record: Dictionary = _components[component_id]
		var node: Node = _component_nodes[component_id]
		if not node is Node3D:
			continue
		var direction := _subtree_bounds(node).get_center() - model_center
		var custom_explode: Variant = record.get("explode", null)
		var distance := default_distance
		if typeof(custom_explode) == TYPE_DICTIONARY:
			var direction_data: Variant = custom_explode.get("direction", null)
			if typeof(direction_data) == TYPE_ARRAY and direction_data.size() == 3:
				var model_direction := Vector3(float(direction_data[0]), float(direction_data[1]), float(direction_data[2]))
				direction = _model_root.global_transform.basis * model_direction
			if custom_explode.has("distance"):
				distance = float(custom_explode.distance)
		if direction.length_squared() < 0.000001:
			direction = (node as Node3D).global_position - model_center
		if direction.length_squared() < 0.000001:
			direction = Vector3.UP
		_assembly_explode_deltas[component_id] = direction.normalized() * distance


func _get_top_level_assemblies() -> Array:
	var result: Array = []
	for component_id in _component_order:
		if _is_top_level_assembly(component_id):
			result.append({"id": component_id, "name": String(_components[component_id].get("name", component_id))})
	return result


func _is_top_level_assembly(component_id: String) -> bool:
	if not _components.has(component_id) or String(_components[component_id].get("kind", "")) != "assembly":
		return false
	var parent_id := String(_components[component_id].get("parent_id", ""))
	return parent_id.is_empty() or not _components.has(parent_id)


func _restore_exterior_visibility(emit_change: bool = true) -> void:
	for component_id in _exterior_visibility:
		if _component_nodes.has(component_id) and _component_nodes[component_id] is Node3D:
			(_component_nodes[component_id] as Node3D).visible = bool(_exterior_visibility[component_id])
	_exterior_visibility.clear()
	_hidden_exterior_ids.clear()
	if emit_change:
		exterior_visibility_changed.emit([], false)


func _subtree_bounds(root: Node) -> AABB:
	var found := false
	var combined := AABB()
	var pending: Array[Node] = [root]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if current is MeshInstance3D:
			var mesh_instance := current as MeshInstance3D
			if mesh_instance.mesh != null:
				var bounds: AABB = mesh_instance.global_transform * mesh_instance.get_aabb()
				combined = bounds if not found else combined.merge(bounds)
				found = true
		for child in current.get_children():
			pending.append(child)
	return combined if found else AABB((root as Node3D).global_position, Vector3.ZERO)


func isolate_selected_assembly() -> bool:
	if _isolation_active or not _active_focus_group_id.is_empty() or not _components.has(selected_component_id):
		return false
	if String(_components[selected_component_id].get("kind", "")) != "assembly":
		return false
	_isolation_visibility.clear()
	for component_id in _component_order:
		var node: Node = _component_nodes[component_id]
		if node is Node3D:
			_isolation_visibility[component_id] = (node as Node3D).visible
			(node as Node3D).visible = component_id == selected_component_id or _is_descendant_of(component_id, selected_component_id) or _is_descendant_of(selected_component_id, component_id)
	_isolation_active = true
	isolation_changed.emit(true)
	tree_data_changed.emit(get_tree_data())
	return true


func restore_isolation() -> void:
	if not _active_focus_group_id.is_empty():
		restore_focus_group()
	if not _isolation_active:
		return
	for component_id in _isolation_visibility:
		if _component_nodes.has(component_id):
			var node: Node = _component_nodes[component_id]
			if node is Node3D:
				(node as Node3D).visible = bool(_isolation_visibility[component_id])
	_isolation_visibility.clear()
	_isolation_active = false
	isolation_changed.emit(false)
	tree_data_changed.emit(get_tree_data())


func pick_ray(origin: Vector3, direction: Vector3) -> void:
	var ray_direction := direction.normalized()
	var ray_end := origin + ray_direction * 100000.0
	var closest_distance := INF
	var closest_id := ""
	for pickable in _pickables:
		var mesh_instance: MeshInstance3D = pickable.node
		if not is_instance_valid(mesh_instance) or not mesh_instance.is_visible_in_tree() or mesh_instance.mesh == null:
			continue
		var bounds: AABB = mesh_instance.global_transform * mesh_instance.get_aabb()
		var broad_phase_hit: Variant = bounds.intersects_segment(origin, ray_end)
		if broad_phase_hit is Vector3:
			var hit: Variant = _ray_mesh(origin, ray_direction, mesh_instance)
			if hit is Vector3:
				var distance := origin.distance_to(hit)
				if distance < closest_distance:
					closest_distance = distance
					closest_id = String(pickable.id)
	select_component(closest_id)


func _ray_mesh(origin: Vector3, direction: Vector3, mesh_instance: MeshInstance3D) -> Variant:
	var faces: PackedVector3Array = mesh_instance.mesh.get_faces()
	var closest: Variant = null
	var closest_distance := INF
	for index in range(0, faces.size(), 3):
		var a := mesh_instance.global_transform * faces[index]
		var b := mesh_instance.global_transform * faces[index + 1]
		var c := mesh_instance.global_transform * faces[index + 2]
		var hit: Variant = Geometry3D.ray_intersects_triangle(origin, direction, a, b, c)
		if hit is Vector3:
			var distance := origin.distance_to(hit)
			if distance < closest_distance:
				closest = hit
				closest_distance = distance
	return closest


func _snapshot_node(component_id: String) -> Dictionary:
	var result: Dictionary = _components[component_id].duplicate(true)
	result["approved"] = _is_approved_record(result)
	var node: Node = _component_nodes[component_id]
	result["visible"] = (node as Node3D).visible if node is Node3D else true
	result["children"] = []
	for child_id in _children_by_id.get(component_id, []):
		result.children.append(_snapshot_node(child_id))
	var has_own_mesh := node is MeshInstance3D and (node as MeshInstance3D).mesh != null
	if node.get_child_count() == 1 and not has_own_mesh and result.children.size() == 1:
		return result.children[0]
	return result


func _is_approved_record(record: Dictionary) -> bool:
	var description := String(record.get("description", "")).strip_edges().to_lower()
	return not description.is_empty() and description != "pending approval" \
		and not String(record.get("source_url", "")).strip_edges().is_empty() \
		and not String(record.get("approver", "")).strip_edges().is_empty() \
		and not String(record.get("approval_date", "")).strip_edges().is_empty()


func _is_descendant_of(component_id: String, ancestor_id: String) -> bool:
	var cursor_id := component_id
	while _components.has(cursor_id):
		var parent_id := String(_components[cursor_id].get("parent_id", ""))
		if parent_id == ancestor_id:
			return true
		if parent_id.is_empty():
			return false
		cursor_id = parent_id
	return false


func _apply_highlight(component_id: String) -> void:
	var selected_node: Node = _component_nodes[component_id]
	var pending: Array[Node] = [selected_node]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if current is MeshInstance3D:
			var mesh_instance := current as MeshInstance3D
			var instance_id := mesh_instance.get_instance_id()
			_highlighted_meshes[instance_id] = {"node": mesh_instance, "overlay": mesh_instance.material_overlay}
			mesh_instance.material_overlay = _highlight_material
		for child in current.get_children():
			pending.append(child)


func _restore_highlight() -> void:
	for saved in _highlighted_meshes.values():
		var mesh_instance: MeshInstance3D = saved.node
		if is_instance_valid(mesh_instance):
			mesh_instance.material_overlay = saved.overlay
	_highlighted_meshes.clear()


func _model_bounds(root: Node3D) -> AABB:
	var found := false
	var combined := AABB()
	var pending: Array[Node] = [root]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if current is MeshInstance3D:
			var mesh_instance := current as MeshInstance3D
			if mesh_instance.mesh != null:
				var bounds: AABB = mesh_instance.global_transform * mesh_instance.get_aabb()
				combined = bounds if not found else combined.merge(bounds)
				found = true
		for child in current.get_children():
			pending.append(child)
	return combined if found else AABB()


