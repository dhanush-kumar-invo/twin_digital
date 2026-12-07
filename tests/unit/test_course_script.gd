extends GutTest

const Parser = preload("res://tools/course_script.gd")

func _row() -> Dictionary:
	return {"scene":"S4b", "line_no":"1", "narration_text":"Fixture text", "source_url":"https://example.invalid", "source_page":"1", "approver":"Fixture", "approval_date":"2024-02-29"}

func test_approved_caption_and_srt_use_only_imported_text() -> void:
	var result := Parser.validate_rows([_row()])
	assert_eq(Parser.caption(result.lines, "S4b", 1), "Fixture text")
	assert_eq(Parser.srt(result.lines, "S4b", 1, 1.25), "1\n00:00:00,000 --> 00:00:01,250\nFixture text\n")
	assert_eq(Parser.caption(result.lines, "S5", 1), "No approved text")
	assert_eq(Parser.srt(result.lines, "S5", 1, 2), "")

func test_invalid_narration_metadata_is_rejected() -> void:
	for field in ["narration_text", "source_url", "source_page", "approver", "approval_date", "scene"]:
		var row := _row()
		row[field] = ""
		assert_true(Parser.validate_rows([row]).has("error"), field)
	var row := _row()
	row.approval_date = "2025-02-29"
	assert_true(Parser.validate_rows([row]).has("error"))
	assert_true(Parser.validate_rows([_row(), _row()]).has("error"))
