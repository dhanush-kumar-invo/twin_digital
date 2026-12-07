class_name ContentPackageValidator
extends RefCounted

const COMPONENT_FIELDS := ["id", "name", "display_name", "node_path", "parent_id", "kind", "explode", "description", "source", "source_url", "category", "reference_image", "approver", "approval_date"]
const MANIFEST_FIELDS := ["name", "version", "source", "licence", "approver", "content_status"]


func validate_package_folder(folder_path: String) -> Dictionary:
	var errors: Array[String] = []
	if folder_path.is_empty() or not folder_path.is_absolute_path():
		return _result(["Package folder must be an absolute folder path."])
	if not DirAccess.dir_exists_absolute(folder_path):
		return _result(["Package folder does not exist: %s" % folder_path])

	var model_path := folder_path.path_join("model.glb")
	var manifest_path := folder_path.path_join("package.json")
	var components_path := folder_path.path_join("components.json")
	if not FileAccess.file_exists(model_path):
		errors.append("Package is missing required file 'model.glb'.")

	var manifest_read := _read_json_file(manifest_path, "package.json")
	var components_read := _read_json_file(components_path, "components.json")
	errors.append_array(manifest_read.errors)
	errors.append_array(components_read.errors)
	if manifest_read.ok:
		errors.append_array(validate_manifest_data(manifest_read.value).errors)
	if components_read.ok:
		var component_validation := validate_components_data(components_read.value)
		errors.append_array(component_validation.errors)
		if component_validation.valid:
			for index in components_read.value.components.size():
				var component: Dictionary = components_read.value.components[index]
				var image_path := String(component.get("reference_image", ""))
				if not image_path.is_empty() and not FileAccess.file_exists(folder_path.path_join(image_path)):
					errors.append("components.json.components[%d].reference_image: file does not exist in package: '%s'." % [index, image_path])
	if not errors.is_empty():
		return _result(errors)

	return {
		"valid": true,
		"errors": [],
		"folder": folder_path,
		"model_path": model_path,
		"manifest": manifest_read.value,
		"components": components_read.value.components,
		"focus_groups": components_read.value.get("focus_groups", [])
	}


func validate_manifest_data(data: Variant) -> Dictionary:
	var errors: Array[String] = []
	if typeof(data) != TYPE_DICTIONARY:
		return _result(["package.json: expected a JSON object, got %s." % _type_name(data)])

	for field in MANIFEST_FIELDS:
		if not data.has(field):
			errors.append("package.json: missing required field '%s'." % field)
			continue
		if typeof(data[field]) != TYPE_STRING:
			errors.append("package.json.%s: expected a string, got %s." % [field, _type_name(data[field])])
		elif field != "approver" and String(data[field]).strip_edges().is_empty():
			errors.append("package.json.%s: must not be empty." % field)

	for field in data.keys():
		if not MANIFEST_FIELDS.has(field):
			errors.append("package.json.%s: unknown field." % field)
	if data.has("content_status") and typeof(data.content_status) == TYPE_STRING and not ["demo", "customer_approved", "unapproved"].has(data.content_status):
		errors.append("package.json.content_status: expected demo, customer_approved, or unapproved; got '%s'." % data.content_status)
	return _result(errors)


func validate_focus_groups_data(data: Variant, components: Array) -> Dictionary:
	var errors: Array[String] = []
	if typeof(data) != TYPE_DICTIONARY:
		return _result(["components.json: expected a JSON object, got %s." % _type_name(data)])
	if not data.has("focus_groups"):
		return _result(errors)
	if typeof(data.focus_groups) != TYPE_ARRAY:
		return _result(["components.json.focus_groups: expected an array, got %s." % _type_name(data.focus_groups)])
	var known_ids: Dictionary = {}
	for component in components:
		if typeof(component) == TYPE_DICTIONARY and typeof(component.get("id")) == TYPE_STRING:
			known_ids[String(component.id)] = true
	var group_ids: Dictionary = {}
	for index in data.focus_groups.size():
		var group: Variant = data.focus_groups[index]
		var location := "components.json.focus_groups[%d]" % index
		if typeof(group) != TYPE_DICTIONARY:
			errors.append("%s: expected an object, got %s." % [location, _type_name(group)])
			continue
		for field in ["id", "label", "component_ids"]:
			if not group.has(field):
				errors.append("%s: missing required field '%s'." % [location, field])
		for field in group.keys():
			if not ["id", "label", "component_ids"].has(field):
				errors.append("%s.%s: unknown field." % [location, field])
		if typeof(group.get("id")) != TYPE_STRING or String(group.get("id", "")).strip_edges().is_empty():
			errors.append("%s.id: expected a non-empty string." % location)
		else:
			var group_id := String(group.id)
			if group_ids.has(group_id):
				errors.append("%s.id: duplicate focus group id '%s'." % [location, group_id])
			group_ids[group_id] = true
		if typeof(group.get("label")) != TYPE_STRING or String(group.get("label", "")).strip_edges().is_empty():
			errors.append("%s.label: expected a non-empty string." % location)
		if typeof(group.get("component_ids")) != TYPE_ARRAY:
			errors.append("%s.component_ids: expected an array, got %s." % [location, _type_name(group.get("component_ids"))])
			continue
		var seen_component_ids: Dictionary = {}
		for component_id in group.component_ids:
			if typeof(component_id) != TYPE_STRING or String(component_id).is_empty():
				errors.append("%s.component_ids: each ID must be a non-empty string." % location)
			elif not known_ids.has(String(component_id)):
				errors.append("%s.component_ids: unknown component ID '%s'." % [location, component_id])
			elif seen_component_ids.has(String(component_id)):
				errors.append("%s.component_ids: duplicate component ID '%s'." % [location, component_id])
			seen_component_ids[String(component_id)] = true
	return _result(errors)


