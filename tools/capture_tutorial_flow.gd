extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2:
		quit(2)
		return
	var movie := args[0] == "movie"
	var menu := preload("res://scenes/main_menu.tscn").instantiate()
	root.add_child(menu)
	current_scene = menu
	await process_frame
	await process_frame
	if not movie:
		await _save(args[1], "01-opening")
	await _click(menu.get_node("TutorialButton"))
	await process_frame
	await process_frame
	var viewer := current_scene
	if viewer == null or not viewer.has_node("Overlay/LessonLibrary"):
		quit(3)
		return
	var library: LessonLibrary = viewer.get_node("Overlay/LessonLibrary")
	if not library.visible or library._lessons.is_empty():
		quit(4)
		return
	if not movie:
		await _save(args[1], "02-module-list")
	var model: Node = viewer.get_node("ModelSlot").get_child(0)
	var index := 0 if movie else library._lessons.size() - 1
	var button: Button = library._library.get_child(index)
	library._library_scroll.ensure_control_visible(button)
	await process_frame
	await _click(button)
	if not library._player.visible:
		quit(5)
		return
	if not movie:
		await _save(args[1], "03-module-step")
	var wait := 2.0 if movie else 0.15
	await create_timer(wait).timeout
	while not library._next_step_button.disabled:
		await _click(library._next_step_button)
		await create_timer(wait).timeout
	if not movie:
		if not library._hands_on_button.is_visible_in_tree():
			quit(6)
			return
		await _save(args[1], "04-hand-over")
		library._hands_on_button.grab_focus()
		for pressed in [true, false]:
			var event := InputEventKey.new()
			event.keycode = KEY_ENTER
			event.pressed = pressed
			Input.parse_input_event(event)
			await process_frame
		if library.visible or viewer.get_node("ModelSlot").get_child(0) != model:
			quit(7)
			return
		await create_timer(0.5).timeout
		await _save(args[1], "05-experience")
	print("PASS tutorial flow viewport=", root.size, " mode=", args[0])
	quit(0)

func _click(control: Control) -> void:
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = control.get_global_rect().get_center()
		event.global_position = event.position
		Input.parse_input_event(event)
		await process_frame

func _save(folder: String, label: String) -> void:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var error := image.save_png(folder.path_join(label + ".png"))
	print(label, " ", image.get_size(), " save=", error)


