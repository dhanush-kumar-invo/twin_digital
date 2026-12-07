class_name AboutPanel
extends PanelContainer

var _version: Label
var _licence: Label
var _status: Label
var _attribution: RichTextLabel


func _ready() -> void:
	custom_minimum_size = Vector2(560, 420)
	var layout := VBoxContainer.new()
	add_child(layout)
	var heading := Label.new()
	heading.text = "About this viewer and content"
	heading.add_theme_font_size_override("font_size", 22)
	layout.add_child(heading)
	_version = Label.new()
	_version.name = "AppVersion"
	layout.add_child(_version)
	_licence = Label.new()
	_licence.name = "PackageLicence"
	layout.add_child(_licence)
	_status = Label.new()
	_status.name = "ContentStatus"
	layout.add_child(_status)
	_attribution = RichTextLabel.new()
	_attribution.name = "AttributionText"
	_attribution.fit_content = false
	_attribution.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(_attribution)
	var close := Button.new()
	close.name = "CloseButton"
	close.text = "Close"
	close.pressed.connect(func() -> void: visible = false)
	layout.add_child(close)
	show_package_about("", {})


func show_package_about(package_folder: String, manifest: Dictionary) -> void:
	if _version == null:
		return
	var app_version := str(ProjectSettings.get_setting("application/config/version", "UNKNOWN"))
	_version.text = "Application version: %s" % app_version
	_licence.text = "Content licence: %s" % String(manifest.get("licence", "not loaded"))
	_status.text = "Content status: %s" % String(manifest.get("content_status", "not loaded")).replace("_", " ")
	var attribution_path := package_folder.path_join("ATTRIBUTION.md") if not package_folder.is_empty() else ""
	if not attribution_path.is_empty() and FileAccess.file_exists(attribution_path):
		var file := FileAccess.open(attribution_path, FileAccess.READ)
		_attribution.text = file.get_as_text() if file != null else "ATTRIBUTION.md could not be read."
	else:
		_attribution.text = "No ATTRIBUTION.md is present in the selected content package."
