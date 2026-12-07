extends GutTest

const ImporterScript = preload("res://tools/component_curation_importer.gd")

var _importer: ComponentCurationImporter
var _document: Dictionary


func before_each() -> void:
	_importer = ImporterScript.new()
	_document = {
		"schema_version": 1,
		"components": [
			{"id": "part-1", "name": "EngineNode", "node_path": "Root/EngineNode", "kind": "part", "description": "pending approval", "approver": ""},
			{"id": "part-2", "name": "OtherNode", "node_path": "Root/OtherNode", "kind": "part", "description": "pending approval", "approver": ""}
		],
		"focus_groups": [{"id": "engine-bay", "label": "Engine Bay", "component_ids": []}]
	}


func test_valid_row_imports_only_listed_component_and_preserves_focus_groups() -> void:
	var result := _importer.import_csv(_fixture("valid_row.csv"), _document)
	assert_true(result.ok, "\n".join(result.errors))
	assert_eq(result.updated_count, 1)
	assert_eq(result.document.components[0].display_name, "Engine display")
	assert_eq(result.document.components[0].source_url, "https://example.invalid/source")
	assert_eq(result.document.components[0].description, "Fixture-approved, source description")
	assert_eq(result.document.components[1].description, "pending approval")
	assert_eq(result.document.focus_groups[0].component_ids, [])
	assert_eq(_document.components[0].description, "pending approval", "Input data is not mutated on import.")


func test_unknown_component_id_is_rejected() -> void:
	var result := _importer.import_csv(_fixture("unknown_id.csv"), _document)
	assert_false(result.ok)
	assert_string_contains("\n".join(result.errors), "unknown component_id 'unknown'")


func test_blank_description_is_rejected() -> void:
	var result := _importer.import_csv(_fixture("blank_description.csv"), _document)
	assert_false(result.ok)
	assert_string_contains("\n".join(result.errors), "description must not be blank")


func test_blank_source_url_is_rejected() -> void:
	var result := _importer.import_csv(_fixture("blank_source_url.csv"), _document)
	assert_false(result.ok)
	assert_string_contains("\n".join(result.errors), "source_url must not be blank")


func test_blank_approver_is_rejected() -> void:
	var result := _importer.import_csv(_fixture("blank_approver.csv"), _document)
	assert_false(result.ok)
	assert_string_contains("\n".join(result.errors), "approver must not be blank")


func test_malformed_or_impossible_approval_date_is_rejected() -> void:
	var result := _importer.import_csv(_fixture("bad_date.csv"), _document)
	assert_false(result.ok)
	assert_string_contains("\n".join(result.errors), "real date in YYYY-MM-DD format")


func test_approved_entry_requires_explicit_overwrite_flag() -> void:
	_document.components[0]["description"] = "Existing approved text"
	_document.components[0]["source_url"] = "https://example.invalid/old"
	_document.components[0]["approver"] = "Existing reviewer"
	_document.components[0]["approval_date"] = "2024-01-01"
	var csv := _fixture("approved_update.csv")
	var rejected := _importer.import_csv(csv, _document)
	assert_false(rejected.ok)
	assert_string_contains("\n".join(rejected.errors), "pass --overwrite-approved explicitly")
	var accepted := _importer.import_csv(csv, _document, true)
	assert_true(accepted.ok, "\n".join(accepted.errors))
	assert_eq(accepted.document.components[0].description, "Replacement text")


func test_wrong_node_name_and_duplicate_csv_ids_are_rejected() -> void:
	var mismatch := _importer.import_csv(_fixture("node_mismatch.csv"), _document)
	assert_false(mismatch.ok)
	assert_string_contains("\n".join(mismatch.errors), "node_name does not match")
	var duplicate_result := _importer.import_csv(_fixture("duplicate_id.csv"), _document)
	assert_false(duplicate_result.ok)
	assert_string_contains("\n".join(duplicate_result.errors), "duplicate component_id")


func _fixture(name: String) -> String:
	var path := ProjectSettings.globalize_path("res://tests/fixtures/curation/%s" % name)
	var file := FileAccess.open(path, FileAccess.READ)
	assert_not_null(file, "Could not open fixture %s" % path)
	return file.get_as_text() if file != null else ""
