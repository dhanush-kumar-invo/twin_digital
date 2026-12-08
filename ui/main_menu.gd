extends Control

const SmokeTest = preload("res://core/package_smoke_test.gd")
const VRLaunch = preload("res://viewer/vr/vr_launch.gd")


func _ready() -> void:
	var smoke_request: Dictionary = SmokeTest.parse_arguments(OS.get_cmdline_user_args())
	if smoke_request.requested:
		call_deferred("_run_smoke_test", smoke_request)
		return
	if get_tree().has_meta(VRLaunch.NOTICE):
		_show_vr_notice(String(get_tree().get_meta(VRLaunch.NOTICE)))
		get_tree().remove_meta(VRLaunch.NOTICE)
	elif VRLaunch.requested(OS.get_cmdline_user_args()):
		if VRLaunch.initialize_runtime():
			get_tree().call_deferred("change_scene_to_file", "res://scenes/vr/vr_viewer.tscn")
			return
		_show_vr_notice(VRLaunch.FALLBACK)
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


func _show_vr_notice(message: String) -> void:
	var label := Label.new()
	label.name = "VRNotice"
	label.text = message
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 18)
	add_child(label)
	label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	label.position.y -= 85.0
	print("VR_FALLBACK: ", message)
