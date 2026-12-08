extends RefCounted

static func direction(pose: Transform3D) -> Vector3:
	return -pose.basis.z.normalized()

static func panel_point(pose: Transform3D, panel: Transform3D, size: Vector2, pixels: Vector2) -> Variant:
	var inverse := panel.affine_inverse()
	var origin := inverse * pose.origin
	var ray := inverse.basis * direction(pose)
	if ray.z >= -0.00001 or origin.z <= 0.0:
		return null
	var hit := origin - ray * (origin.z / ray.z)
	var uv := Vector2(hit.x / size.x + 0.5, 0.5 - hit.y / size.y)
	if not Rect2(Vector2.ZERO, Vector2.ONE).has_point(uv):
		return null
	return uv * pixels

static func select(manager: ComponentManager, pose: Transform3D) -> void:
	manager.pick_ray(pose.origin, direction(pose))
