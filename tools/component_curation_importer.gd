class_name ComponentCurationImporter
extends RefCounted

const CSV_FIELDS := ["component_id", "node_name", "display_name", "category", "description", "source_url", "approver", "approval_date"]


func import_csv(csv_text: String, document: Dictionary, overwrite_approved: bool = false) -> Dictionary:
	var parsed := _parse_csv(csv_text)
	if not parsed.valid:
		return {"ok": false, "errors": parsed.errors}
	var components: Variant = document.get("components", null)
	if typeof(components) != TYPE_ARRAY:
		return {"ok": false, "errors": ["components.json.components must be an array."]}
	var entries_by_id: Dictionary = {}
	for index in components.size():
		var entry: Variant = components[index]
		if typeof(entry) == TYPE_DICTIONARY:
			entries_by_id[String(entry.get("id", ""))] = index
	var errors: Array[String] = []
	var seen_csv_ids: Dictionary = {}
	for row_index in parsed.rows.size():
		var row: Dictionary = parsed.rows[row_index]
		var line_number: int = row_index + 2
		var component_id := String(row.component_id).strip_edges()
		if component_id.is_empty():
			errors.append("CSV row %d: component_id must not be blank." % line_number)
			continue
		if seen_csv_ids.has(component_id):
			errors.append("CSV row %d: duplicate component_id '%s'." % [line_number, component_id])
			continue
		seen_csv_ids[component_id] = true
		if not entries_by_id.has(component_id):
			errors.append("CSV row %d: unknown component_id '%s'." % [line_number, component_id])
			continue
		var entry: Dictionary = components[entries_by_id[component_id]]
		if String(row.node_name) != String(entry.get("name", "")):
			errors.append("CSV row %d: node_name does not match component '%s'." % [line_number, component_id])
		for field in ["description", "source_url", "approver", "approval_date"]:
			if String(row[field]).strip_edges().is_empty():
				errors.append("CSV row %d: %s must not be blank." % [line_number, field])
		if not _valid_date(String(row.approval_date).strip_edges()):
			errors.append("CSV row %d: approval_date must be a real date in YYYY-MM-DD format." % line_number)
		if _is_approved(entry) and not overwrite_approved:
			errors.append("CSV row %d: component '%s' is already approved; pass --overwrite-approved explicitly to replace it." % [line_number, component_id])
	if not errors.is_empty():
		return {"ok": false, "errors": errors}
	var result: Dictionary = document.duplicate(true)
	var updated_components: Array = result.components
	for row in parsed.rows:
		var index: int = entries_by_id[String(row.component_id).strip_edges()]
		var entry: Dictionary = updated_components[index]
		if not String(row.display_name).strip_edges().is_empty():
			entry["display_name"] = String(row.display_name).strip_edges()
		if not String(row.category).strip_edges().is_empty():
			entry["category"] = String(row.category).strip_edges()
		entry["description"] = String(row.description).strip_edges()
		entry["source_url"] = String(row.source_url).strip_edges()
		entry["approver"] = String(row.approver).strip_edges()
		entry["approval_date"] = String(row.approval_date).strip_edges()
		updated_components[index] = entry
	result["components"] = updated_components
	return {"ok": true, "errors": [], "document": result, "updated_count": parsed.rows.size()}


func _parse_csv(csv_text: String) -> Dictionary:
	var rows: Array[Array] = []
	var row: Array[String] = []
	var field := ""
	var quoted := false
	var index := 0
	var input := csv_text.trim_prefix("\uFEFF")
	while index < input.length():
		var character := input.substr(index, 1)
		if quoted:
			if character == '"':
				if index + 1 < input.length() and input.substr(index + 1, 1) == '"':
					field += '"'
					index += 1
				else:
					quoted = false
			else:
				field += character
		elif character == '"' and field.is_empty():
			quoted = true
		elif character == ',':
			row.append(field)
			field = ""
		elif character == '\n' or character == '\r':
			row.append(field.trim_suffix("\r"))
			field = ""
			if not (row.size() == 1 and row[0].is_empty()):
				rows.append(row)
			row = []
		else:
			field += character
		index += 1
	if quoted:
		return {"valid": false, "errors": ["CSV contains an unterminated quoted field."]}
	if not field.is_empty() or not row.is_empty():
		row.append(field)
		rows.append(row)
	if rows.is_empty():
		return {"valid": false, "errors": ["CSV is empty; expected a header row."]}
	var header: Array = rows[0]
	if header != CSV_FIELDS:
		return {"valid": false, "errors": ["CSV header must be exactly: " + ",".join(CSV_FIELDS)]}
	var result_rows: Array[Dictionary] = []
	for row_index in range(1, rows.size()):
		var values: Array = rows[row_index]
		if values.size() != CSV_FIELDS.size():
			return {"valid": false, "errors": ["CSV row %d has %d columns; expected %d." % [row_index + 1, values.size(), CSV_FIELDS.size()]]}
		var record: Dictionary = {}
		for column in CSV_FIELDS.size():
			record[CSV_FIELDS[column]] = String(values[column])
		result_rows.append(record)
	return {"valid": true, "errors": [], "rows": result_rows}


func _is_approved(entry: Dictionary) -> bool:
	var description := String(entry.get("description", "")).strip_edges().to_lower()
	return not description.is_empty() and description != "pending approval"


func _valid_date(value: String) -> bool:
	var regex := RegEx.new()
	regex.compile("^(\\d{4})-(\\d{2})-(\\d{2})$")
	var match_result := regex.search(value)
	if match_result == null:
		return false
	var year := int(match_result.get_string(1))
	var month := int(match_result.get_string(2))
	var day := int(match_result.get_string(3))
	if month < 1 or month > 12:
		return false
	var days := [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	var leap := year % 4 == 0 and (year % 100 != 0 or year % 400 == 0)
	if leap:
		days[1] = 29
	return day >= 1 and day <= days[month - 1]
