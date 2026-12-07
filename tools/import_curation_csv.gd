extends SceneTree

const ImporterScript = preload("res://tools/component_curation_importer.gd")


func _initialize() -> void:
	_run()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var overwrite_approved := args.has("--overwrite-approved")
	args.erase("--overwrite-approved")
	if args.size() != 2:
		push_error("Usage: godot --headless --path . --script res://tools/import_curation_csv.gd -- [--overwrite-approved] <package-folder> <curation.csv>")
		quit(2)
		return
	var package_folder := _absolute_path(args[0])
	var csv_path := _absolute_path(args[1])
	var components_path := package_folder.path_join("components.json")
	var csv_file := FileAccess.open(csv_path, FileAccess.READ)
	var components_file := FileAccess.open(components_path, FileAccess.READ)
	if csv_file == null or components_file == null:
		push_error("Could not open curation CSV or package components.json.")
		quit(2)
		return
	var parser := JSON.new()
	if parser.parse(components_file.get_as_text()) != OK or typeof(parser.data) != TYPE_DICTIONARY:
		push_error("components.json is not a valid JSON object.")
		quit(2)
	var result: Dictionary = ImporterScript.new().import_csv(csv_file.get_as_text(), parser.data, overwrite_approved)
	if not result.ok:
		for message in result.errors:
			push_error(String(message))
		quit(1)
		return
	var output := FileAccess.open(components_path, FileAccess.WRITE)
	if output == null:
		push_error("Could not write components.json (error %d)." % FileAccess.get_open_error())
		quit(2)
		return
	output.store_string(JSON.stringify(result.document, "\t") + "\n")
	print("Imported %d curation rows into %s" % [int(result.updated_count), components_path])
	quit(0)


func _absolute_path(path: String) -> String:
	if path.is_absolute_path():
		return path
	return ProjectSettings.globalize_path("res://" + path.trim_prefix("./"))
