extends GutTest

const ApplierScript = preload("res://tools/engine_bay_export_applier.gd")

var _applier: EngineBayExportApplier
var _document: Dictionary
var _csv: String


func before_each() -> void:
	_applier = ApplierScript.new()
	_document = {
		"schema_version": 1,
		"components": [
			{"id": "engine-a", "name": "EngineMeshA", "node_path": "Root/EngineMeshA", "kind": "part", "description": "pending approval"},
			{"id": "engine-b", "name": "EngineMeshB", "node_path": "Root/EngineMeshB", "kind": "part", "description": "pending approval"}
		],
		"focus_groups": [{"id": "engine-bay", "label": "Engine Bay", "component_ids": []}]
	}
	_csv = "component_id,node_name,display_name,category,description,source_url,approver,approval_date\n"


func test_valid_export_fills_engine_group_and_adds_blank_curation_rows() -> void:
	var result := _applier.apply_export("engine-a\tEngineMeshA\nengine-b\tEngineMeshB\n", _document, _csv)
	assert_true(result.ok, "\n".join(result.errors))
	assert_eq(result.document.focus_groups[0].component_ids, ["engine-a", "engine-b"])
	assert_eq(result.added_rows, 2)
	var parsed_csv: Dictionary = load("res://tools/component_curation_importer.gd").new()._parse_csv(result.csv_text)
	assert_true(parsed_csv.valid)
	assert_eq(parsed_csv.rows.size(), 2)
	assert_eq(parsed_csv.rows[0].component_id, "engine-a")
	assert_eq(parsed_csv.rows[0].node_name, "EngineMeshA")
	assert_eq(parsed_csv.rows[0].description, "")
	assert_eq(_document.focus_groups[0].component_ids, [], "The input document is not mutated.")


func test_export_rejects_unknown_component_id_without_changes() -> void:
	var result := _applier.apply_export("not-known\tMadeUpName\n", _document, _csv)
	assert_false(result.ok)
	assert_string_contains("\n".join(result.errors), "unknown component ID 'not-known'")
	assert_eq(_document.focus_groups[0].component_ids, [])
	assert_eq(_csv, "component_id,node_name,display_name,category,description,source_url,approver,approval_date\n")


func test_export_rejects_name_mismatch_and_duplicate_ids() -> void:
	var mismatch := _applier.apply_export("engine-a\tWrongName\n", _document, _csv)
	assert_false(mismatch.ok)
	assert_string_contains("\n".join(mismatch.errors), "does not match component 'engine-a'")
	var duplicate := _applier.apply_export("engine-a\tEngineMeshA\nengine-a\tEngineMeshA\n", _document, _csv)
	assert_false(duplicate.ok)
	assert_string_contains("\n".join(duplicate.errors), "repeats component ID 'engine-a'")


func test_export_rejects_malformed_row_and_missing_engine_bay_group() -> void:
	var malformed := _applier.apply_export("engine-a-without-node-name\n", _document, _csv)
	assert_false(malformed.ok)
	assert_string_contains("\n".join(malformed.errors), "must contain exactly a component ID, one tab, and a node name")
	_document.focus_groups.clear()
	var missing_group := _applier.apply_export("engine-a\tEngineMeshA\n", _document, _csv)
	assert_false(missing_group.ok)
	assert_string_contains("\n".join(missing_group.errors), "is missing the Engine Bay group")


func test_existing_curation_row_is_not_duplicated() -> void:
	var csv_with_existing := _csv + "engine-a,EngineMeshA,,,,,,\n"
	var result := _applier.apply_export("engine-a\tEngineMeshA\nengine-b\tEngineMeshB\n", _document, csv_with_existing)
	assert_true(result.ok, "\n".join(result.errors))
	assert_eq(result.added_rows, 1)
	assert_eq(result.csv_text.count("engine-a,EngineMeshA"), 1)
	assert_eq(result.csv_text.count("engine-b,EngineMeshB"), 1)
