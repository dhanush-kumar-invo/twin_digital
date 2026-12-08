extends "res://tools/reproduce_ui_defects.gd"

func _run() -> void:
	var menu := preload("res://scenes/main_menu.tscn").instantiate()
	root.add_child(menu)
	current_scene = menu
	await process_frame
	await RenderingServer.frame_post_draw
	var menu_frame := Time.get_ticks_usec()
	await _click_control(menu.get_node("StartButton"))
	for frame in 60:
		await process_frame
		var active := current_scene
		if active != null and active.has_node("ModelSlot") and active.get_node("ModelSlot").get_child_count() == 1:
			await RenderingServer.frame_post_draw
			print("FIRST_INTERACTIVE_MODEL_FRAME_MS_FROM_ENGINE_START=", float(Time.get_ticks_usec()) / 1000.0)
			print("FIRST_MENU_FRAME_MS_FROM_ENGINE_START=", float(menu_frame) / 1000.0)
			print("VIEWPORT=", root.get_visible_rect().size, " GPU=", RenderingServer.get_video_adapter_name())
			quit(0)
			return
	push_error("Default model did not reach the viewer.")
	quit(1)
