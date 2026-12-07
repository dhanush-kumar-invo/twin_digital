extends SceneTree

const ValidatorScript = preload("res://core/content_package_validator.gd")


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		push_error("Usage: godot --headless --path . --script res://tools/reclassify_components.gd -- <package-folder>")
		quit(2)
		return
	var folder := args[0]
	if not folder.is_absolute_path():
		folder = ProjectSettings.globalize_path(folder)
	var components_path := folder.path_join("components.json")
	var file := FileAccess.open(components_path, FileAccess.READ)
	if file == null:
		push_error("Could not read %s" % components_path)
		quit(2)
		return
	var data: Variant = JSON.parse_string(file.get_as_text())
	if typeof(data) != TYPE_DICTIONARY or typeof(data.get("components")) != TYPE_ARRAY:
		push_error("components.json must contain a components array.")
		quit(2)
	var gltf := GLTFDocument.new()
	var state := GLTFState.new()
	var import_error := gltf.append_from_file(folder.path_join("model.glb"), state)
	if import_error != OK:
		push_error("Could not parse model.glb (error %d)." % import_error)
		quit(2)
	var model := gltf.generate_scene(state)
	if model == null:
		push_error("Could not generate a scene from model.glb.")
		quit(2)
	var counts := {"assembly": 0, "part": 0, "helper": 0}
	for entry in data.components:
		var node := model.get_node_or_null(NodePath(String(entry.get("node_path", ""))))
		if node == null:
			push_error("No model node at path '%s'." % entry.get("node_path", ""))
			model.free()
			quit(2)
		entry.kind = ValidatorScript.classify_component_node(node)
		entry["approver"] = ""
		counts[entry.kind] += 1
	var output := FileAccess.open(components_path, FileAccess.WRITE)
	if output == null:
		push_error("Could not write %s" % components_path)
		model.free()
		quit(2)
	output.store_string(JSON.stringify(data, "\t") + "\n")
	output.close()
	model.free()
	print("Reclassified %d entries: %d assemblies, %d parts, %d helpers." % [data.components.size(), counts.assembly, counts.part, counts.helper])
	quit(0)
