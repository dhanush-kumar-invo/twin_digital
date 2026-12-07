extends SceneTree

const LoaderScript = preload("res://core/content_package_loader.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var viewer_scene: PackedScene = load("res://scenes/viewer.tscn")
	var viewer: Node3D = viewer_scene.instantiate()
	root.add_child(viewer)
	await process_frame
	var loaded: Dictionary = LoaderScript.new().load_package(ProjectSettings.globalize_path("res://content/open-car"))
	if not loaded.ok:
		push_error("Could not load open-car for explode restore check: %s" % "\n".join(loaded.errors))
		quit(1)
		return
	var manager: ComponentManager = viewer.get_node("ComponentManager")
	manager.accept_package(loaded.model, loaded.components, loaded.folder)
	var original: Dictionary = manager._original_transforms.duplicate(true)
	manager.set_explode_amount(1.0, false)
	manager.set_explode_amount(0.0, false)
	var maximum_axis_error := 0.0
	for component_id in original:
		var actual := (manager._component_nodes[component_id] as Node3D).global_transform
		var expected: Transform3D = original[component_id]
		maximum_axis_error = maxf(maximum_axis_error, actual.origin.distance_to(expected.origin))
		maximum_axis_error = maxf(maximum_axis_error, actual.basis.x.distance_to(expected.basis.x))
		maximum_axis_error = maxf(maximum_axis_error, actual.basis.y.distance_to(expected.basis.y))
		maximum_axis_error = maxf(maximum_axis_error, actual.basis.z.distance_to(expected.basis.z))
		if actual.origin.distance_to(expected.origin) > 0.00001 \
			or actual.basis.x.distance_to(expected.basis.x) > 0.00001 \
			or actual.basis.y.distance_to(expected.basis.y) > 0.00001 \
			or actual.basis.z.distance_to(expected.basis.z) > 0.00001:
			push_error("Transform did not restore within tolerance for component '%s'." % component_id)
			quit(1)
			return
	print("PASS: restored %d mapped transforms within 0.00001 units; maximum axis error %.9f" % [original.size(), maximum_axis_error])
	viewer.queue_free()
	await process_frame
	quit(0)
