extends GutTest


func test_selecting_valid_package_displays_model_and_name() -> void:
	var viewer: Node3D = (load("res://scenes/viewer.tscn") as PackedScene).instantiate()
	add_child_autofree(viewer)
	var folder := ProjectSettings.globalize_path("res://content/demo-car")
	viewer._on_package_folder_selected(folder)

	var model_slot: Node3D = viewer.get_node("ModelSlot")
	var status: Label = viewer.get_node("Overlay/PackageStatus")
	assert_eq(model_slot.get_child_count(), 1)
	assert_string_contains(status.text, "Loaded: Generic Demo Car (version 1.0.0)")
	assert_eq(viewer.get_node("Overlay/ComponentInfoPanel")._package_status.text, "CONTENT STATUS: DEMO")


func test_malformed_package_shows_local_error() -> void:
	var viewer: Node3D = (load("res://scenes/viewer.tscn") as PackedScene).instantiate()
	add_child_autofree(viewer)
	var folder := ProjectSettings.globalize_path("res://tests/fixtures/malformed-package")
	viewer._on_package_folder_selected(folder)

	assert_push_error("Package could not be loaded")
	var status: Label = viewer.get_node("Overlay/PackageStatus")
	assert_string_contains(status.text, "package.json: invalid JSON")


func test_failed_package_load_keeps_previously_loaded_model() -> void:
	var viewer: Node3D = (load("res://scenes/viewer.tscn") as PackedScene).instantiate()
	add_child_autofree(viewer)
	var valid_folder := ProjectSettings.globalize_path("res://content/demo-car")
	viewer._on_package_folder_selected(valid_folder)
	var model_slot: Node3D = viewer.get_node("ModelSlot")
	assert_eq(model_slot.get_child_count(), 1)
	var previous_model_id := model_slot.get_child(0).get_instance_id()

	var malformed_folder := ProjectSettings.globalize_path("res://tests/fixtures/malformed-package")
	viewer._on_package_folder_selected(malformed_folder)

	assert_push_error("Package could not be loaded")
	assert_eq(model_slot.get_child_count(), 1)
	assert_eq(model_slot.get_child(0).get_instance_id(), previous_model_id)


func test_open_car_package_loads_with_complete_component_mapping() -> void:
	var folder := ProjectSettings.globalize_path("res://content/open-car")
	var result: Dictionary = load("res://core/content_package_loader.gd").new().load_package(folder)
	assert_true(result.ok, "\n".join(result.errors))
	if result.ok:
		assert_eq(result.manifest.name, "1990 Mazda Miata NA")
		assert_eq(result.components.size(), _count_nodes(result.model))
		var ids: Dictionary = {}
		for component in result.components:
			ids[component.id] = true
			assert_eq(component.description, "pending approval")
		for component in result.components:
			if component.has("parent_id"):
				assert_true(ids.has(component.parent_id), "Missing parent id %s" % component.parent_id)
			var mapped_node: Node = result.model.get_node(component.node_path)
			var expected_kind := ContentPackageValidator.classify_component_node(mapped_node)
			assert_eq(component.kind, expected_kind, "kind must be derived from structure for %s" % component.node_path)
		result.model.free()


func test_open_car_package_loads_through_picker_and_is_framed() -> void:
	var viewer: Node3D = (load("res://scenes/viewer.tscn") as PackedScene).instantiate()
	add_child_autofree(viewer)
	var folder := ProjectSettings.globalize_path("res://content/open-car")
	viewer._on_package_folder_selected(folder)
	var model_slot: Node3D = viewer.get_node("ModelSlot")
	var status: Label = viewer.get_node("Overlay/PackageStatus")
	var camera: ModelCamera = viewer.get_node("Camera3D")
	assert_eq(model_slot.get_child_count(), 1)
	assert_string_contains(status.text, "Loaded: 1990 Mazda Miata NA (version 1.0.0)")
	assert_true(camera._home_distance > 0.0)


func test_open_car_package_loads_lessons_from_picker() -> void:
	var viewer: Node3D = (load("res://scenes/viewer.tscn") as PackedScene).instantiate()
	add_child_autofree(viewer)
	var folder := ProjectSettings.globalize_path("res://content/open-car")
	viewer._on_package_folder_selected(folder)
	var library: LessonLibrary = viewer.get_node("Overlay/LessonLibrary")
	assert_eq(library._lessons.size(), 10)
	assert_eq(library._library.get_child_count(), 10)
	library.open_library()
	assert_true(library.visible)
	assert_eq((library._library.get_child(0) as Button).text, "Locate: Sketchfab_model")
	var first_lesson: Dictionary = library._lessons[0]
	var focus_id := String(first_lesson.steps[0].component_id)
	var manager: ComponentManager = viewer.get_node("ComponentManager")
	var camera: ModelCamera = viewer.get_node("Camera3D")
	var focus_bounds: AABB = manager._subtree_bounds(manager._component_nodes[focus_id])
	assert_true(library.start_lesson(String(first_lesson.id)))
	assert_eq(manager.selected_component_id, focus_id)
	assert_eq(camera._wanted_target, focus_bounds.get_center())


func test_selecting_component_updates_information_panel_from_package_record() -> void:
	var viewer: Node3D = (load("res://scenes/viewer.tscn") as PackedScene).instantiate()
	add_child_autofree(viewer)
	var folder := ProjectSettings.globalize_path("res://content/open-car")
	viewer._on_package_folder_selected(folder)
	var manager: ComponentManager = viewer.get_node("ComponentManager")
	var component_id: String = manager._component_order[0]
	var expected: Dictionary = manager._components[component_id]
	manager.select_component(component_id)
	var panel: Node = viewer.get_node("Overlay/ComponentInfoPanel")
	var name_label: Label = panel.get("_name")
	var description_label: Label = panel.get("_description")
	var approval_state: Label = panel.get("_approval_state")
	var component_id_label: Label = panel.get("_component_id")
	var node_path_label: Label = panel.get("_node_path")
	assert_eq(name_label.text, expected.name)
	assert_eq(description_label.text, expected.description)
	assert_eq(component_id_label.text, component_id)
	assert_eq(node_path_label.text, expected.node_path)
	assert_true(approval_state.visible)
	assert_eq(approval_state.text, "No approved data")


func _count_nodes(root: Node) -> int:
	var count := 0
	for child in root.get_children():
		if child is Node3D:
			count += _count_model_nodes(child)
	return count

func _count_model_nodes(node: Node3D) -> int:
	var count := 1
	for child in node.get_children():
		if child is Node3D:
			count += _count_model_nodes(child)
	return count
