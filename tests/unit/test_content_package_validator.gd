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
		"approver": "Pending"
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
		assert_true(counts.assembly > 0)
		assert_true(counts.part > 0)
		assert_eq(counts.helper, 0, "The source model contains no structurally classified helper nodes.")
