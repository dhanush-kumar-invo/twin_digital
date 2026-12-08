extends SceneTree

const LoaderScript = preload("res://core/content_package_loader.gd")


func _initialize() -> void:
	call_deferred("_measure")


func _measure() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		push_error("Usage: godot [--headless] --path . --script res://tools/measure_package.gd -- [--windowed] <package-folder>")
		quit(2)
		return
	var windowed := args[0] == "--windowed"
	if windowed and args.size() < 2:
		push_error("Windowed measurement requires a package folder.")
		quit(2)
		return
	var folder := args[1] if windowed else args[0]
	if not folder.begins_with("res://") and not folder.begins_with("user://") and not folder.contains(":") and not folder.begins_with("/") and not folder.begins_with("\\\\"):
		folder = ProjectSettings.globalize_path("res://" + folder.trim_prefix("./"))
	if windowed and DisplayServer.get_name().to_lower().contains("headless"):
		push_error("Windowed measurement requested, but Godot started with a headless display server.")
		quit(2)
		return
	if windowed:
		DisplayServer.window_set_title("Vehicle Viewer Performance Measurement")
		if not args.has("--keep-resolution"):
			DisplayServer.window_set_size(Vector2i(1600, 900))
	var memory_before := OS.get_static_memory_usage()
	var started := Time.get_ticks_usec()
	var result: Dictionary = LoaderScript.new().load_package(folder)
	var load_usec := Time.get_ticks_usec() - started
	if not result.ok:
		push_error("Package measurement could not load '%s': %s" % [folder, "; ".join(result.errors)])
		quit(1)
		return
	var memory_after_load := OS.get_static_memory_usage()
	var memory_peak_after_load := OS.get_static_memory_peak_usage()
	var stage := Node3D.new()
	root.add_child(stage)
	var model: Node3D = result.model
	stage.add_child(model)
	var bounds := _model_bounds(model)
	var camera := Camera3D.new()
	var center := bounds.get_center()
	var distance := maxf(bounds.size.length() * 1.4, 2.0)
	camera.position = center + Vector3(distance * 0.6, distance * 0.45, distance)
	stage.add_child(camera)
	camera.look_at(center)
	camera.current = true
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-35, -25, 0)
	stage.add_child(light)
	await process_frame
	var first_draw_ms: Variant = null
	if windowed:
		await RenderingServer.frame_post_draw
		first_draw_ms = float(Time.get_ticks_usec()) / 1000.0
	RenderingServer.force_draw(false)
	await process_frame
	var triangles := _triangle_count(model)
	var draw_calls: Variant = null
	var draw_calls_note := "Unavailable: the measurement run used Godot headless mode."
	var primitives: Variant = null
	var frame_metrics := {}
	if not DisplayServer.get_name().to_lower().contains("headless"):
		draw_calls = Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		primitives = Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		draw_calls_note = "RenderingServer performance monitors sampled once per frame."
		if windowed:
			frame_metrics["idle"] = await _capture_phase(camera, center, distance, false, 10.0)
			frame_metrics["orbiting"] = await _capture_phase(camera, center, distance, true, 10.0)
	var output := {
		"package": String(result.manifest.get("name", folder.get_file())),
		"folder": folder,
		"load_time_ms": float(load_usec) / 1000.0,
		"engine_first_model_frame_ms": first_draw_ms,
		"viewport_size": str(root.get_visible_rect().size),
		"triangles": triangles,
		"draw_calls": draw_calls,
		"primitives": primitives,
		"draw_calls_note": draw_calls_note,
		"frame_metrics": frame_metrics,
		"renderer": RenderingServer.get_current_rendering_method(),
		"rendering_driver": RenderingServer.get_current_rendering_driver_name(),
		"video_adapter_name": RenderingServer.get_video_adapter_name(),
		"video_adapter_vendor": RenderingServer.get_video_adapter_vendor(),
		"video_adapter_api_version": RenderingServer.get_video_adapter_api_version(),
		"display_server": DisplayServer.get_name(),
		"vsync_mode": DisplayServer.window_get_vsync_mode() if windowed else null,
		"engine_max_fps": Engine.max_fps,
		"godot_memory_monitor_bytes": Performance.get_monitor(Performance.MEMORY_STATIC),
		"process_memory_bytes": null,
		"process_memory_note": "Godot's Performance monitor does not expose OS process RSS/private bytes; its static allocator counter is reported instead.",
		"godot_allocator_memory_bytes": memory_after_load,
		"godot_allocator_memory_delta_bytes": memory_after_load - memory_before,
		"godot_allocator_peak_memory_bytes": memory_peak_after_load
	}
	print("MEASURE_JSON:" + JSON.stringify(output))
	quit(0)


