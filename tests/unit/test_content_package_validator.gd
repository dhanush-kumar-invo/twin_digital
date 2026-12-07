extends GutTest

const ValidatorScript = preload("res://core/content_package_validator.gd")


func test_valid_components_and_manifest_are_accepted() -> void:
	var validator = ValidatorScript.new()
	var components := {
		"schema_version": 1,
		"components": [{"id": "part-1", "name": "Example part", "node_path": "Body", "kind": "part"}]
	}
	var manifest := {
		"name": "Example package",
		"version": "1.0.0",
		"source": "Approved local source",
		"licence": "CC0-1.0",
		"approver": "Pending",
		"content_status": "demo"
	}
	assert_true(validator.validate_components_data(components).valid)
	assert_true(validator.validate_manifest_data(manifest).valid)
	manifest.approver = ""
	assert_true(validator.validate_manifest_data(manifest).valid, "An empty approver is valid while approval is pending.")


func test_missing_required_fields_fail_with_field_names() -> void:
	var result: Dictionary = ValidatorScript.new().validate_components_data({
		"components": [{"id": "missing-node", "name": "Example"}]
	})
	assert_false(result.valid)
	var message := "\n".join(result.errors)
	assert_string_contains(message, "missing required field 'schema_version'")
	assert_string_contains(message, "missing required field 'node_path'")
	assert_string_contains(message, "missing required field 'kind'")


func test_duplicate_component_ids_fail_with_both_locations() -> void:
	var entries := [
		{"id": "same", "name": "First", "node_path": "First", "kind": "part"},
		{"id": "same", "name": "Second", "node_path": "Second", "kind": "part"}
	]
	var result: Dictionary = ValidatorScript.new().validate_components_data({"schema_version": 1, "components": entries})
	assert_false(result.valid)
	assert_string_contains("\n".join(result.errors), "duplicate id 'same'")


func test_bad_json_field_types_fail_clearly() -> void:
	var result: Dictionary = ValidatorScript.new().validate_components_data({"schema_version": "one", "components": "not an array"})
	assert_false(result.valid)
	var message := "\n".join(result.errors)
	assert_string_contains(message, "schema_version: expected an integer, got string")
	assert_string_contains(message, "components: expected an array, got string")


func test_unknown_component_kind_is_rejected() -> void:
	var result: Dictionary = ValidatorScript.new().validate_components_data({
		"schema_version": 1,
		"components": [{"id": "part-1", "name": "Example", "node_path": "Body", "kind": "vehicle-part"}]
	})
	assert_false(result.valid)
	assert_string_contains("\n".join(result.errors), "kind: expected one of assembly, part, helper")


func test_assembly_explode_metadata_accepts_direction_and_distance() -> void:
	var result := ValidatorScript.new().validate_components_data({
		"schema_version": 1,
		"components": [{"id": "assembly", "name": "Assembly", "node_path": "Assembly", "kind": "assembly", "explode": {"direction": [1, 0, 0], "distance": 0.5}}]
	})
	assert_true(result.valid, "\n".join(result.errors))


func test_explode_metadata_rejects_bad_direction_distance_and_non_assembly() -> void:
	var result := ValidatorScript.new().validate_components_data({
		"schema_version": 1,
		"components": [{"id": "part", "name": "Part", "node_path": "Part", "kind": "part", "explode": {"direction": [0, false], "distance": -1}}]
	})
	assert_false(result.valid)
	var message := "\n".join(result.errors)
	assert_string_contains(message, "allowed only for an assembly")
	assert_string_contains(message, "expected exactly 3 numbers")
	assert_string_contains(message, "must be greater than zero")


func test_component_kinds_follow_mesh_descendants_and_child_count() -> void:
	var container := Node3D.new()
	var wrapper := Node3D.new()
	container.add_child(wrapper)
	var lone_mesh := MeshInstance3D.new()
	lone_mesh.mesh = BoxMesh.new()
	wrapper.add_child(lone_mesh)
	assert_eq(ValidatorScript.classify_component_node(wrapper), "helper")
	assert_eq(ValidatorScript.classify_component_node(lone_mesh), "part")
	var assembly := Node3D.new()
	assembly.name = "AssemblyTest"
	container.add_child(assembly)
	var mesh_parent := Node3D.new()
	mesh_parent.name = "MeshParent"
	assembly.add_child(mesh_parent)
	var mesh_a := MeshInstance3D.new()
	mesh_a.name = "MeshA"
	mesh_a.mesh = BoxMesh.new()
	mesh_parent.add_child(mesh_a)
	var mesh_b := MeshInstance3D.new()
	mesh_b.name = "MeshB"
	mesh_b.mesh = BoxMesh.new()
	mesh_parent.add_child(mesh_b)
	assert_eq(ValidatorScript.classify_component_node(assembly), "assembly", "Two mesh descendants classify as assembly even through one child.")
	var multiple_children := Node3D.new()
	multiple_children.add_child(Node3D.new())
	multiple_children.add_child(Node3D.new())
	assert_eq(ValidatorScript.classify_component_node(multiple_children), "assembly", "Multiple children classify as assembly even when they have no meshes.")
	var mismatch := ValidatorScript.new().validate_component_structure(container, [
		{"node_path": "AssemblyTest", "kind": "helper"}
	])
	assert_false(mismatch.valid)
	assert_string_contains("\n".join(mismatch.errors), "expected 'assembly'")
	container.free()
	multiple_children.free()


