extends SceneTree

const LoaderScript = preload("res://core/content_package_loader.gd")

const TERMS := [
	"engine", "motor", "piston", "cylinder", "valve", "intake", "exhaust",
	"manifold", "radiator", "battery", "alternator", "belt", "pulley", "hose",
	"fan", "filter", "coil", "spark", "throttle", "cover", "bay"
]


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var package_folder := "content/open-car"
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		package_folder = args[0]
	if not package_folder.is_absolute_path():
		package_folder = ProjectSettings.globalize_path("res://" + package_folder.trim_prefix("./"))
	var result: Dictionary = LoaderScript.new().load_package(package_folder)
	if not result.ok:
		push_error("Could not list candidates: " + "\n".join(result.errors))
		quit(1)
		return
	var entries_by_path: Dictionary = {}
	for entry in result.components:
		entries_by_path[String(entry.node_path)] = entry
	print("Engine candidate search terms: " + ", ".join(TERMS))
	print("component_id\tnode_name\tnode_path\tkind\thas_mesh\ttriangle_count\tparent")
	var candidates := 0
	var pending: Array[Node] = []
	for child in result.model.get_children():
		pending.append(child)
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		var node_path := _node_path(node)
		var entry: Dictionary = entries_by_path.get(node_path, {})
		if _matches(String(node.name)):
			var parent_name := String(node.get_parent().name) if node.get_parent() != null else ""
			var has_mesh := node is MeshInstance3D and (node as MeshInstance3D).mesh != null
			print("%s\t%s\t%s\t%s\t%s\t%d\t%s" % [
				String(entry.get("id", "")), String(node.name), node_path,
				String(entry.get("kind", "")), str(has_mesh).to_lower(), _own_triangle_count(node), parent_name
			])
			candidates += 1
		for child in node.get_children():
			pending.append(child)
	result.model.free()
	print("CANDIDATE_COUNT: %d" % candidates)
	quit(0)


func _matches(node_name: String) -> bool:
	var lowered := node_name.to_lower()
	for term in TERMS:
		if lowered.contains(term):
			return true
	return false


func _node_path(node: Node) -> String:
	var names: Array[String] = []
	var cursor := node
	while cursor != null and cursor.get_parent() != null:
		names.push_front(String(cursor.name))
		cursor = cursor.get_parent()
	return "/".join(names)


func _own_triangle_count(node: Node) -> int:
	if not node is MeshInstance3D or (node as MeshInstance3D).mesh == null:
		return 0
	var total := 0
	var mesh := (node as MeshInstance3D).mesh
	for surface in mesh.get_surface_count():
		if mesh.surface_get_primitive_type(surface) != Mesh.PRIMITIVE_TRIANGLES:
			continue
		var arrays := mesh.surface_get_arrays(surface)
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		total += indices.size() / 3 if not indices.is_empty() else vertices.size() / 3
	return total
