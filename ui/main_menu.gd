extends Control


func _on_start_button_pressed() -> void:
	var error := get_tree().change_scene_to_file("res://scenes/viewer.tscn")
	if error != OK:
		push_error("Could not open the viewer scene (error %s)." % error)
