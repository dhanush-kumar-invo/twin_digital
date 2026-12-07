extends GutTest

const AboutScript = preload("res://ui/about_panel.gd")

var _panel: AboutPanel


func before_each() -> void:
	_panel = AboutScript.new()
	add_child_autofree(_panel)


func test_about_panel_shows_version_attribution_licence_and_content_status() -> void:
	var folder := ProjectSettings.globalize_path("res://content/open-car")
	_panel.show_package_about(folder, {"licence": "CC BY 4.0", "content_status": "demo"})
	assert_eq(_panel._version.text, "Application version: 0.1.0")
	assert_eq(_panel._licence.text, "Content licence: CC BY 4.0")
	assert_eq(_panel._status.text, "Content status: demo")
	assert_string_contains(_panel._attribution.text, "Ricy")
	assert_string_contains(_panel._attribution.text, "Creative Commons Attribution 4.0")
	assert_eq(_panel._licence.autowrap_mode, TextServer.AUTOWRAP_WORD_SMART)
	assert_eq(_panel._attribution.autowrap_mode, TextServer.AUTOWRAP_WORD_SMART)


func test_about_panel_reports_missing_package_attribution_file() -> void:
	_panel.show_package_about("", {})
	assert_string_contains(_panel._attribution.text, "No ATTRIBUTION.md")
	assert_string_contains(_panel._licence.text, "not loaded")
	assert_string_contains(_panel._status.text, "not loaded")