func validate_components_data(data: Variant) -> Dictionary:
	var errors: Array[String] = []
	if typeof(data) != TYPE_DICTIONARY:
		return _result(["components.json: expected a JSON object, got %s." % _type_name(data)])
	if not data.has("schema_version"):
		errors.append("components.json: missing required field 'schema_version'.")
	elif typeof(data.schema_version) != TYPE_INT and typeof(data.schema_version) != TYPE_FLOAT:
		errors.append("components.json.schema_version: expected an integer, got %s." % _type_name(data.schema_version))
	elif not is_equal_approx(float(data.schema_version), round(float(data.schema_version))):
		errors.append("components.json.schema_version: expected a whole number, got %s." % data.schema_version)
	elif int(data.schema_version) != 1:
		errors.append("components.json.schema_version: unsupported version %s; expected 1." % data.schema_version)
	if not data.has("components"):
		errors.append("components.json: missing required field 'components'.")
	elif typeof(data.components) != TYPE_ARRAY:
		errors.append("components.json.components: expected an array, got %s." % _type_name(data.components))
	else:
		_validate_component_entries(data.components, errors)

	for field in data.keys():
		if field != "schema_version" and field != "components" and field != "focus_groups":
			errors.append("components.json.%s: unknown field." % field)
	if data.has("focus_groups") and typeof(data.get("components")) == TYPE_ARRAY:
		errors.append_array(validate_focus_groups_data(data, data.components).errors)
	return _result(errors)


func validate_component_structure(model_root: Node, entries: Array) -> Dictionary:
	var errors: Array[String] = []
	for index in entries.size():
		var entry: Dictionary = entries[index]
		var node := model_root.get_node_or_null(NodePath(String(entry.get("node_path", ""))))
		if node == null:
			continue
		var expected_kind := classify_component_node(node)
		var actual_kind := String(entry.get("kind", ""))
		if actual_kind != expected_kind:
			errors.append("components.json.components[%d].kind: '%s' does not match model structure; expected '%s'." % [index, actual_kind, expected_kind])
	return _result(errors)


static func classify_component_node(node: Node) -> String:
	if _count_mesh_descendants(node) >= 2 or node.get_child_count() >= 2:
		return "assembly"
	if _node_has_mesh(node):
		return "part"
	return "helper"


static func _count_mesh_descendants(node: Node) -> int:
	var count := 1 if _node_has_mesh(node) else 0
	for child in node.get_children():
		count += _count_mesh_descendants(child)
	return count


static func _node_has_mesh(node: Node) -> bool:
	return node is MeshInstance3D and (node as MeshInstance3D).mesh != null


