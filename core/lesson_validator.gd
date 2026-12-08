class_name LessonValidator
extends RefCounted

const LESSON_FIELDS := ["id", "title", "steps", "next_lesson_id", "module_order", "objective", "video_path"]
const STEP_FIELDS := ["component_id", "media_path", "narration_text", "source_url", "approver", "approval_date"]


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
		if lesson.has("objective") and typeof(lesson.objective) != TYPE_STRING:
			errors.append("%s.objective: expected a string." % location)
		if lesson.has("module_order"):
			var order: Variant = lesson.module_order
			if (typeof(order) != TYPE_INT and typeof(order) != TYPE_FLOAT) or float(order) < 1 or floor(float(order)) != float(order):
				errors.append("%s.module_order: expected a positive integer." % location)
		if lesson.has("video_path") and (typeof(lesson.video_path) != TYPE_STRING or not _is_safe_relative_path(String(lesson.video_path)) or not String(lesson.video_path).ends_with(".ogv")):
			errors.append("%s.video_path: expected a safe relative .ogv path." % location)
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
			if step.has("narration_text") or step.has("source_url") or step.has("approver") or step.has("approval_date"):
				for field in ["narration_text", "source_url", "approver", "approval_date"]:
					var value: Variant = step.get(field)
					if typeof(value) != TYPE_STRING or String(value).strip_edges().is_empty():
						errors.append("%s.%s: expected non-empty approval metadata." % [step_location, field])
				if not _valid_approval_date(str(step.get("approval_date", ""))):
					errors.append("%s.approval_date: expected a real YYYY-MM-DD date." % step_location)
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

func _valid_approval_date(value: String) -> bool:
	var pattern := RegEx.new()
	pattern.compile("^[0-9]{4}-[0-9]{2}-[0-9]{2}$")
	if pattern.search(value) == null:
		return false
	var fields := value.split("-")
	var year := int(fields[0])
	var month := int(fields[1])
	var day := int(fields[2])
	if year == 0 or month < 1 or month > 12:
		return false
	var days := [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	if year % 4 == 0 and (year % 100 != 0 or year % 400 == 0):
		days[1] = 29
	return day >= 1 and day <= days[month - 1]
