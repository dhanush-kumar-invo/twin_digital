extends RefCounted

const COLUMNS := ["scene", "line_no", "narration_text", "source_url", "source_page", "approver", "approval_date"]
const SCENES := ["S1", "S2", "S3", "S4", "S4b", "S5", "S6", "S7", "S8", "S9"]

static func read_csv(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"error": "Could not open course CSV: " + path}
	if Array(file.get_csv_line()) != COLUMNS:
		return {"error": "Course CSV columns do not match the expected header."}
	var rows: Array = []
	while file.get_position() < file.get_length():
		var values := file.get_csv_line()
		if values.size() == 1 and values[0].strip_edges().is_empty():
			continue
		if values.size() != COLUMNS.size():
			return {"error": "Course CSV row has the wrong column count."}
		var row := {}
		for index in COLUMNS.size():
			row[COLUMNS[index]] = values[index].strip_edges()
		rows.append(row)
	return validate_rows(rows)

static func validate_rows(rows: Array) -> Dictionary:
	var approved := {}
	var validator := LessonValidator.new()
	for index in rows.size():
		var row: Dictionary = rows[index]
		var label := "Row %d: " % (index + 2)
		var scene := str(row.get("scene", ""))
		if not SCENES.has(scene):
			return {"error": label + "unknown scene"}
		var line := str(row.get("line_no", ""))
		if not line.is_valid_int() or int(line) < 1:
			return {"error": label + "line_no must be a positive integer"}
		for field in ["narration_text", "source_url", "source_page", "approver"]:
			if str(row.get(field, "")).strip_edges().is_empty():
				return {"error": label + field + " is required"}
		if not validator._valid_approval_date(str(row.get("approval_date", ""))):
			return {"error": label + "approval_date must be a real YYYY-MM-DD date"}
		var key := "%s:%d" % [scene, int(line)]
		if approved.has(key):
			return {"error": label + "duplicate scene and line_no"}
		approved[key] = row.duplicate()
	return {"lines": approved}

static func caption(lines: Dictionary, scene: String, line: int) -> String:
	return str(lines.get("%s:%d" % [scene, line], {}).get("narration_text", "No approved text"))

static func srt(lines: Dictionary, scene: String, line: int, duration: float) -> String:
	var row: Dictionary = lines.get("%s:%d" % [scene, line], {})
	if row.is_empty() or duration <= 0:
		return ""
	var millis := roundi(duration * 1000)
	var end := "%02d:%02d:%02d,%03d" % [millis / 3600000, millis / 60000 % 60, millis / 1000 % 60, millis % 1000]
	return "1\n00:00:00,000 --> %s\n%s\n" % [end, row.narration_text]
