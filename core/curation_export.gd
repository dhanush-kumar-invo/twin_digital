class_name CurationExport
extends RefCounted


func format_entries(entries: Array) -> String:
	var lines: PackedStringArray = []
	for entry in entries:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var component_id := String(entry.get("component_id", "")).replace("\t", " ").replace("\r", " ").replace("\n", " ")
		var node_name := String(entry.get("node_name", "")).replace("\t", " ").replace("\r", " ").replace("\n", " ")
		if component_id.is_empty() or node_name.is_empty():
			continue
		lines.append(component_id + "\t" + node_name)
	return "\n".join(lines) + ("\n" if not lines.is_empty() else "")


func write_entries(path: String, entries: Array) -> Dictionary:
	var text := format_entries(entries)
	if text.is_empty():
		return {"ok": false, "error": "No mesh component entries were available to export."}
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "error": "Could not write export file '%s' (error %d)." % [path, FileAccess.get_open_error()]}
	file.store_string(text)
	file.close()
	return {"ok": true, "error": "", "count": text.count("\n"), "path": path}
