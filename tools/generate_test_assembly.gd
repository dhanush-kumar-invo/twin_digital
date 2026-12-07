extends SceneTree

const AuditorScript = preload("res://tools/package_auditor.gd")

const PACKAGE_PATH := "res://content/test-assembly"
const LICENSE_TEXT := """CC0 1.0 Universal
==================

The model.glb file in this directory is an original primitive scene generated
by tools/generate_test_assembly.gd and is dedicated to the public domain under
CC0 1.0 Universal by its creator. To the extent that waiver is not effective,
the work is offered under the CC0 1.0 Universal Public License fallback.

Canonical license text: https://creativecommons.org/publicdomain/zero/1.0/legalcode
"""


func _initialize() -> void:
	call_deferred("_generate")


func _generate() -> void:
	var package_folder := ProjectSettings.globalize_path(PACKAGE_PATH)
	var directory_error := DirAccess.make_dir_recursive_absolute(package_folder)
	if directory_error != OK:
		_fail("Could not create test package directory (error %d)." % directory_error)
		return
	var model_root := _build_model()
	root.add_child(model_root)
	var gltf_document := GLTFDocument.new()
	var gltf_state := GLTFState.new()
	var model_path := package_folder.path_join("model.glb")
	var append_error: Error = gltf_document.append_from_scene(model_root, gltf_state)
	if append_error != OK:
		_fail("GLTFDocument.append_from_scene failed (error %d)." % append_error)
		model_root.free()
		return
	var write_error: Error = gltf_document.write_to_filesystem(gltf_state, model_path)
	if write_error != OK:
		_fail("GLTFDocument.write_to_filesystem failed (error %d)." % write_error)
		model_root.free()
		return
	model_root.free()
	var node_info: Array[Dictionary] = AuditorScript.new().collect_model_node_info(model_path)
	if node_info.is_empty():
		_fail("The generated GLB did not contain readable model nodes.")
		return
	var components := _build_components(node_info)
	var lessons := _build_lessons(components)
	if not _write_json(package_folder.path_join("components.json"), {"schema_version": 1, "components": components}):
		return
	if not _write_json(package_folder.path_join("package.json"), {
		"name": "Original Primitive Test Assembly",
		"version": "1.0.0",
		"source": "tools/generate_test_assembly.gd; original primitive scene authored in this repository",
		"licence": "CC0-1.0",
		"approver": ""
	}):
		return
	if not _write_json(package_folder.path_join("lessons.json"), {"schema_version": 1, "lessons": lessons}):
		return
	var license_file := FileAccess.open(package_folder.path_join("LICENSE.txt"), FileAccess.WRITE)
	if license_file == null:
		_fail("Could not write LICENSE.txt (error %d)." % FileAccess.get_open_error())
		return
	license_file.store_string(LICENSE_TEXT)
	print("Generated package: %s" % PACKAGE_PATH)
	print("Model format: GLB via confirmed GLTFDocument scene export")
	print("Mapped model nodes: %d" % components.size())
	print("Lessons: %d" % lessons.size())
	print("Assemblies: %d" % _count_kind(components, "assembly"))
	print("Parts: %d" % _count_kind(components, "part"))
	print("All component descriptions: pending approval")
	quit(0)


func _build_model() -> Node3D:
	var vehicle := Node3D.new()
	vehicle.name = "Test Assembly"
	var alpha := _add_assembly(vehicle, "Assembly Alpha", Vector3(-2.0, 0.0, 0.0))
	_add_primitive(alpha, "Component Alpha 1", BoxMesh.new(), Vector3(-0.5, 0.0, 0.0))
	_add_primitive(alpha, "Component Alpha 2", SphereMesh.new(), Vector3(0.5, 0.0, 0.0))
	var beta := _add_assembly(vehicle, "Assembly Beta", Vector3.ZERO)
	_add_primitive(beta, "Component Beta 1", CylinderMesh.new(), Vector3(-0.5, 0.0, 0.0))
	_add_primitive(beta, "Component Beta 2", BoxMesh.new(), Vector3(0.5, 0.0, 0.0))
	var gamma := _add_assembly(vehicle, "Assembly Gamma", Vector3(2.0, 0.0, 0.0))
	_add_primitive(gamma, "Component Gamma 1", CapsuleMesh.new(), Vector3(-0.5, 0.0, 0.0))
	_add_primitive(gamma, "Component Gamma 2", SphereMesh.new(), Vector3(0.5, 0.0, 0.0))
	return vehicle


func _add_assembly(parent: Node3D, node_name: String, position: Vector3) -> Node3D:
	var assembly := Node3D.new()
	assembly.name = node_name
	assembly.position = position
	parent.add_child(assembly)
	return assembly


func _add_primitive(parent: Node3D, node_name: String, mesh: PrimitiveMesh, position: Vector3) -> void:
	var part := MeshInstance3D.new()
	part.name = node_name
	part.mesh = mesh
	part.position = position
	parent.add_child(part)


func _build_components(node_info: Array[Dictionary]) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	var id_by_path: Dictionary = {}
	var used_ids: Dictionary = {}
	for node in node_info:
		var node_path := String(node.node_path)
		var base_id := "cmp-" + _slug(node_path)
		var component_id := base_id
		var suffix := 2
		while used_ids.has(component_id):
			component_id = "%s-%d" % [base_id, suffix]
			suffix += 1
		used_ids[component_id] = true
		var entry: Dictionary = {
			"id": component_id,
			"name": String(node.name),
			"node_path": node_path,
			"kind": String(node.kind),
			"description": "pending approval",
			"approver": ""
		}
		var parent_path := node_path.get_base_dir()
		if node_path.contains("/") and id_by_path.has(parent_path):
			entry["parent_id"] = id_by_path[parent_path]
		entries.append(entry)
		id_by_path[node_path] = component_id
	return entries


func _build_lessons(components: Array[Dictionary]) -> Array[Dictionary]:
	var assemblies: Array[Dictionary] = []
	for component in components:
		if String(component.kind) == "assembly":
			assemblies.append(component)
	var lessons: Array[Dictionary] = []
	for index in assemblies.size():
		var assembly: Dictionary = assemblies[index]
		var steps: Array[Dictionary] = [{"component_id": String(assembly.id)}]
		for component in components:
			if String(component.get("parent_id", "")) == String(assembly.id):
				steps.append({"component_id": String(component.id)})
		var lesson: Dictionary = {
			"id": "lesson-%s" % assembly.id,
			"title": "Locate: %s" % String(assembly.name),
			"steps": steps
		}
		if index + 1 < assemblies.size():
			lesson["next_lesson_id"] = "lesson-%s" % String(assemblies[index + 1].id)
		lessons.append(lesson)
	return lessons


func _write_json(path: String, value: Dictionary) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		_fail("Could not write %s (error %d)." % [path.get_file(), FileAccess.get_open_error()])
		return false
	file.store_string(JSON.stringify(value, "\t") + "\n")
	return true


func _count_kind(components: Array[Dictionary], kind: String) -> int:
	var count := 0
	for component in components:
		if String(component.kind) == kind:
			count += 1
	return count


func _slug(value: String) -> String:
	var regex := RegEx.new()
	regex.compile("[^a-z0-9]+")
	return regex.sub(value.to_lower(), "-", true).trim_prefix("-").trim_suffix("-")


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
