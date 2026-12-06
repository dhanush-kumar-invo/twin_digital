class_name ContentPackageLoader
extends RefCounted

const ValidatorScript = preload("res://core/content_package_validator.gd")


func load_package(folder_path: String) -> Dictionary:
	var validation: Dictionary = ValidatorScript.new().validate_package_folder(folder_path)
	if not validation.valid:
		return {"ok": false, "errors": validation.errors}

	var gltf_document := GLTFDocument.new()
	var gltf_state := GLTFState.new()
	var import_error := gltf_document.append_from_file(validation.model_path, gltf_state)
	if import_error != OK:
		return {
			"ok": false,
			"errors": ["model.glb: Godot could not read this GLB (error %d)." % import_error]
		}
	var model_root := gltf_document.generate_scene(gltf_state)
	if model_root == null:
		return {"ok": false, "errors": ["model.glb: Godot parsed the file but could not build a scene."]}
	var mapping_errors: Array[String] = []
	for index in validation.components.size():
		var component: Dictionary = validation.components[index]
		var node_path := NodePath(component.node_path)
		if not model_root.has_node(node_path):
			mapping_errors.append("components.json.components[%d].node_path: '%s' does not exist in model.glb." % [index, component.node_path])
	if not validation.components.is_empty():
		var mapped_paths: Dictionary = {}
		for index in validation.components.size():
			var component: Dictionary = validation.components[index]
			if mapped_paths.has(component.node_path):
				mapping_errors.append("components.json.components[%d].node_path: duplicate node path '%s'." % [index, component.node_path])
			mapped_paths[component.node_path] = true
		var model_paths: Array[String] = []
		for source_root in model_root.get_children():
			if source_root is Node3D:
				_collect_model_paths(source_root, NodePath(String(source_root.name)), model_paths)
		for model_path in model_paths:
			if not mapped_paths.has(model_path):
				mapping_errors.append("components.json: model node '%s' has no component entry." % model_path)
		for mapped_path in mapped_paths.keys():
			if not model_paths.has(String(mapped_path)):
				mapping_errors.append("components.json: component node path '%s' does not resolve to a model node." % mapped_path)
	var structure_validation: Dictionary = ValidatorScript.new().validate_component_structure(model_root, validation.components)
	mapping_errors.append_array(structure_validation.errors)
	if not mapping_errors.is_empty():
		model_root.free()
		return {"ok": false, "errors": mapping_errors}

	return {
		"ok": true,
		"errors": [],
		"manifest": validation.manifest,
		"components": validation.components,
		"folder": folder_path,
		"model": model_root
	}


func _collect_model_paths(node: Node, path: NodePath, result: Array[String]) -> void:
	result.append(String(path))
	for child in node.get_children():
		if child is Node3D:
			_collect_model_paths(child, NodePath(String(path).path_join(child.name)), result)
