class_name PackageSmokeTest
extends RefCounted

const LoaderScript = preload("res://core/content_package_loader.gd")


static func parse_arguments(args: PackedStringArray) -> Dictionary:
	var flag_index := args.find("--smoke-test")
	if flag_index == -1:
		return {"requested": false, "valid": true, "folder": "", "error": ""}
	if flag_index != 0 or args.size() != 2 or args[1].strip_edges().is_empty():
		return {
			"requested": true,
			"valid": false,
			"folder": "",
			"error": "Usage: --smoke-test <package-folder>"
		}
	return {"requested": true, "valid": true, "folder": args[1], "error": ""}


static func load_package(folder: String) -> Dictionary:
	var loaded: Dictionary = LoaderScript.new().load_package(folder)
	if not loaded.get("ok", false):
		return {"ok": false, "errors": loaded.get("errors", ["Package load failed."])}
	var model: Node3D = loaded.model
	var triangle_count := _count_triangles(model)
	var result := {
		"ok": true,
		"package_name": String(loaded.manifest.get("name", "")),
		"component_count": loaded.components.size(),
		"triangle_count": triangle_count
	}
	model.free()
	return result


static func _count_triangles(root: Node) -> int:
	var total := 0
	var pending: Array[Node] = [root]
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
