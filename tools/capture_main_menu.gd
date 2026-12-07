extends SceneTree

const MENU_SCENE := preload("res://scenes/main_menu.tscn")

var _output_dir := "res://docs/evidence/screenshots"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var resolution := Vector2i(1920, 1080)
	if args.size() > 0 and args[0] == "1366x768":
		resolution = Vector2i(1366, 768)
	if args.size() > 1:
		_output_dir = args[1]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_output_dir))
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(resolution)
	var menu := MENU_SCENE.instantiate()
	root.add_child(menu)
	current_scene = menu
	await process_frame
	await process_frame
	var image := get_root().get_texture().get_image()
	var path := ProjectSettings.globalize_path(_output_dir.path_join("01-main-menu.png"))
	var error := image.save_png(path)
	print("MAIN_MENU_CAPTURE resolution=%dx%d file=%s save_error=%d" % [resolution.x, resolution.y, path, error])
	var button: Control = menu.get_node("StartButton")
	var point := button.get_global_rect().get_center()
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.position = point
	down.global_position = point
	down.pressed = true
	Input.parse_input_event(down)
	await process_frame
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.position = point
	up.global_position = point
	up.pressed = false
	Input.parse_input_event(up)
	await process_frame
	await process_frame
	var active_scene := current_scene.scene_file_path if current_scene != null else ""
	print("START_BUTTON_EVENT active_scene=%s" % active_scene)
	quit(0 if active_scene == "res://scenes/viewer.tscn" and error == OK else 1)
