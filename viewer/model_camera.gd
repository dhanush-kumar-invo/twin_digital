class_name ModelCamera
extends Camera3D

@export var damping_rate: float = 12.0
@export var orbit_sensitivity: float = 0.008
@export var pan_sensitivity: float = 0.0015
@export var minimum_distance: float = 0.05
@export var maximum_distance: float = 10000.0

var _target := Vector3.ZERO
var _wanted_target := Vector3.ZERO
var _yaw := 0.7
var _wanted_yaw := 0.7
var _pitch := 0.45
var _wanted_pitch := 0.45
var _distance := 8.0
var _wanted_distance := 8.0
var _home_target := Vector3.ZERO
var _home_yaw := 0.7
var _home_pitch := 0.45
var _home_distance := 8.0


func _ready() -> void:
	var offset := global_position
	if offset.length_squared() > 0.001:
		_wanted_distance = clampf(offset.length(), minimum_distance, maximum_distance)
		_wanted_yaw = atan2(offset.x, offset.z)
		_wanted_pitch = atan2(offset.y, Vector2(offset.x, offset.z).length())
	_distance = _wanted_distance
	_yaw = _wanted_yaw
	_pitch = _wanted_pitch
	_home_yaw = _wanted_yaw
	_home_pitch = _wanted_pitch
	_home_distance = _wanted_distance
	_update_camera_transform()


func _process(delta: float) -> void:
	var weight := 1.0 - exp(-maxf(damping_rate, 0.01) * delta)
	_target = _target.lerp(_wanted_target, weight)
	_yaw = lerpf(_yaw, _wanted_yaw, weight)
	_pitch = lerpf(_pitch, _wanted_pitch, weight)
	_distance = lerpf(_distance, _wanted_distance, weight)
	_update_camera_transform()


func frame_node(model_root: Node3D) -> bool:
	var bounds := _model_bounds(model_root)
	return frame_bounds(bounds)


func frame_bounds(bounds: AABB) -> bool:
	if bounds.size.length_squared() <= 0.000001:
		return false
	var sphere_radius := maxf(bounds.size.length() * 0.5, 0.05)
	var half_fov := deg_to_rad(fov * 0.5)
	var fit_distance := sphere_radius / maxf(sin(half_fov), 0.05) * 1.15
	var clamped_distance := clampf(fit_distance, minimum_distance, maximum_distance)
	var center := bounds.get_center()
	_wanted_target = center
	_wanted_distance = clamped_distance
	_home_target = center
	_home_distance = clamped_distance
	_home_yaw = _wanted_yaw
	_home_pitch = _wanted_pitch
	return true


func reset_camera() -> void:
	_wanted_target = _home_target
	_wanted_yaw = _home_yaw
	_wanted_pitch = _home_pitch
	_wanted_distance = clampf(_home_distance, minimum_distance, maximum_distance)


func orbit(delta_pixels: Vector2) -> void:
	_wanted_yaw -= delta_pixels.x * orbit_sensitivity
	_wanted_pitch = clampf(_wanted_pitch - delta_pixels.y * orbit_sensitivity, -1.52, 1.52)


func pan(delta_pixels: Vector2) -> void:
	var scale := maxf(_wanted_distance * pan_sensitivity, 0.0001)
	_wanted_target += (-global_basis.x * delta_pixels.x + global_basis.y * delta_pixels.y) * scale


func zoom_by_factor(factor: float) -> void:
	if factor <= 0.0:
		return
	_wanted_distance = clampf(_wanted_distance * factor, minimum_distance, maximum_distance)


func get_model_bounds(model_root: Node3D) -> AABB:
	return _model_bounds(model_root)


func _model_bounds(model_root: Node3D) -> AABB:
	var found := false
	var combined := AABB()
	var pending: Array[Node] = [model_root]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if current is MeshInstance3D:
			var mesh_instance := current as MeshInstance3D
			if mesh_instance.mesh != null:
				var world_bounds: AABB = mesh_instance.global_transform * mesh_instance.get_aabb()
				combined = world_bounds if not found else combined.merge(world_bounds)
				found = true
		for child in current.get_children():
			pending.append(child)
	return combined if found else AABB()


func _update_camera_transform() -> void:
	var horizontal := cos(_pitch) * _distance
	var offset := Vector3(sin(_yaw) * horizontal, sin(_pitch) * _distance, cos(_yaw) * horizontal)
	global_position = _target + offset
	look_at(_target, Vector3.UP)
