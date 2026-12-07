extends GutTest

const AuditorScript = preload("res://tools/package_auditor.gd")

var _fixture_root := ""
var _auditor: ContentPackageAuditor


func before_each() -> void:
	_fixture_root = ProjectSettings.globalize_path("user://asset-auditor-fixtures")
	_remove_tree(_fixture_root)
	DirAccess.make_dir_recursive_absolute(_fixture_root)
	_auditor = AuditorScript.new()


func after_each() -> void:
	_remove_tree(_fixture_root)


func test_complete_fixture_reports_triangle_counts_and_text_report() -> void:
	var package_folder := _write_fixture(_base_components())
	var report: Dictionary = _auditor.audit_package(package_folder)
	assert_true(report.ok, "\n".join(report.hard_errors))
	assert_true(report.missing_model_nodes.is_empty())
	assert_true(report.entries_without_nodes.is_empty())
	assert_gt(report.total_triangles, 0)
	assert_eq(report.triangle_counts.size(), _node_info().size())
	assert_eq(report.triangle_counts[0].subtree_triangles, report.total_triangles)
	assert_string_contains(_auditor.format_report(report), "Result: PASS")
	assert_string_contains(_auditor.format_report(report), "Triangles per component node subtree:")
	assert_eq(_auditor.exit_code_for_report(report), 0)


func test_model_node_without_data_entry_is_a_hard_failure() -> void:
	var entries := _base_components()
	entries.pop_back()
	var report: Dictionary = _auditor.audit_package(_write_fixture(entries))
	assert_false(report.ok)
	assert_false(report.missing_model_nodes.is_empty())
	assert_string_contains("\n".join(report.hard_errors), "Model node has no component data entry")
	assert_eq(_auditor.exit_code_for_report(report), 1)


func test_data_entry_without_model_node_is_a_hard_failure() -> void:
	var entries := _base_components()
	entries.append({
		"id": "cmp-ghost-node",
		"name": "Unmatched test node",
		"node_path": "Fixture/DoesNotExist",
		"kind": "helper",
		"description": "Fixture only",
		"approver": "Test reviewer"
	})
	var report: Dictionary = _auditor.audit_package(_write_fixture(entries))
	assert_false(report.ok)
	assert_eq(report.entries_without_nodes.size(), 1)
	assert_string_contains(report.entries_without_nodes[0], "Unmatched test node")
	assert_eq(_auditor.exit_code_for_report(report), 1)


func test_duplicate_ids_are_a_hard_failure() -> void:
	var entries := _base_components()
	entries[1].id = entries[0].id
	var report: Dictionary = _auditor.audit_package(_write_fixture(entries))
	assert_false(report.ok)
	assert_false(report.duplicate_ids.is_empty())
	assert_string_contains("\n".join(report.hard_errors), "duplicate id")
	assert_eq(_auditor.exit_code_for_report(report), 1)


func test_missing_reference_image_is_a_hard_failure() -> void:
	var entries := _base_components()
	entries[0].reference_image = "images/missing.png"
	var report: Dictionary = _auditor.audit_package(_write_fixture(entries))
	assert_false(report.ok)
	assert_eq(report.missing_images.size(), 1)
	assert_string_contains("\n".join(report.hard_errors), "reference_image")
	assert_eq(_auditor.exit_code_for_report(report), 1)


func test_missing_approvers_are_reported_as_warnings() -> void:
	var entries := _base_components()
	entries[0].erase("approver")
	var manifest := _manifest()
	manifest.approver = ""
	var report: Dictionary = _auditor.audit_package(_write_fixture(entries, manifest))
	assert_true(report.ok, "Missing approval metadata is a warning, not a structural failure.")
	assert_true(report.missing_approvers.has("package.json"))
	assert_string_contains("\n".join(report.missing_approvers), "components.json.components[0]")
	assert_string_contains("\n".join(report.warnings), "Missing or empty approver")


func test_pending_descriptions_are_reported_without_failure() -> void:
	var entries := _base_components()
	entries[0].description = "pending approval"
	var report: Dictionary = _auditor.audit_package(_write_fixture(entries))
	assert_true(report.ok)
	assert_eq(report.pending_descriptions.size(), 1)
	assert_string_contains(report.pending_descriptions[0], String(entries[0].name))
	assert_string_contains("\n".join(report.warnings), "Description pending approval")


func _base_components() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	var id_by_path: Dictionary = {}
	var info := _node_info()
	for item in info:
		var path := String(item.node_path)
		var id := "cmp-" + _slug(path)
		var entry: Dictionary = {
			"id": id,
			"name": String(item.name),
			"node_path": path,
			"kind": String(item.kind),
			"description": "Fixture description",
			"approver": "Test reviewer"
		}
		var parent_path := path.get_base_dir()
		if path.contains("/") and id_by_path.has(parent_path):
			entry["parent_id"] = id_by_path[parent_path]
		entries.append(entry)
		id_by_path[path] = id
	return entries


func _node_info() -> Array[Dictionary]:
	var model_path := ProjectSettings.globalize_path("res://content/demo-car/model.glb")
	return _auditor.collect_model_node_info(model_path)


func _write_fixture(entries: Array[Dictionary], manifest: Dictionary = {}) -> String:
	var package_folder := _fixture_root.path_join("fixture-package")
	DirAccess.make_dir_recursive_absolute(package_folder)
	var model_path := package_folder.path_join("model.glb")
	var model_file := FileAccess.open(model_path, FileAccess.WRITE)
	model_file.store_buffer(FileAccess.get_file_as_bytes(ProjectSettings.globalize_path("res://content/demo-car/model.glb")))
	var manifest_data := manifest if not manifest.is_empty() else _manifest()
	_write_json(package_folder.path_join("package.json"), manifest_data)
	_write_json(package_folder.path_join("components.json"), {"schema_version": 1, "components": entries})
	return package_folder


func _manifest() -> Dictionary:
	return {
		"name": "Fixture package",
		"version": "1.0.0",
		"source": "Test fixture",
		"licence": "CC0-1.0",
		"approver": "Test reviewer",
		"content_status": "demo"
	}


func _write_json(path: String, value: Dictionary) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(value, "\t"))


func _slug(value: String) -> String:
	var regex := RegEx.new()
	regex.compile("[^a-z0-9]+")
	return regex.sub(value.to_lower(), "-", true).trim_prefix("-").trim_suffix("-")


func _remove_tree(path: String) -> void:
	if not DirAccess.dir_exists_absolute(path):
		return
	var dir := DirAccess.open(path)
	if dir == null:
		return
	for file_name in dir.get_files():
		DirAccess.remove_absolute(path.path_join(file_name))
	for directory_name in dir.get_directories():
		_remove_tree(path.path_join(directory_name))
	DirAccess.remove_absolute(path)
