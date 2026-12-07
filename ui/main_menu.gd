extends Control

const SmokeTest = preload("res://core/package_smoke_test.gd")


func _ready() -> void:
	var smoke_request: Dictionary = SmokeTest.parse_arguments(OS.get_cmdline_user_args())
	if smoke_request.requested:
		call_deferred("_run_smoke_test", smoke_request)
		return
	var version_label: Label = get_node("VersionLabel")
	var version := str(ProjectSettings.get_setting("application/config/version", "UNKNOWN"))
	version_label.text = "Version %s" % version


func _on_start_button_pressed() -> void:
	_open_viewer(false)

func _open_viewer(tutorial: bool) -> void:
	get_tree().set_meta("tutorial_entry", tutorial)
	var error := get_tree().change_scene_to_file("res://scenes/viewer.tscn")
	if error != OK:
		push_error("Could not open the viewer scene (error %s)." % error)


func _run_smoke_test(request: Dictionary) -> void:
	if not request.valid:
		push_error(String(request.error))
		get_tree().quit(2)
		return
	var result: Dictionary = SmokeTest.load_package(String(request.folder))
	if not result.get("ok", false):
		for error in result.get("errors", []):
			push_error("SMOKE_TEST_FAIL: %s" % String(error))
		get_tree().quit(1)
		return
	print("SMOKE_TEST_PASS PACKAGE_NAME=%s COMPONENT_COUNT=%d TRIANGLE_COUNT=%d" % [
		String(result.package_name),
		int(result.component_count),
		int(result.triangle_count)
	])
	get_tree().quit(0)

func _on_tutorial_button_pressed() -> void:
	_open_viewer(true)

