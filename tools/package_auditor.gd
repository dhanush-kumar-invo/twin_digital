class_name ContentPackageAuditor
extends RefCounted

const ValidatorScript = preload("res://core/content_package_validator.gd")


func audit_package(folder_path: String) -> Dictionary:
	var absolute_folder := _absolute_folder(folder_path)
	var validation: Dictionary = ValidatorScript.new().validate_package_folder(absolute_folder)
	var hard_errors: Array[String] = []
	hard_errors.append_array(validation.errors)
	var missing_model_nodes: Array[String] = []
	var entries_without_nodes: Array[String] = []
	var duplicate_ids: Array[String] = []
	var missing_images: Array[String] = []
	var missing_approvers: Array[String] = []
	var pending_descriptions: Array[String] = []
	var triangle_counts: Array[Dictionary] = []
	var total_triangles := 0
	var model_paths: Array[String] = []
	var model_nodes: Dictionary = {}
	var model_path := absolute_folder.path_join("model.glb")
	var model_root: Node3D = null

	if FileAccess.file_exists(model_path):
		var gltf_document := GLTFDocument.new()
		var gltf_state := GLTFState.new()
		var import_error := gltf_document.append_from_file(model_path, gltf_state)
		if import_error != OK:
			hard_errors.append("model.glb: Godot could not read this GLB (error %d)." % import_error)
		else:
			model_root = gltf_document.generate_scene(gltf_state)
			if model_root == null:
				hard_errors.append("model.glb: Godot parsed the file but could not build a scene.")
			else:
				for source_root in model_root.get_children():
					if source_root is Node3D:
						_collect_model_nodes(source_root, String(source_root.name), model_paths, model_nodes)
				total_triangles = _count_triangles(model_root)

	var manifest_read := _read_json(absolute_folder.path_join("package.json"))
	var components_read := _read_json(absolute_folder.path_join("components.json"))
	var manifest: Variant = manifest_read.value if manifest_read.ok else {}
	var components_data: Variant = components_read.value if components_read.ok else {}
	var components: Array = []
	if typeof(components_data) == TYPE_DICTIONARY and typeof(components_data.get("components")) == TYPE_ARRAY:
		components = components_data.components

	if typeof(manifest) != TYPE_DICTIONARY or not _has_approver(manifest):
		missing_approvers.append("package.json")
	if typeof(components_data) == TYPE_DICTIONARY:
		var seen_ids: Dictionary = {}
		var seen_paths: Dictionary = {}
		for index in components.size():
			var entry: Variant = components[index]
			var label := "components.json.components[%d]" % index
			if typeof(entry) != TYPE_DICTIONARY:
				continue
			var component_name := String(entry.get("name", "entry %d" % index))
			var component_id := String(entry.get("id", ""))
			var node_path := String(entry.get("node_path", ""))
			if component_id.is_empty():
				component_id = "entry %d" % index
			elif seen_ids.has(component_id):
				duplicate_ids.append("%s (components %d and %d)" % [component_id, seen_ids[component_id], index])
			else:
				seen_ids[component_id] = index
			if not node_path.is_empty() and seen_paths.has(node_path):
				hard_errors.append("components.json: node_path '%s' is mapped more than once." % node_path)
			else:
				seen_paths[node_path] = index
			if node_path.is_empty() or not model_nodes.has(node_path):
				entries_without_nodes.append("%s [%s]" % [component_name, node_path if not node_path.is_empty() else "missing node_path"])
			else:
				var component_node: Node = model_nodes[node_path]
				triangle_counts.append({
					"id": component_id,
					"name": component_name,
					"node_path": node_path,
					"subtree_triangles": _count_triangles(component_node)
				})
			if not _has_approver(entry):
				missing_approvers.append("%s [%s]" % [label, component_id])
			var description := String(entry.get("description", "")).strip_edges().to_lower()
			if description == "pending approval":
				pending_descriptions.append("%s [%s]" % [component_name, component_id])
			var image_path := String(entry.get("reference_image", ""))
			if not image_path.is_empty() and not FileAccess.file_exists(absolute_folder.path_join(image_path)):
				missing_images.append("%s [%s]" % [image_path, component_id])
		for model_node_path in model_paths:
			if not seen_paths.has(model_node_path):
				missing_model_nodes.append(model_node_path)

	if not duplicate_ids.is_empty():
		hard_errors.append_array(ValidatorScript.new().validate_components_data(components_data).errors.filter(func(error: String) -> bool: return error.contains("duplicate id")))
	if model_root != null:
		model_root.free()

	var warnings: Array[String] = []
	for approver in missing_approvers:
		warnings.append("Missing or empty approver: %s" % approver)
	for description in pending_descriptions:
		warnings.append("Description pending approval: %s" % description)
	for model_node_path in missing_model_nodes:
		hard_errors.append("Model node has no component data entry: '%s'." % model_node_path)
	for entry in entries_without_nodes:
		hard_errors.append("Component data entry does not resolve to a model node: %s." % entry)
	for image in missing_images:
		hard_errors.append("Referenced image is missing: %s." % image)

	return {
		"ok": hard_errors.is_empty(),
		"package_folder": absolute_folder,
		"missing_model_nodes": missing_model_nodes,
		"entries_without_nodes": entries_without_nodes,
		"duplicate_ids": duplicate_ids,
		"missing_images": missing_images,
		"missing_approvers": missing_approvers,
		"pending_descriptions": pending_descriptions,
		"triangle_counts": triangle_counts,
		"total_triangles": total_triangles,
		"hard_errors": hard_errors,
		"warnings": warnings
	}


