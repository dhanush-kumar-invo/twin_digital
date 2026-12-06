extends GutTest

const CameraScript = preload("res://viewer/model_camera.gd")


func _make_camera_and_box() -> Array:
	var root := Node3D.new()
	var camera = CameraScript.new()
	var model := Node3D.new()
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(4.0, 2.0, 6.0)
	mesh.mesh = box
	mesh.position = Vector3(2.0, 1.0, -3.0)
	model.add_child(mesh)
	root.add_child(model)
	root.add_child(camera)
	add_child_autofree(root)
	return [camera, model]


func test_framing_centers_model_and_fits_bounding_box() -> void:
	var setup := _make_camera_and_box()
	var camera = setup[0]
	var model: Node3D = setup[1]
	var bounds: AABB = camera.get_model_bounds(model)
	assert_true(camera.frame_node(model))
	assert_true(bounds.size.x >= 4.0)
	assert_almost_eq(camera._home_target.x, 2.0, 0.01)
	assert_almost_eq(camera._home_target.y, 1.0, 0.01)
	assert_almost_eq(camera._home_target.z, -3.0, 0.01)
	assert_true(camera._home_distance > bounds.size.length() * 0.5)


func test_reset_restores_framed_camera_pose() -> void:
	var setup := _make_camera_and_box()
	var camera = setup[0]
	var model: Node3D = setup[1]
	camera.frame_node(model)
	var home_target: Vector3 = camera._home_target
	var home_distance: float = camera._home_distance
	camera.orbit(Vector2(120.0, -80.0))
	camera.pan(Vector2(35.0, 40.0))
	camera.zoom_by_factor(0.4)
	camera.reset_camera()
	assert_eq(camera._wanted_target, home_target)
	assert_almost_eq(camera._wanted_distance, home_distance, 0.001)


func test_zoom_clamps_to_configured_limits() -> void:
	var setup := _make_camera_and_box()
	var camera = setup[0]
	var model: Node3D = setup[1]
	camera.minimum_distance = 0.25
	camera.maximum_distance = 50.0
	camera.frame_node(model)
	camera.zoom_by_factor(0.00001)
	assert_almost_eq(camera._wanted_distance, 0.25, 0.0001)
	camera.zoom_by_factor(10000.0)
	assert_almost_eq(camera._wanted_distance, 50.0, 0.001)


func test_orbit_and_pan_update_camera_targets_with_damping() -> void:
	var setup := _make_camera_and_box()
	var camera = setup[0]
	var model: Node3D = setup[1]
	camera.frame_node(model)
	var starting_position: Vector3 = camera.global_position
	camera.orbit(Vector2(45.0, 20.0))
	camera.pan(Vector2(10.0, 5.0))
	assert_ne(camera._wanted_yaw, camera._yaw)
	assert_ne(camera._wanted_target, camera._target)
	camera._process(0.01)
	assert_ne(camera.global_position, starting_position)


func test_separate_input_script_routes_camera_controls() -> void:
	var viewer: Node3D = (load("res://scenes/viewer.tscn") as PackedScene).instantiate()
	add_child_autofree(viewer)
	var camera: ModelCamera = viewer.get_node("Camera3D")
	var camera_input: Node = viewer.get_node("ViewerInput")
	var yaw_before: float = camera._wanted_yaw
	var left_down := InputEventMouseButton.new()
	left_down.button_index = MOUSE_BUTTON_LEFT
	left_down.pressed = true
	camera_input._unhandled_input(left_down)
	var motion := InputEventMouseMotion.new()
	motion.relative = Vector2(40.0, 15.0)
	camera_input._unhandled_input(motion)
	assert_ne(camera._wanted_yaw, yaw_before)
	var left_up := InputEventMouseButton.new()
	left_up.button_index = MOUSE_BUTTON_LEFT
	left_up.pressed = false
	camera_input._unhandled_input(left_up)
	var distance_before: float = camera._wanted_distance
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel.pressed = true
	camera_input._unhandled_input(wheel)
	assert_true(camera._wanted_distance < distance_before)
	var reset := InputEventKey.new()
	reset.keycode = KEY_R
	reset.pressed = true
	camera_input._unhandled_input(reset)
	assert_almost_eq(camera._wanted_distance, camera._home_distance, 0.001)