func _capture_phase(camera: Camera3D, center: Vector3, distance: float, orbit: bool, duration_seconds: float) -> Dictionary:
	var frame_intervals: Array[float] = []
	var process_times: Array[float] = []
	var draw_calls: Array[float] = []
	var primitives: Array[float] = []
	var memory_static: Array[float] = []
	var phase_start := Time.get_ticks_usec()
	var last_frame := phase_start
	while float(Time.get_ticks_usec() - phase_start) < duration_seconds * 1000000.0:
		if orbit:
			var angle := float(Time.get_ticks_usec() - phase_start) / 1000000.0 * 0.5
			var offset := Vector3(sin(angle) * distance * 0.6, distance * 0.45, cos(angle) * distance)
			camera.position = center + offset
			camera.look_at(center)
		await process_frame
		var now := Time.get_ticks_usec()
		frame_intervals.append(float(now - last_frame) / 1000.0)
		last_frame = now
		process_times.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
		draw_calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		primitives.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		memory_static.append(Performance.get_monitor(Performance.MEMORY_STATIC))
	return {
		"seconds": duration_seconds,
		"samples": frame_intervals.size(),
		"frame_interval_ms": _summarize(frame_intervals),
		"engine_process_ms": _summarize(process_times),
		"draw_calls": _summarize(draw_calls),
		"primitives": _summarize(primitives),
		"godot_static_memory_bytes": _summarize(memory_static)
	}


func _summarize(samples: Array[float]) -> Dictionary:
	if samples.is_empty():
		return {"minimum": null, "average": null, "p95": null, "maximum": null}
	var sorted := samples.duplicate()
	sorted.sort()
	var total := 0.0
	for sample in samples:
		total += sample
	var p95_index := clampi(ceili(float(sorted.size()) * 0.95) - 1, 0, sorted.size() - 1)
	return {
		"minimum": sorted[0],
		"average": total / samples.size(),
		"p95": sorted[p95_index],
		"maximum": sorted[-1]
	}


func _triangle_count(model: Node) -> int:
	var total := 0
	var pending: Array[Node] = [model]
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
			var mesh: Mesh = (node as MeshInstance3D).mesh
			for surface in mesh.get_surface_count():
				if mesh.surface_get_primitive_type(surface) != Mesh.PRIMITIVE_TRIANGLES:
					continue
				var arrays: Array = mesh.surface_get_arrays(surface)
				var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
				var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				total += indices.size() / 3 if not indices.is_empty() else vertices.size() / 3
		for child in node.get_children():
			pending.append(child)
	return total


func _model_bounds(model: Node) -> AABB:
	var found := false
	var combined := AABB()
	var pending: Array[Node] = [model]
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
			var mesh_instance := node as MeshInstance3D
			var bounds: AABB = mesh_instance.global_transform * mesh_instance.get_aabb()
			combined = bounds if not found else combined.merge(bounds)
			found = true
		for child in node.get_children():
			pending.append(child)
	return combined if found else AABB(Vector3.ZERO, Vector3.ONE)
