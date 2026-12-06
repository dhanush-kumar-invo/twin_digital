extends SceneTree


func _initialize() -> void:
	call_deferred("_run_transition_test")


func _run_transition_test() -> void:
	var menu_scene := load("res://scenes/main_menu.tscn") as PackedScene
	if menu_scene == null:
		push_error("Start transition test could not load the main menu scene.")
		quit(1)
		return
	var menu: Control = menu_scene.instantiate()
	root.add_child(menu)
	current_scene = menu
	await process_frame
	menu.get_node("StartButton").pressed.emit()
	await process_frame
	await process_frame
	if current_scene != null and current_scene.scene_file_path == "res://scenes/viewer.tscn":
		print("PASS: Start changes the active scene to res://scenes/viewer.tscn")
		quit(0)
	else:
		push_error("Start did not change the active scene to res://scenes/viewer.tscn.")
		quit(1)
