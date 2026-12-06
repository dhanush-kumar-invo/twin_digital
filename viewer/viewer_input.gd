extends Node

signal pick_ray_requested(origin: Vector3, direction: Vector3)

@export var camera_path: NodePath = NodePath("../Camera3D")

@onready var _camera: ModelCamera = get_node(camera_path) as ModelCamera
var _drag_button := MOUSE_BUTTON_NONE
var _press_position := Vector2.ZERO


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		if button.button_index == MOUSE_BUTTON_WHEEL_UP and button.pressed:
			_camera.zoom_by_factor(0.9)
		elif button.button_index == MOUSE_BUTTON_WHEEL_DOWN and button.pressed:
			_camera.zoom_by_factor(1.1)
		elif button.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_RIGHT]:
			if button.button_index == MOUSE_BUTTON_LEFT and button.pressed:
				_press_position = button.position
			_drag_button = button.button_index if button.pressed else MOUSE_BUTTON_NONE
			if button.button_index == MOUSE_BUTTON_LEFT and not button.pressed and button.position.distance_to(_press_position) < 5.0:
				var camera := get_viewport().get_camera_3d()
				if camera != null:
					var ray_origin := camera.project_ray_origin(button.position)
					pick_ray_requested.emit(ray_origin, camera.project_ray_normal(button.position))
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		if _drag_button == MOUSE_BUTTON_LEFT:
			_camera.orbit(motion.relative)
		elif _drag_button in [MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_RIGHT]:
			_camera.pan(motion.relative)
		if _drag_button != MOUSE_BUTTON_NONE:
			get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		_camera.reset_camera()
		get_viewport().set_input_as_handled()
