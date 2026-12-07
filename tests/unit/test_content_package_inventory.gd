extends GutTest

const LoaderScript = preload("res://core/content_package_loader.gd")
const AuditorScript = preload("res://tools/package_auditor.gd")


func test_every_content_package_loads_and_passes_the_asset_auditor() -> void:
	var content_folder := ProjectSettings.globalize_path("res://content")
	var content_directory := DirAccess.open(content_folder)
	assert_not_null(content_directory)
	if content_directory == null:
		return
	var package_count := 0
	var auditor = AuditorScript.new()
	for directory_name in content_directory.get_directories():
		var package_folder := content_folder.path_join(directory_name)
		if not FileAccess.file_exists(package_folder.path_join("package.json")):
			continue
		package_count += 1
		var loaded: Dictionary = LoaderScript.new().load_package(package_folder)
		assert_true(loaded.ok, "Runtime loader rejected %s: %s" % [directory_name, "\n".join(loaded.get("errors", []))])
		if loaded.ok:
			assert_not_null(loaded.model, "Runtime loader returned no model for %s." % directory_name)
			loaded.model.free()
		var report: Dictionary = auditor.audit_package(package_folder)
		assert_true(report.ok, "%s asset audit failed:\n%s" % [directory_name, auditor.format_report(report)])
		print("PASS: Runtime loader and asset auditor accepted %s" % directory_name)
	assert_gt(package_count, 0, "No content packages with package.json were found.")
	print("PASS: audited %d content packages" % package_count)
