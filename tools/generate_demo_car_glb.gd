extends SceneTree

const OUTPUT_PATH := "res://content/demo-car/model.glb"

var _binary := PackedByteArray()
var _buffer_views: Array[Dictionary] = []
var _accessors: Array[Dictionary] = []
var _meshes: Array[Dictionary] = []


func _initialize() -> void:
	var materials := [
		{"name": "Demo blue", "pbrMetallicRoughness": {"baseColorFactor": [0.10, 0.36, 0.72, 1.0], "metallicFactor": 0.1, "roughnessFactor": 0.65}},
		{"name": "Demo glass tint", "pbrMetallicRoughness": {"baseColorFactor": [0.20, 0.62, 0.78, 1.0], "metallicFactor": 0.0, "roughnessFactor": 0.4}},
		{"name": "Demo tire", "pbrMetallicRoughness": {"baseColorFactor": [0.055, 0.06, 0.07, 1.0], "metallicFactor": 0.0, "roughnessFactor": 0.95}}
	]
	var body_mesh := _add_box("Demo body mesh", Vector3(1.8, 0.55, 4.2), 0)
	var cabin_mesh := _add_box("Demo cabin mesh", Vector3(1.45, 0.95, 2.1), 1)
	var wheel_mesh := _add_wheel("Demo wheel mesh", 0.42, 0.24, 20, 2)
	var nodes: Array[Dictionary] = [
		{"name": "Generic Demo Car", "children": [1, 2, 3, 4, 5, 6]},
		{"name": "Body", "mesh": body_mesh, "translation": [0, 0.8, 0]},
		{"name": "Cabin", "mesh": cabin_mesh, "translation": [0, 1.5, 0.1]}
	]
	var wheel_rotation := [0.0, 0.0, sqrt(0.5), sqrt(0.5)]
	for wheel_spec in [
		["Wheel front left", -0.9, -1.25],
		["Wheel front right", 0.9, -1.25],
		["Wheel rear left", -0.9, 1.25],
		["Wheel rear right", 0.9, 1.25]
	]:
		nodes.append({
			"name": wheel_spec[0],
			"mesh": wheel_mesh,
			"translation": [wheel_spec[1], 0.42, wheel_spec[2]],
			"rotation": wheel_rotation
		})

	var gltf_document := {
		"asset": {"version": "2.0", "generator": "Project-created generic demo car mesh"},
		"scene": 0,
		"scenes": [{"nodes": [0]}],
		"nodes": nodes,
		"meshes": _meshes,
		"materials": materials,
		"buffers": [{"byteLength": _binary.size()}],
		"bufferViews": _buffer_views,
		"accessors": _accessors
	}
	var json_chunk := JSON.stringify(gltf_document).to_utf8_buffer()
	while json_chunk.size() % 4 != 0:
		json_chunk.append(32)

	var glb := PackedByteArray()
	_append_u32(glb, 0x46546C67)
	_append_u32(glb, 2)
	_append_u32(glb, 12 + 8 + json_chunk.size() + 8 + _binary.size())
	_append_u32(glb, json_chunk.size())
	glb.append_array("JSON".to_utf8_buffer())
	glb.append_array(json_chunk)
	_append_u32(glb, _binary.size())
	glb.append_array(PackedByteArray([66, 73, 78, 0]))
	glb.append_array(_binary)

	var output_absolute := ProjectSettings.globalize_path(OUTPUT_PATH)
	var file := FileAccess.open(output_absolute, FileAccess.WRITE)
	if file == null:
		push_error("Could not write demo model at %s (error %d)." % [output_absolute, FileAccess.get_open_error()])
		quit(1)
		return
	file.store_buffer(glb)
	print("Wrote %s (%d bytes)." % [output_absolute, glb.size()])
	quit(0)


func _add_box(mesh_name: String, size: Vector3, material_index: int) -> int:
	var x := size.x / 2.0
	var y := size.y / 2.0
	var z := size.z / 2.0
	var vertices: Array[Vector3] = [
		Vector3(-x, -y, -z), Vector3(x, -y, -z), Vector3(x, y, -z), Vector3(-x, y, -z),
		Vector3(-x, -y, z), Vector3(x, -y, z), Vector3(x, y, z), Vector3(-x, y, z)
	]
	var indices: Array[int] = [
		0, 2, 1, 0, 3, 2, 4, 5, 6, 4, 6, 7,
		0, 1, 5, 0, 5, 4, 3, 7, 6, 3, 6, 2,
		0, 4, 7, 0, 7, 3, 1, 2, 6, 1, 6, 5
	]
	return _add_mesh(mesh_name, vertices, indices, material_index)


func _add_wheel(mesh_name: String, radius: float, width: float, sides: int, material_index: int) -> int:
	var vertices: Array[Vector3] = []
	for axis_x in [-width / 2.0, width / 2.0]:
		for side in sides:
			var angle := TAU * float(side) / float(sides)
			vertices.append(Vector3(axis_x, radius * cos(angle), radius * sin(angle)))
	var left_center := vertices.size()
	vertices.append(Vector3(-width / 2.0, 0, 0))
	var right_center := vertices.size()
	vertices.append(Vector3(width / 2.0, 0, 0))
	var indices: Array[int] = []
	for side in sides:
		var next := (side + 1) % sides
		indices.append_array([side, next, sides + next, side, sides + next, sides + side])
		indices.append_array([left_center, next, side, right_center, sides + side, sides + next])
	return _add_mesh(mesh_name, vertices, indices, material_index)


func _add_mesh(mesh_name: String, vertices: Array[Vector3], indices: Array[int], material_index: int) -> int:
	var vertex_offset := _binary.size()
	var bounds_min := Vector3(INF, INF, INF)
	var bounds_max := Vector3(-INF, -INF, -INF)
	for vertex in vertices:
		_append_float(_binary, vertex.x)
		_append_float(_binary, vertex.y)
		_append_float(_binary, vertex.z)
		bounds_min = bounds_min.min(vertex)
		bounds_max = bounds_max.max(vertex)
	_buffer_views.append({"buffer": 0, "byteOffset": vertex_offset, "byteLength": _binary.size() - vertex_offset, "target": 34962})
	var position_view := _buffer_views.size() - 1
	_accessors.append({
		"bufferView": position_view,
		"componentType": 5126,
		"count": vertices.size(),
		"type": "VEC3",
		"min": [bounds_min.x, bounds_min.y, bounds_min.z],
		"max": [bounds_max.x, bounds_max.y, bounds_max.z]
	})
	var position_accessor := _accessors.size() - 1

	var index_offset := _binary.size()
	for index in indices:
		_append_u32(_binary, index)
	_buffer_views.append({"buffer": 0, "byteOffset": index_offset, "byteLength": _binary.size() - index_offset, "target": 34963})
	var index_view := _buffer_views.size() - 1
	_accessors.append({"bufferView": index_view, "componentType": 5125, "count": indices.size(), "type": "SCALAR", "min": [0], "max": [vertices.size() - 1]})
	var index_accessor := _accessors.size() - 1
	_meshes.append({
		"name": mesh_name,
		"primitives": [{"attributes": {"POSITION": position_accessor}, "indices": index_accessor, "material": material_index}]
	})
	return _meshes.size() - 1


func _append_float(target: PackedByteArray, value: float) -> void:
	var offset := target.size()
	target.resize(offset + 4)
	target.encode_float(offset, value)


func _append_u32(target: PackedByteArray, value: int) -> void:
	var offset := target.size()
	target.resize(offset + 4)
	target.encode_u32(offset, value)
