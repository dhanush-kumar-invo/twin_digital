extends SceneTree

const ApplierScript = preload("res://tools/engine_bay_export_applier.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2:
		push_error("Usage: godot --headless --path . --script res://tools/apply_engine_bay_export.gd -- <package-folder> <export.txt>")
		quit(2)
		return
	var package_folder := String(args[0])
	if not package_folder.is_absolute_path():
		package_folder = ProjectSettings.globalize_path(package_folder)
	var components_path := package_folder.path_join("components.json")
	var csv_path := package_folder.path_join("curation.csv")
	var components_text := _read_text(components_path)
	var csv_text := _read_text(csv_path)
	var export_text := _read_text(String(args[1]))
	if components_text.is_empty():
		push_error("components.json is empty or could not be read.")
		quit(2)
		return
	if csv_text.is_empty():
		push_error("curation.csv is empty or could not be read.")
		quit(2)
		return
	if export_text.is_empty():
		push_error("Export file is empty or could not be read.")
		quit(2)
		return
	var parsed := JSON.new()
	var parse_result := parsed.parse(components_text)
	if parse_result != OK or typeof(parsed.data) != TYPE_DICTIONARY:
		push_error("components.json: invalid JSON at line %d: %s" % [parsed.get_error_line(), parsed.get_error_message()])
		quit(2)
		return
	var result: Dictionary = ApplierScript.new().apply_export(export_text, parsed.data, csv_text)
	if not result.ok:
		for message in result.errors:
			push_error(String(message))
		quit(2)
		return
	var components_file := FileAccess.open(components_path, FileAccess.WRITE)
	if components_file == null:
		push_error("Could not write '%s' (error %d)." % [components_path, FileAccess.get_open_error()])
		quit(2)
		return
	components_file.store_string(JSON.stringify(result.document, "\t") + "\n")
	components_file.close()
	var csv_file := FileAccess.open(csv_path, FileAccess.WRITE)
	if csv_file == null:
		push_error("Could not write '%s' (error %d). components.json was already updated." % [csv_path, FileAccess.get_open_error()])
		quit(2)
		return
	csv_file.store_string(result.csv_text)
	csv_file.close()
	print("Applied %d Engine Bay IDs; added %d missing curation rows." % [result.focus_ids.size(), result.added_rows])
	quit(0)


func _read_text(path: String) -> String:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Could not read '%s' (error %d)." % [path, FileAccess.get_open_error()])
		return ""
	return file.get_as_text()
