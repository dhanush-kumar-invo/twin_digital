extends GutTest

const LessonValidatorScript = preload("res://core/lesson_validator.gd")

var _components := [
	{"id": "body", "name": "Body", "node_path": "Vehicle/Body", "kind": "part"},
	{"id": "wheel", "name": "Wheel", "node_path": "Vehicle/Wheel", "kind": "part"}
]


func test_valid_lessons_accept_component_steps_and_reserved_media_path() -> void:
	var result := LessonValidatorScript.new().validate_lessons_data({
		"schema_version": 1,
		"lessons": [
			{"id": "locate-body", "title": "Locate: Body", "steps": [{"component_id": "body", "media_path": "reserved/ignored.mp4"}], "next_lesson_id": "locate-wheel"},
			{"id": "locate-wheel", "title": "Locate: Wheel", "steps": [{"component_id": "wheel"}]}
		]
	}, _components)
	assert_true(result.valid, "\n".join(result.errors))


func test_missing_component_reference_fails_with_step_location() -> void:
	var result := LessonValidatorScript.new().validate_lessons_data({
		"schema_version": 1,
		"lessons": [{"id": "lesson-a", "title": "Locate: unknown", "steps": [{"component_id": "unknown"}]}]
	}, _components)
	assert_false(result.valid)
	assert_string_contains("\n".join(result.errors), "lessons[0].steps[0].component_id: unknown component id 'unknown'")


func test_duplicate_lesson_ids_fail_with_both_locations() -> void:
	var result := LessonValidatorScript.new().validate_lessons_data({
		"schema_version": 1,
		"lessons": [
			{"id": "same", "title": "First", "steps": [{"component_id": "body"}]},
			{"id": "same", "title": "Second", "steps": [{"component_id": "wheel"}]}
		]
	}, _components)
	assert_false(result.valid)
	assert_string_contains("\n".join(result.errors), "duplicate lesson id 'same'")


func test_unknown_next_lesson_id_fails_clearly() -> void:
	var result := LessonValidatorScript.new().validate_lessons_data({
		"schema_version": 1,
		"lessons": [{"id": "lesson-a", "title": "First", "steps": [{"component_id": "body"}], "next_lesson_id": "missing"}]
	}, _components)
	assert_false(result.valid)
	assert_string_contains("\n".join(result.errors), "next_lesson_id 'missing' does not exist")


func test_unsafe_reserved_media_path_is_rejected_without_loading_media() -> void:
	var result := LessonValidatorScript.new().validate_lessons_data({
		"schema_version": 1,
		"lessons": [{"id": "lesson-a", "title": "Locate: Body", "steps": [{"component_id": "body", "media_path": "../outside.mp4"}]}]
	}, _components)
	assert_false(result.valid)
	assert_string_contains("\n".join(result.errors), "media_path: expected a safe relative package path")
