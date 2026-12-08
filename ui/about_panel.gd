class_name AboutPanel
extends Panel

signal close_requested

var _version: Label
var _licence: Label
var _status: Label
var _attribution: Label
var _heading: Label
var _close: Button


func _ready() -> void:
	custom_minimum_size = Vector2(400, 300)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.055, 0.07, 0.09, 1.0)
	panel_style.border_color = Color(0.33, 0.39, 0.47, 1.0)
	panel_style.set_border_width_all(1)
	panel_style.set_content_margin_all(12)
	add_theme_stylebox_override("panel", panel_style)
	_heading = Label.new()
	_heading.text = "About this viewer and content"
	_heading.add_theme_font_size_override("font_size", 22)
	add_child(_heading)
	_version = Label.new()
	_version.name = "AppVersion"
	add_child(_version)
	_licence = Label.new()
	_licence.name = "PackageLicence"
	_licence.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_licence)
	_status = Label.new()
	_status.name = "ContentStatus"
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_status)
	_attribution = Label.new()
	_attribution.name = "AttributionText"
	_attribution.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_attribution)
	_close = Button.new()
	_close.name = "CloseButton"
	_close.text = "Close"
	_close.pressed.connect(func() -> void: close_requested.emit())
	add_child(_close)
	resized.connect(_layout_controls)
	_layout_controls()
	show_package_about("", {})


func _layout_controls() -> void:
	var width := size.x - 24.0
	_heading.position = Vector2(12, 12)
	_heading.size = Vector2(width, 30)
	_version.position = Vector2(12, 48)
	_version.size = Vector2(width, 24)
	_licence.position = Vector2(12, 76)
	_licence.size = Vector2(width, 48)
	_status.position = Vector2(12, 128)
	_status.size = Vector2(width, 26)
	_close.position = Vector2(12, size.y - 44)
	_close.size = Vector2(width, 32)
	_attribution.position = Vector2(12, 160)
	_attribution.size = Vector2(width, maxf(0, size.y - 216))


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
		_attribution.text = _plain_attribution(file.get_as_text()) if file != null else "ATTRIBUTION.md could not be read."
	else:
		_attribution.text = "No ATTRIBUTION.md is present in the selected content package."

func _plain_attribution(markdown: String) -> String:
	var links := RegEx.new()
	links.compile("\\[([^\\]]+)\\]\\((https?://[^)]+)\\)")
	var plain := links.sub(markdown, "$1 ($2)", true).replace("**", "")
	var headings := RegEx.new()
	headings.compile("(?m)^#{1,6} +")
	return headings.sub(plain, "", true).strip_edges()
