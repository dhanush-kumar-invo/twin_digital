class_name LessonValidator
extends RefCounted

const LESSON_FIELDS := ["id", "title", "steps", "next_lesson_id"]
const STEP_FIELDS := ["component_id", "media_path"]


func validate_lessons_data(data: Variant, components: Array) -> Dictionary:
	var errors: Array[String] = []
	if typeof(data) != TYPE_DICTIONARY:
		return _result(["lessons.json: expected a JSON object."])
	var schema_version: Variant = data.get("schema_version", null)
	if (typeof(schema_version) != TYPE_INT and typeof(schema_version) != TYPE_FLOAT) or not is_equal_approx(float(schema_version), 1.0):
		errors.append("lessons.json.schema_version: expected integer 1.")
	if typeof(data.get("lessons", null)) != TYPE_ARRAY:
		errors.append("lessons.json.lessons: expected an array.")
		return _result(errors)
	for field in data.keys():
		if not ["schema_version", "lessons"].has(field):
			errors.append("lessons.json.%s: unknown field." % field)

	var component_ids: Dictionary = {}
	for component in components:
		if typeof(component) == TYPE_DICTIONARY:
			component_ids[String(component.get("id", ""))] = true
	var lesson_indexes: Dictionary = {}
	var lessons: Array = data.lessons
	for index in lessons.size():
		var lesson: Variant = lessons[index]
		var location := "lessons.json.lessons[%d]" % index
		if typeof(lesson) != TYPE_DICTIONARY:
			errors.append("%s: expected an object." % location)
			continue
		for field in ["id", "title", "steps"]:
			if not lesson.has(field):
				errors.append("%s: missing required field '%s'." % [location, field])
		for field in lesson.keys():
			if not LESSON_FIELDS.has(field):
				errors.append("%s.%s: unknown field." % [location, field])
		var lesson_id := String(lesson.get("id", ""))
		if lesson_id.is_empty():
			errors.append("%s.id: must be a non-empty string." % location)
		elif lesson_indexes.has(lesson_id):
			errors.append("%s.id: duplicate lesson id '%s' (first used at lessons[%d])." % [location, lesson_id, lesson_indexes[lesson_id]])
		else:
			lesson_indexes[lesson_id] = index
		if lesson.has("id") and typeof(lesson.id) != TYPE_STRING:
			errors.append("%s.id: expected a string." % location)
		elif not lesson_id.is_empty():
			var id_regex := RegEx.new()
			id_regex.compile("^[A-Za-z0-9][A-Za-z0-9._-]*$")
			if id_regex.search(lesson_id) == null:
				errors.append("%s.id: '%s' contains unsupported characters." % [location, lesson_id])
		if lesson.has("title") and (typeof(lesson.title) != TYPE_STRING or String(lesson.title).strip_edges().is_empty()):
			errors.append("%s.title: expected a non-empty string." % location)
		if lesson.has("next_lesson_id") and typeof(lesson.next_lesson_id) != TYPE_STRING:
			errors.append("%s.next_lesson_id: expected a string." % location)
		if typeof(lesson.get("steps", null)) != TYPE_ARRAY:
			errors.append("%s.steps: expected an array." % location)
			continue
		if lesson.steps.is_empty():
			errors.append("%s.steps: expected at least one step." % location)
		for step_index in lesson.steps.size():
			var step: Variant = lesson.steps[step_index]
			var step_location := "%s.steps[%d]" % [location, step_index]
			if typeof(step) != TYPE_DICTIONARY:
				errors.append("%s: expected an object." % step_location)
				continue
			if not step.has("component_id"):
				errors.append("%s: missing required field 'component_id'." % step_location)
			elif typeof(step.component_id) != TYPE_STRING or String(step.component_id).is_empty():
				errors.append("%s.component_id: expected a non-empty string." % step_location)
			elif not component_ids.has(String(step.component_id)):
				errors.append("%s.component_id: unknown component id '%s'." % [step_location, step.component_id])
			for field in step.keys():
				if not STEP_FIELDS.has(field):
					errors.append("%s.%s: unknown field." % [step_location, field])
			if step.has("media_path"):
				if typeof(step.media_path) != TYPE_STRING:
					errors.append("%s.media_path: expected a string." % step_location)
				elif not String(step.media_path).is_empty() and not _is_safe_relative_path(String(step.media_path)):
					errors.append("%s.media_path: expected a safe relative package path." % step_location)
				# Reserved metadata only: the viewer does not load or play media.

	for lesson in lessons:
		if typeof(lesson) != TYPE_DICTIONARY or not lesson.has("next_lesson_id") or typeof(lesson.next_lesson_id) != TYPE_STRING:
			continue
		var next_id := String(lesson.next_lesson_id)
		if not next_id.is_empty() and not lesson_indexes.has(next_id):
			errors.append("lessons.json lesson '%s': next_lesson_id '%s' does not exist." % [String(lesson.get("id", "")), next_id])
	return _result(errors)


func _is_safe_relative_path(path: String) -> bool:
	var normalized := path.replace("\\", "/")
	if normalized.is_absolute_path() or normalized.contains(":"):
		return false
	for segment in normalized.split("/"):
		if segment == ".." or segment.is_empty():
			return false
	return true


func _result(errors: Array[String]) -> Dictionary:
	return {"valid": errors.is_empty(), "errors": errors}
