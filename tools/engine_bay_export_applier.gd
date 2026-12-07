class_name EngineBayExportApplier
extends RefCounted

const CurationImporterScript = preload("res://tools/component_curation_importer.gd")


func apply_export(export_text: String, source_document: Dictionary, source_csv: String) -> Dictionary:
	var parsed_export := _parse_export(export_text)
	if not parsed_export.ok:
		return {"ok": false, "errors": parsed_export.errors}
	var records: Variant = source_document.get("components", null)
	if typeof(records) != TYPE_ARRAY:
		return {"ok": false, "errors": ["components.json.components must be an array."]}
	var entries_by_id: Dictionary = {}
	for index in records.size():
		var entry: Variant = records[index]
		if typeof(entry) == TYPE_DICTIONARY:
			var component_id := String(entry.get("id", ""))
			if component_id.is_empty() or entries_by_id.has(component_id):
				return {"ok": false, "errors": ["components.json contains a blank or duplicate component ID."]}
			entries_by_id[component_id] = entry
	var errors: Array[String] = []
	for row in parsed_export.rows:
		if not entries_by_id.has(row.component_id):
			errors.append("Export references unknown component ID '%s'." % row.component_id)
		elif String(entries_by_id[row.component_id].get("name", "")) != row.node_name:
			errors.append("Export node name '%s' does not match component '%s'." % [row.node_name, row.component_id])
	if not errors.is_empty():
		return {"ok": false, "errors": errors}
	var groups: Variant = source_document.get("focus_groups", null)
	if typeof(groups) != TYPE_ARRAY:
		return {"ok": false, "errors": ["components.json.focus_groups must be an array containing Engine Bay."]}
	var engine_bay_index := -1
	for index in groups.size():
		var group: Variant = groups[index]
		if typeof(group) == TYPE_DICTIONARY and (String(group.get("id", "")) == "engine-bay" or String(group.get("label", "")) == "Engine Bay"):
			if engine_bay_index != -1:
				return {"ok": false, "errors": ["components.json has more than one Engine Bay focus group."]}
			engine_bay_index = index
	if engine_bay_index == -1:
		return {"ok": false, "errors": ["components.json.focus_groups is missing the Engine Bay group."]}
	var parsed_csv: Dictionary = CurationImporterScript.new()._parse_csv(source_csv)
	if not parsed_csv.valid:
		return {"ok": false, "errors": parsed_csv.errors}
	var existing_rows: Dictionary = {}
	for row in parsed_csv.rows:
		var csv_id := String(row.component_id).strip_edges()
		if existing_rows.has(csv_id):
			return {"ok": false, "errors": ["curation.csv has duplicate component_id '%s'." % csv_id]}
		existing_rows[csv_id] = String(row.node_name)
	for row in parsed_export.rows:
		if existing_rows.has(row.component_id) and existing_rows[row.component_id] != row.node_name:
			return {"ok": false, "errors": ["curation.csv node_name does not match exported component '%s'." % row.component_id]}
	var result_document: Dictionary = source_document.duplicate(true)
	var updated_groups: Array = result_document.focus_groups
	var updated_group: Dictionary = updated_groups[engine_bay_index].duplicate(true)
	var focus_ids: Array[String] = []
	for row in parsed_export.rows:
		focus_ids.append(row.component_id)
	updated_group["component_ids"] = focus_ids
	updated_groups[engine_bay_index] = updated_group
	result_document["focus_groups"] = updated_groups
	var output_csv := source_csv
	var added_count := 0
	for row in parsed_export.rows:
		if not existing_rows.has(row.component_id):
			if not output_csv.ends_with("\n") and not output_csv.ends_with("\r"):
				output_csv += "\n"
			output_csv += _csv_cell(row.component_id) + "," + _csv_cell(row.node_name) + ",,,,,,\n"
			added_count += 1
	return {"ok": true, "errors": [], "document": result_document, "csv_text": output_csv, "focus_ids": focus_ids, "added_rows": added_count}


func _parse_export(export_text: String) -> Dictionary:
	var rows: Array[Dictionary] = []
	var seen: Dictionary = {}
	var line_number := 0
	for raw_line in export_text.split("\n"):
		line_number += 1
		var line := String(raw_line).trim_suffix("\r")
		if line.is_empty():
			continue
		var tab_index := line.find("\t")
		if tab_index <= 0 or tab_index == line.length() - 1 or line.find("\t", tab_index + 1) != -1:
			return {"ok": false, "errors": ["Export line %d must contain exactly a component ID, one tab, and a node name." % line_number]}
		var component_id := line.substr(0, tab_index)
		var node_name := line.substr(tab_index + 1)
		if seen.has(component_id):
			return {"ok": false, "errors": ["Export line %d repeats component ID '%s'." % [line_number, component_id]]}
		seen[component_id] = true
		rows.append({"component_id": component_id, "node_name": node_name})
	if rows.is_empty():
		return {"ok": false, "errors": ["Export file contains no component rows."]}
	return {"ok": true, "errors": [], "rows": rows}


func _csv_cell(value: String) -> String:
	if value.contains(",") or value.contains("\"") or value.contains("\n") or value.contains("\r"):
		return "\"" + value.replace("\"", "\"\"") + "\""
	return value
