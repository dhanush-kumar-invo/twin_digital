extends Node3D

const ContentPackageLoaderScript = preload("res://core/content_package_loader.gd")
const CurationExportScript = preload("res://core/curation_export.gd")

signal package_ready(model_root: Node3D, components: Array, package_folder: String, focus_groups: Array)
signal lessons_ready(lessons: Array, components: Array)
signal package_status_ready(status: String)

var _active_package_folder := ""
var _active_manifest: Dictionary = {}

@onready var _package_picker: FileDialog = $PackagePicker
@onready var _package_status: Label = $Overlay/PackageStatus
@onready var _camera: ModelCamera = $Camera3D
@onready var _component_manager: ComponentManager = $ComponentManager
@onready var _curation_helper: CurationHelperPanel = $Overlay/CurationHelperPanel
@onready var _curation_dialog: FileDialog = $CurationExportDialog

var _pending_export_kind := ""
var _about_previous_visibility: Dictionary = {}
var _about_model_previous_visibility := true


func _ready() -> void:
	add_child(preload("res://ui/presenter_overlay.gd").new())
	_camera.look_at(Vector3.ZERO)
	_curation_helper.set_helper_mode_enabled(helper_mode_enabled(
		bool(ProjectSettings.get_setting("vehicle_twin/curation_helper_mode", false)),
		OS.get_cmdline_user_args()
	))
	_curation_helper.export_visible_requested.connect(_on_export_visible_requested)
	_curation_helper.export_selected_requested.connect(_on_export_selected_requested)
	_curation_dialog.file_selected.connect(_on_curation_export_path_selected)
	$Overlay/LessonLibrary.opened.connect(_on_lesson_library_opened)
	$Overlay/LessonLibrary.closed.connect(_on_lesson_library_closed)
	$Overlay/AboutPanel.close_requested.connect(_on_about_closed)
	get_viewport().size_changed.connect(_layout_overlay)
	_layout_overlay()
	call_deferred("_layout_overlay")
	if get_tree().has_meta("tutorial_entry"):
		var tutorial := bool(get_tree().get_meta("tutorial_entry"))
		get_tree().remove_meta("tutorial_entry")
		call_deferred("_enter_training", tutorial)


static func helper_mode_enabled(setting_enabled: bool, user_args: PackedStringArray) -> bool:
	return setting_enabled or user_args.has("--curation-helper")


func _on_choose_package_pressed() -> void:
	_package_picker.popup_centered_ratio(0.8)


func _on_package_folder_selected(folder_path: String) -> void:
	_package_status.text = "Validating package..."
	var result: Dictionary = ContentPackageLoaderScript.new().load_package(folder_path)
	if not result.ok:
		var message := "Package could not be loaded:\n" + "\n".join(result.errors)
		_package_status.text = message
		push_error(message)
		return
	package_ready.emit(result.model, result.components, result.folder, result.focus_groups)
	$Overlay/LessonLibrary.package_folder = result.folder
	lessons_ready.emit(result.get("lessons", []), result.components)
	_active_package_folder = result.folder
	_active_manifest = result.manifest.duplicate(true)
	package_status_ready.emit(String(result.manifest.content_status))
	$Overlay/AboutPanel.visible = false
	_package_status.text = "Loaded: %s (version %s)" % [result.manifest.name, result.manifest.version]
	$Overlay/ComponentTree.visible = true


func _on_model_bounds_ready(bounds: AABB) -> void:
	_camera.frame_bounds(bounds)


func _on_about_pressed() -> void:
	var about: AboutPanel = $Overlay/AboutPanel
	if about.visible:
		_on_about_closed()
		return
	_about_previous_visibility = {
		"tree": $Overlay/ComponentTree.visible,
		"lessons": $Overlay/LessonLibrary.visible,
		"exterior": $Overlay/ExteriorControls.visible,
		"info": $Overlay/ComponentInfoPanel.visible
	}
	about.show_package_about(_active_package_folder, _active_manifest)
	$Overlay/ComponentTree.hide()
	$Overlay/LessonLibrary.hide()
	$Overlay/ExteriorControls.hide()
	$Overlay/ComponentInfoPanel.hide()
	_about_model_previous_visibility = _component_manager._model_root.visible if _component_manager._model_root != null else false
	if _component_manager._model_root != null:
		_component_manager._model_root.hide()
	about.show()
	_layout_overlay()