func test_demo_package_loads_from_its_folder() -> void:
	var folder := ProjectSettings.globalize_path("res://content/demo-car")
	var result: Dictionary = load("res://core/content_package_loader.gd").new().load_package(folder)
	assert_true(result.ok, "\n".join(result.errors))
	if result.ok:
		var loaded_model: Node = result.model
		assert_not_null(loaded_model)
		loaded_model.free()


func test_open_car_package_passes_validator() -> void:
	var folder := ProjectSettings.globalize_path("res://content/open-car")
	var result: Dictionary = ValidatorScript.new().validate_package_folder(folder)
	assert_true(result.valid, "\n".join(result.errors))
	if result.valid:
		assert_eq(result.manifest.name, "1990 Mazda Miata NA")
		assert_eq(result.components.size(), 526)
		assert_eq(result.manifest.approver, "")
		var counts := {"assembly": 0, "part": 0, "helper": 0}
		for component in result.components:
			counts[component.kind] += 1
		assert_eq(counts.assembly, 10)
		assert_eq(counts.part, 249)
		assert_eq(counts.helper, 267)


func test_component_optional_metadata_types_and_paths_are_validated() -> void:
	var valid_result := ValidatorScript.new().validate_components_data({
		"schema_version": 1,
		"components": [{"id": "metadata-part", "name": "Part", "node_path": "Part", "kind": "part", "category": "source category", "description": "approved source text", "reference_image": "images/part.png", "approver": "Reviewer", "approval_date": "2026-12-06"}]
	})
	assert_true(valid_result.valid, "\n".join(valid_result.errors))
	var invalid_result := ValidatorScript.new().validate_components_data({
		"schema_version": 1,
		"components": [{"id": "metadata-part", "name": "Part", "node_path": "Part", "kind": "part", "reference_image": "../outside.png", "approver": "", "approval_date": "yesterday"}]
	})
	assert_false(invalid_result.valid)
	assert_string_contains("\n".join(invalid_result.errors), "safe relative path")
	assert_string_contains("\n".join(invalid_result.errors), "expected YYYY-MM-DD")


func test_source_url_and_focus_group_ids_are_validated() -> void:
	var valid := ValidatorScript.new().validate_components_data({
		"schema_version": 1,
		"components": [{"id": "engine-part", "name": "EngineNode", "node_path": "Root/EngineNode", "kind": "part", "source_url": "https://example.invalid/source"}],
		"focus_groups": [{"id": "engine-bay", "label": "Engine Bay", "component_ids": ["engine-part"]}]
	})
	assert_true(valid.valid, "\n".join(valid.errors))
	var invalid := ValidatorScript.new().validate_components_data({
		"schema_version": 1,
		"components": [{"id": "engine-part", "name": "EngineNode", "node_path": "Root/EngineNode", "kind": "part", "source_url": 4}],
		"focus_groups": [{"id": "engine-bay", "label": "Engine Bay", "component_ids": ["unknown"]}]
	})
	assert_false(invalid.valid)
	var error_text := "\n".join(invalid.errors)
	assert_string_contains(error_text, "source_url: expected a string")
	assert_string_contains(error_text, "unknown component ID 'unknown'")
	var malformed_url := ValidatorScript.new().validate_components_data({
		"schema_version": 1,
		"components": [{"id": "engine-part", "name": "EngineNode", "node_path": "Root/EngineNode", "kind": "part", "source_url": "not a URI"}]
	})
	assert_false(malformed_url.valid)
	assert_string_contains("\n".join(malformed_url.errors), "source_url: expected an absolute URI")


func test_manifest_requires_a_known_content_status() -> void:
	var manifest := {"name": "Fixture", "version": "1.0.0", "source": "local", "licence": "CC0-1.0", "approver": "", "content_status": "demo"}
	for status in ["demo", "customer_approved", "unapproved"]:
		manifest.content_status = status
		assert_true(ValidatorScript.new().validate_manifest_data(manifest).valid, "Status %s should be accepted." % status)
	manifest.content_status = "unreviewed"
	var result: Dictionary = ValidatorScript.new().validate_manifest_data(manifest)
	assert_false(result.valid)
	assert_string_contains("\n".join(result.errors), "expected demo, customer_approved, or unapproved")
