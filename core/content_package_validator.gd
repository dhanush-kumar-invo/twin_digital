class_name ContentPackageValidator
extends RefCounted

const COMPONENT_FIELDS := ["id", "name", "node_path", "parent_id", "kind", "description", "source"]
const MANIFEST_FIELDS := ["name", "version", "source", "licence", "approver"]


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
		errors.append_array(validate_components_data(components_read.value).errors)
	if not errors.is_empty():
		return _result(errors)

	return {
		"valid": true,
		"errors": [],
		"folder": folder_path,
		"model_path": model_path,
		"manifest": manifest_read.value,
		"components": components_read.value.components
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
		if field != "schema_version" and field != "components":
			errors.append("components.json.%s: unknown field." % field)
	return _result(errors)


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

		for field in ["id", "name", "node_path", "parent_id", "kind", "source"]:
			if not component.has(field):
				continue
			if typeof(component[field]) != TYPE_STRING:
				errors.append("%s.%s: expected a string, got %s." % [location, field, _type_name(component[field])])
			elif String(component[field]).strip_edges().is_empty():
				errors.append("%s.%s: must not be empty." % [location, field])

		if component.has("description") and typeof(component.description) != TYPE_STRING:
			errors.append("%s.description: expected a string, got %s." % [location, _type_name(component.description)])
		if component.has("kind") and typeof(component.kind) == TYPE_STRING and not ["assembly", "part", "helper"].has(component.kind):
			errors.append("%s.kind: expected one of assembly, part, helper; got '%s'." % [location, component.kind])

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