func _on_about_closed() -> void:
	$Overlay/AboutPanel.hide()
	if _component_manager._model_root != null:
		_component_manager._model_root.visible = _about_model_previous_visibility
	$Overlay/ComponentTree.visible = bool(_about_previous_visibility.get("tree", true))
	$Overlay/LessonLibrary.visible = bool(_about_previous_visibility.get("lessons", false))
	$Overlay/ExteriorControls.visible = bool(_about_previous_visibility.get("exterior", true))
	$Overlay/ComponentInfoPanel.visible = bool(_about_previous_visibility.get("info", true))


func _on_lesson_library_opened() -> void:
	$Overlay/ComponentTree.hide()


func _on_lesson_library_closed() -> void:
	$Overlay/ComponentTree.show()


func _layout_overlay(viewport_size_override: Vector2 = Vector2.ZERO) -> void:
	var viewport_size := viewport_size_override if viewport_size_override != Vector2.ZERO else get_viewport().get_visible_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	_set_control_rect($Overlay/ChoosePackageButton, Rect2(20, 20, 200, 44))
	_set_control_rect($Overlay/LessonsButton, Rect2(230, 20, 100, 44))
	_set_control_rect($Overlay/AboutButton, Rect2(340, 20, 90, 44))
	_set_control_rect($Overlay/CameraHelp, Rect2(450, 20, minf(600, viewport_size.x - 470), 44))
	_set_control_rect($Overlay/PackageStatus, Rect2(20, 76, minf(700, viewport_size.x - 40), 52))
	_set_control_rect($Overlay/ExteriorControls, Rect2(20, 140, 380, 250))
	var info_height := minf(320, viewport_size.y - 448)
	_set_control_rect($Overlay/ComponentInfoPanel, Rect2(20, viewport_size.y - 20 - info_height, 440, info_height))
	var side_rect := Rect2(viewport_size.x - 440, 80, 420, viewport_size.y - 100)
	_set_control_rect($Overlay/ComponentTree, side_rect)
	_set_control_rect($Overlay/LessonLibrary, side_rect)
	_set_control_rect($Overlay/AboutPanel, side_rect)
	_set_control_rect($Overlay/CurationHelperPanel, Rect2(450, 140, 260, 190))


func _set_control_rect(control: Control, rect: Rect2) -> void:
	control.set_anchors_preset(Control.PRESET_TOP_LEFT)
	control.offset_left = rect.position.x
	control.offset_top = rect.position.y
	control.offset_right = rect.end.x
	control.offset_bottom = rect.end.y


func _on_export_visible_requested() -> void:
	_open_export_dialog("visible")


func _on_export_selected_requested() -> void:
	_open_export_dialog("selected")


func _open_export_dialog(export_kind: String) -> void:
	_pending_export_kind = export_kind
	_curation_dialog.current_file = "visible-components.txt" if export_kind == "visible" else "selected-component.txt"
	_curation_dialog.popup_centered(Vector2i(760, 520))


func _on_curation_export_path_selected(path: String) -> void:
	_write_curation_export(path, _pending_export_kind)


func _write_curation_export(path: String, export_kind: String) -> Dictionary:
	var entries: Array = _component_manager.visible_mesh_components() if export_kind == "visible" else _component_manager.selected_mesh_component()
	var result: Dictionary = CurationExportScript.new().write_entries(path, entries)
	if result.ok:
		_curation_helper.set_status("Exported %d component rows to %s" % [result.count, path])
	else:
		_curation_helper.set_status(String(result.error))
		push_error(String(result.error))
	return result


func _enter_training(tutorial: bool) -> void:
	$Overlay/ChoosePackageButton.visible = helper_mode_enabled(
		bool(ProjectSettings.get_setting("vehicle_twin/curation_helper_mode", false)),
		OS.get_cmdline_user_args()
	)
	var relative := String(ProjectSettings.get_setting("vehicle_twin/default_package", "content/open-car"))
	var base := ProjectSettings.globalize_path("res://") if OS.has_feature("editor") else OS.get_executable_path().get_base_dir()
	_on_package_folder_selected(base.path_join(relative))
	if tutorial and not _active_package_folder.is_empty():
		$Overlay/LessonLibrary.enable_handover()
		$Overlay/LessonLibrary.hands_on_requested.connect(_finish_tutorial)
		$Overlay/LessonLibrary.open_library()

func _finish_tutorial() -> void:
	_component_manager.clear_selection()
	_camera.frame_node($ModelSlot.get_child(0))


