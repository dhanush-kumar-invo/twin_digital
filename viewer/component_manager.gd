class_name ComponentManager
extends Node

signal tree_data_changed(tree_data: Array)
signal selection_changed(component_id: String)
signal isolation_changed(active: bool)
signal model_bounds_ready(bounds: AABB)

@onready var _model_slot: Node3D = get_node("../ModelSlot")

var selected_component_id := ""
var _model_root: Node3D
var _components: Dictionary = {}
var _component_nodes: Dictionary = {}
var _component_order: Array[String] = []
var _children_by_id: Dictionary = {}
var _original_visibility: Dictionary = {}
var _isolation_visibility: Dictionary = {}
var _isolation_active := false
var _highlighted_meshes: Dictionary = {}
var _highlight_material: StandardMaterial3D
var _pickables: Array[Dictionary] = []


func _ready() -> void:
	_highlight_material = StandardMaterial3D.new()
	_highlight_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_highlight_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_highlight_material.albedo_color = Color(1.0, 0.62, 0.08, 0.42)
	_highlight_material.emission_enabled = true
	_highlight_material.emission = Color(1.0, 0.4, 0.02)


func accept_package(model_root: Node3D, component_records: Array) -> void:
	if model_root == null:
		return
	clear_selection()
	restore_isolation()
	if is_instance_valid(_model_root):
		if _model_root.get_parent() != null:
			_model_root.get_parent().remove_child(_model_root)
		_model_root.free()
	_model_root = model_root
	_model_slot.add_child(_model_root)
	_components.clear()
	_component_nodes.clear()
	_component_order.clear()
	_children_by_id.clear()
	_original_visibility.clear()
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

	tree_data_changed.emit(get_tree_data())
	model_bounds_ready.emit(_model_bounds(_model_root))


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


func clear_selection() -> void:
	if selected_component_id.is_empty():
		return
	_restore_highlight()
	selected_component_id = ""
	selection_changed.emit("")


func set_component_visibility(component_id: String, visible: bool) -> bool:
	if _isolation_active or not _components.has(component_id):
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
	if _isolation_active:
		restore_isolation()
	for component_id in _component_order:
		var node: Node = _component_nodes[component_id]
		if node is Node3D:
			(node as Node3D).visible = true
	tree_data_changed.emit(get_tree_data())


func reset_visual_state() -> void:
	if _isolation_active:
		restore_isolation()
	for component_id in _component_order:
		var node: Node = _component_nodes[component_id]
		if node is Node3D:
			(node as Node3D).visible = bool(_original_visibility.get(component_id, true))
	clear_selection()
	tree_data_changed.emit(get_tree_data())


func isolate_selected_assembly() -> bool:
	if _isolation_active or not _components.has(selected_component_id):
		return false
	if String(_components[selected_component_id].get("kind", "")) != "assembly":
		return false
	_isolation_visibility.clear()
	for component_id in _component_order:
		var node: Node = _component_nodes[component_id]
		if node is Node3D:
			_isolation_visibility[component_id] = (node as Node3D).visible
			(node as Node3D).visible = component_id == selected_component_id or _is_descendant_of(component_id, selected_component_id)
	_isolation_active = true
	isolation_changed.emit(true)
	tree_data_changed.emit(get_tree_data())
	return true


func restore_isolation() -> void:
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
	var node: Node = _component_nodes[component_id]
	result["visible"] = (node as Node3D).visible if node is Node3D else true
	result["children"] = []
	for child_id in _children_by_id.get(component_id, []):
		result.children.append(_snapshot_node(child_id))
	return result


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


