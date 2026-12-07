extends GutTest

const ManagerScript = preload("res://viewer/component_manager.gd")
const ExportScript = preload("res://core/curation_export.gd")
const ViewerScript = preload("res://viewer/viewer_controller.gd")
const ViewerScene = preload("res://scenes/viewer.tscn")

var _host: Node3D
var _manager: ComponentManager
var _nodes: Dictionary


func before_each() -> void:
	_host = Node3D.new()
	add_child_autofree(_host)
	var slot := Node3D.new()
	slot.name = "ModelSlot"
	_host.add_child(slot)
	_manager = ManagerScript.new()
	_host.add_child(_manager)
	var model := Node3D.new()
	model.name = "Vehicle"
	var assembly := Node3D.new()
	assembly.name = "EngineAssembly"
	model.add_child(assembly)
	var mesh_one := _mesh("MeshOne")
	var mesh_two := _mesh("MeshTwo")
	assembly.add_child(mesh_one)
	assembly.add_child(mesh_two)
	var wheel := _mesh("Wheel")
	model.add_child(wheel)
	var hidden_part := _mesh("HiddenPart")
	model.add_child(hidden_part)
	var helper_mesh := _mesh("HelperMesh")
	model.add_child(helper_mesh)
	_manager.accept_package(model, [
		{"id": "assembly", "name": "EngineAssembly", "node_path": "EngineAssembly", "kind": "assembly"},
		{"id": "mesh-one", "name": "MeshOne", "node_path": "EngineAssembly/MeshOne", "parent_id": "assembly", "kind": "part"},
		{"id": "mesh-two", "name": "MeshTwo", "node_path": "EngineAssembly/MeshTwo", "parent_id": "assembly", "kind": "part"},
		{"id": "wheel", "name": "Wheel", "node_path": "Wheel", "kind": "part"},
		{"id": "hidden", "name": "HiddenPart", "node_path": "HiddenPart", "kind": "part"},
		{"id": "helper-mesh", "name": "HelperMesh", "node_path": "HelperMesh", "kind": "helper"}
	], "")
	_nodes = {
		"assembly": assembly,
		"mesh-one": mesh_one,
		"mesh-two": mesh_two,
		"wheel": wheel,
		"hidden": hidden_part,
		"helper-mesh": helper_mesh
	}
	hidden_part.visible = false
	mesh_two.visible = false


func test_visible_export_writes_only_effectively_visible_mesh_ids_and_names() -> void:
	var entries := _manager.visible_mesh_components()
	var path := ProjectSettings.globalize_path("user://curation-visible-test.txt")
	var result: Dictionary = ExportScript.new().write_entries(path, entries)
	assert_true(result.ok, String(result.error))
	assert_eq(_read_text(path), "mesh-one\tMeshOne\nwheel\tWheel\nhelper-mesh\tHelperMesh\n")
	DirAccess.remove_absolute(path)
	(_nodes.assembly as Node3D).visible = false
	assert_eq(_manager.visible_mesh_components(), [{"component_id": "wheel", "node_name": "Wheel"}, {"component_id": "helper-mesh", "node_name": "HelperMesh"}])


func test_selected_export_writes_only_current_selected_mesh_id_and_name() -> void:
	_manager.select_component("mesh-two")
	var entries := _manager.selected_mesh_component()
	var path := ProjectSettings.globalize_path("user://curation-selected-test.txt")
	var result: Dictionary = ExportScript.new().write_entries(path, entries)
	assert_true(result.ok, String(result.error))
	assert_eq(_read_text(path), "mesh-two\tMeshTwo\n")
	DirAccess.remove_absolute(path)


func test_helper_mode_is_off_unless_setting_or_flag_enables_it() -> void:
	assert_false(ViewerScript.helper_mode_enabled(false, PackedStringArray()))
	assert_true(ViewerScript.helper_mode_enabled(true, PackedStringArray()))
	assert_true(ViewerScript.helper_mode_enabled(false, PackedStringArray(["--curation-helper"])))
	assert_false(ViewerScript.helper_mode_enabled(false, PackedStringArray(["--other-option"])))
	var prior_value: Variant = ProjectSettings.get_setting("vehicle_twin/curation_helper_mode", false)
	ProjectSettings.set_setting("vehicle_twin/curation_helper_mode", false)
	var viewer_off: Node = ViewerScene.instantiate()
	add_child_autofree(viewer_off)
	assert_false(viewer_off.get_node("Overlay/CurationHelperPanel").visible)
	var save_dialog: FileDialog = viewer_off.get_node("CurationExportDialog")
	assert_eq(save_dialog.file_mode, FileDialog.FILE_MODE_SAVE_FILE)
	assert_eq(save_dialog.access, FileDialog.ACCESS_FILESYSTEM)
	viewer_off.queue_free()
	ProjectSettings.set_setting("vehicle_twin/curation_helper_mode", true)
	var viewer_on: Node = ViewerScene.instantiate()
	add_child_autofree(viewer_on)
	assert_true(viewer_on.get_node("Overlay/CurationHelperPanel").visible)
	viewer_on.queue_free()
	ProjectSettings.set_setting("vehicle_twin/curation_helper_mode", prior_value)


func _mesh(node_name: String) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.name = node_name
	mesh.mesh = BoxMesh.new()
	return mesh


func _read_text(path: String) -> String:
	var file := FileAccess.open(path, FileAccess.READ)
	return file.get_as_text() if file != null else ""
