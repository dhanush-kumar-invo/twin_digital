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

const TUTORIAL_MODULES := ["Vehicle and engine orientation", "Oil change preparation", "Oil change walkthrough", "Post-service checks"]
var _module_index := 0
var _tutorial_dialog: ConfirmationDialog


func _on_tutorial_button_pressed() -> void:
	if _tutorial_dialog == null:
		_tutorial_dialog = ConfirmationDialog.new()
		_tutorial_dialog.title = "Engine Oil Change Tutorial"
		_tutorial_dialog.cancel_button_text = "Back to menu"
		_tutorial_dialog.confirmed.connect(_advance_tutorial)
		add_child(_tutorial_dialog)
	_module_index = 0
	_show_tutorial_module()


func _show_tutorial_module() -> void:
	_tutorial_dialog.dialog_text = "%d of %d · %s\n\nTutorial video pending production and content approval." % [
		_module_index + 1, TUTORIAL_MODULES.size(), TUTORIAL_MODULES[_module_index]
	]
	_tutorial_dialog.ok_button_text = "Next module" if _module_index + 1 < TUTORIAL_MODULES.size() else "Open Experience"
	_tutorial_dialog.popup_centered(Vector2i(490, 180))


func _advance_tutorial() -> void:
	_module_index += 1
	if _module_index == TUTORIAL_MODULES.size():
		_on_start_button_pressed()
	else:
		_show_tutorial_module.call_deferred()
