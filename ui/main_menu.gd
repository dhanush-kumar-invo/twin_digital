extends Control


func _ready() -> void:
	var version_label: Label = get_node("VersionLabel")
	var version := str(ProjectSettings.get_setting("application/config/version", "UNKNOWN"))
	version_label.text = "Version %s" % version


func _on_start_button_pressed() -> void:
	var error := get_tree().change_scene_to_file("res://scenes/viewer.tscn")
	if error != OK:
		push_error("Could not open the viewer scene (error %s)." % error)