func collect_model_node_info(model_path: String) -> Array[Dictionary]:
	var gltf_document := GLTFDocument.new()
	var gltf_state := GLTFState.new()
	if gltf_document.append_from_file(model_path, gltf_state) != OK:
		return []
	var root := gltf_document.generate_scene(gltf_state)
	if root == null:
		return []
	var paths: Array[String] = []
	var nodes: Dictionary = {}
	for source_root in root.get_children():
		if source_root is Node3D:
			_collect_model_nodes(source_root, String(source_root.name), paths, nodes)
	var result: Array[Dictionary] = []
	for node_path in paths:
		var node: Node = nodes[node_path]
		result.append({"node_path": node_path, "name": String(node.name), "kind": ValidatorScript.classify_component_node(node)})
	root.free()
	return result


func format_report(report: Dictionary) -> String:
	var lines: Array[String] = [
		"Package audit: %s" % String(report.package_folder).get_file(),
		"Result: %s" % ("PASS" if report.ok else "FAIL"),
		"Total triangles: %d" % int(report.total_triangles),
		"Model nodes without data entry: %d" % report.missing_model_nodes.size()
	]
	for item in report.missing_model_nodes:
		lines.append("  - %s" % item)
	lines.append("Data entries without model node: %d" % report.entries_without_nodes.size())
	for item in report.entries_without_nodes:
		lines.append("  - %s" % item)
	lines.append("Duplicate IDs: %d" % report.duplicate_ids.size())
	for item in report.duplicate_ids:
		lines.append("  - %s" % item)
	lines.append("Missing images: %d" % report.missing_images.size())
	for item in report.missing_images:
		lines.append("  - %s" % item)
	lines.append("Missing approver fields (warning): %d" % report.missing_approvers.size())
	for item in report.missing_approvers:
		lines.append("  - %s" % item)
	lines.append("Descriptions pending approval (warning): %d" % report.pending_descriptions.size())
	for item in report.pending_descriptions:
		lines.append("  - %s" % item)
	lines.append("Triangles per component node subtree:")
	for component in report.triangle_counts:
		lines.append("  - %s [%s] (%s): %d" % [component.name, component.id, component.node_path, component.subtree_triangles])
	for error in report.hard_errors:
		lines.append("ERROR: %s" % error)
	return "\n".join(lines)


static func exit_code_for_report(report: Dictionary) -> int:
	return 0 if bool(report.get("ok", false)) else 1


func _collect_model_nodes(node: Node, path: String, paths: Array[String], nodes: Dictionary) -> void:
	paths.append(path)
	nodes[path] = node
	for child in node.get_children():
		if child is Node3D:
			_collect_model_nodes(child, path.path_join(String(child.name)), paths, nodes)


func _count_triangles(node: Node) -> int:
	var total := 0
	var pending: Array[Node] = [node]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if current is MeshInstance3D and (current as MeshInstance3D).mesh != null:
			var mesh := (current as MeshInstance3D).mesh
			for surface in mesh.get_surface_count():
				if mesh.surface_get_primitive_type(surface) != Mesh.PRIMITIVE_TRIANGLES:
					continue
				var arrays := mesh.surface_get_arrays(surface)
				var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
				var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				total += indices.size() / 3 if not indices.is_empty() else vertices.size() / 3
		for child in current.get_children():
			pending.append(child)
	return total


func _read_json(file_path: String) -> Dictionary:
	if not FileAccess.file_exists(file_path):
		return {"ok": false, "value": null}
	var file := FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		return {"ok": false, "value": null}
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK:
		return {"ok": false, "value": null}
	return {"ok": true, "value": parser.data}


func _has_approver(data: Dictionary) -> bool:
	return data.has("approver") and typeof(data.approver) == TYPE_STRING and not String(data.approver).strip_edges().is_empty()


func _absolute_folder(folder_path: String) -> String:
	if folder_path.begins_with("res://") or folder_path.begins_with("user://"):
		return ProjectSettings.globalize_path(folder_path)
	if not folder_path.is_absolute_path():
		return ProjectSettings.globalize_path("res://" + folder_path.trim_prefix("./"))
	return folder_path