func _validate_component_entries(entries: Array, errors: Array[String]) -> void:
	var first_index_by_id: Dictionary = {}
	for index in entries.size():
		var component: Variant = entries[index]
		var location := "components.json.components[%d]" % index
		if typeof(component) != TYPE_DICTIONARY:
			errors.append("%s: expected an object, got %s." % [location, _type_name(component)])
			continue

		for required_field in ["id", "name", "node_path", "kind"]:
			if not component.has(required_field):
				errors.append("%s: missing required field '%s'." % [location, required_field])

		for field in ["id", "name", "display_name", "node_path", "parent_id", "kind", "source", "source_url", "category", "reference_image", "approver", "approval_date"]:
			if not component.has(field):
				continue
			if typeof(component[field]) != TYPE_STRING:
				errors.append("%s.%s: expected a string, got %s." % [location, field, _type_name(component[field])])
			elif not ["approver", "approval_date"].has(field) and String(component[field]).strip_edges().is_empty():
				errors.append("%s.%s: must not be empty." % [location, field])
		if component.has("reference_image") and typeof(component.reference_image) == TYPE_STRING and not _is_safe_relative_path(String(component.reference_image)):
			errors.append("%s.reference_image: expected a safe relative path inside the package." % location)
		if component.has("source_url") and typeof(component.source_url) == TYPE_STRING and not _is_absolute_uri(String(component.source_url)):
			errors.append("%s.source_url: expected an absolute URI." % location)
		if component.has("approval_date") and typeof(component.approval_date) == TYPE_STRING and not String(component.approval_date).is_empty():
			var date_regex := RegEx.new()
			date_regex.compile("^\\d{4}-\\d{2}-\\d{2}$")
			if date_regex.search(String(component.approval_date)) == null:
				errors.append("%s.approval_date: expected YYYY-MM-DD." % location)

		if component.has("description") and typeof(component.description) != TYPE_STRING:
			errors.append("%s.description: expected a string, got %s." % [location, _type_name(component.description)])
		if component.has("kind") and typeof(component.kind) == TYPE_STRING and not ["assembly", "part", "helper"].has(component.kind):
			errors.append("%s.kind: expected one of assembly, part, helper; got '%s'." % [location, component.kind])
		if component.has("explode"):
			_validate_explode_field(component, location, errors)

		if component.has("id") and typeof(component.id) == TYPE_STRING:
			var component_id := String(component.id)
			if not component_id.is_empty():
				var id_regex := RegEx.new()
				id_regex.compile("^[A-Za-z0-9][A-Za-z0-9._-]*$")
				if id_regex.search(component_id) == null:
					errors.append("%s.id: '%s' contains unsupported characters." % [location, component_id])
				if first_index_by_id.has(component_id):
					errors.append("%s.id: duplicate id '%s' (first used at components[%d])." % [location, component_id, first_index_by_id[component_id]])
				else:
					first_index_by_id[component_id] = index

		for field in component.keys():
			if not COMPONENT_FIELDS.has(field):
				errors.append("%s.%s: unknown field." % [location, field])


func _validate_explode_field(component: Dictionary, location: String, errors: Array[String]) -> void:
	var explode: Variant = component.explode
	if typeof(explode) != TYPE_DICTIONARY:
		errors.append("%s.explode: expected an object, got %s." % [location, _type_name(explode)])
		return
	if String(component.get("kind", "")) != "assembly":
		errors.append("%s.explode: allowed only for an assembly." % location)
	for field in ["direction", "distance"]:
		if not explode.has(field):
			errors.append("%s.explode: missing required field '%s'." % [location, field])
	for field in explode.keys():
		if not ["direction", "distance"].has(field):
			errors.append("%s.explode.%s: unknown field." % [location, field])
	var direction: Variant = explode.get("direction", null)
	if typeof(direction) != TYPE_ARRAY:
		errors.append("%s.explode.direction: expected an array of 3 numbers." % location)
	elif direction.size() != 3:
		errors.append("%s.explode.direction: expected exactly 3 numbers." % location)
	else:
		var vector := Vector3.ZERO
		var valid_numbers := true
		for index in 3:
			var value: Variant = direction[index]
			if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
				valid_numbers = false
			else:
				vector[index] = float(value)
		if not valid_numbers:
			errors.append("%s.explode.direction: each vector value must be a number." % location)
		elif vector.length_squared() < 0.000001:
			errors.append("%s.explode.direction: vector must not be zero." % location)
	var distance: Variant = explode.get("distance", null)
	if typeof(distance) != TYPE_INT and typeof(distance) != TYPE_FLOAT:
		errors.append("%s.explode.distance: expected a number, got %s." % [location, _type_name(distance)])
	elif float(distance) <= 0.0:
		errors.append("%s.explode.distance: must be greater than zero." % location)


func _read_json_file(file_path: String, label: String) -> Dictionary:
	if not FileAccess.file_exists(file_path):
		return {"ok": false, "errors": ["Package is missing required file '%s'." % label]}
	var file := FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		return {"ok": false, "errors": ["%s: could not be opened (error %d)." % [label, FileAccess.get_open_error()]]}
	var parser := JSON.new()
	var parse_error := parser.parse(file.get_as_text())
	if parse_error != OK:
		return {
			"ok": false,
			"errors": ["%s: invalid JSON at line %d: %s" % [label, parser.get_error_line(), parser.get_error_message()]]
		}
	return {"ok": true, "errors": [], "value": parser.data}


func _result(errors: Array[String]) -> Dictionary:
	return {"valid": errors.is_empty(), "errors": errors}


func _is_safe_relative_path(path: String) -> bool:
	var normalized := path.replace("\\", "/")
	if normalized.is_absolute_path() or normalized.contains(":"):
		return false
	for segment in normalized.split("/"):
		if segment == ".." or segment.is_empty():
			return false
	return true


func _is_absolute_uri(value: String) -> bool:
	var uri_regex := RegEx.new()
	uri_regex.compile("^[A-Za-z][A-Za-z0-9+.-]*:[^\\s]+$")
	return uri_regex.search(value) != null


func _type_name(value: Variant) -> String:
	match typeof(value):
		TYPE_NIL:
			return "null"
		TYPE_BOOL:
			return "boolean"
		TYPE_INT, TYPE_FLOAT:
			return "number"
		TYPE_STRING:
			return "string"
		TYPE_ARRAY:
			return "array"
		TYPE_DICTIONARY:
			return "object"
		_:
			return "unsupported value"
