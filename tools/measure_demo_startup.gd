extends "res://tools/reproduce_ui_defects.gd"

var _milestones := {"ENGINE_START": 0}

func _record_stage(stage: String) -> void:
	_milestones[stage] = Time.get_ticks_usec()

func _watch_viewer(node: Node) -> void:
	if node.get_parent() != root or node.name != &"Viewer":
		return
	node.ready.connect(func(): _record_stage("EXPERIENCE_ENTERED"), CONNECT_ONE_SHOT)
	node.connect(&"package_ready", func(_model, _components, _folder, _groups):
		_record_stage("PACKAGE_LOADED"), CONNECT_ONE_SHOT)

func _run() -> void:
	node_added.connect(_watch_viewer)
	var menu := preload("res://scenes/main_menu.tscn").instantiate()
	menu.ready.connect(func(): _record_stage("MAIN_MENU_READY"), CONNECT_ONE_SHOT)
	root.add_child(menu)
	current_scene = menu
	await process_frame
	await RenderingServer.frame_post_draw
	_record_stage("FIRST_MENU_FRAME")
	await _click_control(menu.get_node("StartButton"))
	for frame in 60:
		await process_frame
		var active := current_scene
		if active != null and active.has_node("ModelSlot") and active.get_node("ModelSlot").get_child_count() == 1:
			await RenderingServer.frame_post_draw
			_record_stage("FIRST_MODEL_FRAME")
			if not _milestones.has("EXPERIENCE_ENTERED") or not _milestones.has("PACKAGE_LOADED"):
				push_error("Startup probe missed a required milestone.")
				quit(1)
				return
			var previous := 0
			for stage in _milestones:
				var timestamp: int = _milestones[stage]
				print(stage, " MS_FROM_ENGINE_ORIGIN=", timestamp / 1000.0,
					" MS_SINCE_PRIOR_STAGE=", (timestamp - previous) / 1000.0)
				previous = timestamp
			print("VIEWPORT=", root.get_visible_rect().size, " GPU=", RenderingServer.get_video_adapter_name())
			quit(0)
			return
	push_error("Default model did not reach the viewer.")
	quit(1)
