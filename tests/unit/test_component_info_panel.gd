extends GutTest

const PanelScript = preload("res://ui/component_info_panel.gd")

var _panel: ComponentInfoPanel


func before_each() -> void:
	_panel = PanelScript.new()
	add_child_autofree(_panel)


func test_pending_description_shows_no_approved_data_state() -> void:
	_panel.show_component_data({
		"name": "Model supplied name",
		"category": "Model supplied category",
		"description": "pending approval",
		"approver": "",
		"approval_date": ""
	}, "")
	assert_eq(_panel._name.text, "Model supplied name")
	assert_eq(_panel._category.text, "Model supplied category")
	assert_eq(_panel._description.text, "pending approval")
	assert_true(_panel._approval_state.visible)
	assert_eq(_panel._approval_state.text, "No approved data")


func test_approved_metadata_displays_only_component_json_values() -> void:
	_panel.show_component_data({
		"name": "Approved component",
		"category": "Approved category",
		"description": "Description from the authorized package.",
		"approver": "Reviewer name",
		"approval_date": "2026-12-06"
	}, "")
	assert_eq(_panel._name.text, "Approved component")
	assert_eq(_panel._category.text, "Approved category")
	assert_eq(_panel._description.text, "Description from the authorized package.")
	assert_eq(_panel._approver.text, "Reviewer name")
	assert_eq(_panel._approval_date.text, "2026-12-06")
	assert_false(_panel._approval_state.visible)
	assert_false(_panel._image.visible)


func test_missing_component_entry_shows_empty_data_state() -> void:
	_panel.show_component_data({}, "")
	assert_eq(_panel._name.text, "")
	assert_eq(_panel._description.text, "")
	assert_true(_panel._approval_state.visible)
	assert_eq(_panel._approval_state.text, "No approved data")


func test_package_status_has_a_visible_banner() -> void:
	_panel.set_package_status("demo")
	assert_true(_panel._package_status.visible)
	assert_eq(_panel._package_status.text, "CONTENT STATUS: DEMO")


func test_selection_id_and_node_path_are_visible_and_id_can_be_copied() -> void:
	_panel.show_component_data({
		"component_id": "cmp-engine",
		"name": "EngineNode",
		"node_path": "Root/EngineNode",
		"description": "pending approval"
	}, "")
	assert_eq(_panel._component_id.text, "cmp-engine")
	assert_eq(_panel._node_path.text, "Root/EngineNode")
	assert_eq(_panel._component_id.autowrap_mode, TextServer.AUTOWRAP_OFF)
	assert_eq(_panel._node_path.autowrap_mode, TextServer.AUTOWRAP_OFF)
	assert_eq(_panel._component_id.text_overrun_behavior, TextServer.OVERRUN_TRIM_ELLIPSIS)
	assert_eq(_panel._node_path.text_overrun_behavior, TextServer.OVERRUN_TRIM_ELLIPSIS)
	assert_false(_panel._copy_id_button.disabled)
	var copied_ids: Array[String] = []
	_panel._clipboard_writer = func(value: String) -> void: copied_ids.append(value)
	_panel._copy_id_button.pressed.emit()
	assert_eq(copied_ids, ["cmp-engine"])


func test_copy_button_is_disabled_without_a_selected_component_id() -> void:
	_panel.show_component_data({}, "")
	assert_true(_panel._copy_id_button.disabled)


func test_reference_image_is_loaded_only_from_package_relative_path() -> void:
	var folder := ProjectSettings.globalize_path("user://component-panel-test")
	DirAccess.make_dir_recursive_absolute(folder)
	var image := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	image.fill(Color.BLUE)
	assert_eq(image.save_png(folder.path_join("reference.png")), OK)
	_panel.show_component_data({"name": "Image entry", "description": "Approved", "reference_image": "reference.png"}, folder)
	assert_true(_panel._image.visible)
	assert_not_null(_panel._image.texture)
	DirAccess.remove_absolute(folder.path_join("reference.png"))
	DirAccess.remove_absolute(folder)
