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


func _ready() -> void:
	_camera.look_at(Vector3.ZERO)
	_curation_helper.set_helper_mode_enabled(helper_mode_enabled(
		bool(ProjectSettings.get_setting("vehicle_twin/curation_helper_mode", false)),
		OS.get_cmdline_user_args()
	))
	_curation_helper.export_visible_requested.connect(_on_export_visible_requested)
	_curation_helper.export_selected_requested.connect(_on_export_selected_requested)
	_curation_dialog.file_selected.connect(_on_curation_export_path_selected)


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
	lessons_ready.emit(result.get("lessons", []), result.components)
	_active_package_folder = result.folder
	_active_manifest = result.manifest.duplicate(true)
	package_status_ready.emit(String(result.manifest.content_status))
	$Overlay/AboutPanel.visible = false
	_package_status.text = "Loaded: %s (version %s)" % [result.manifest.name, result.manifest.version]


func _on_model_bounds_ready(bounds: AABB) -> void:
	_camera.frame_bounds(bounds)


func _on_about_pressed() -> void:
	$Overlay/AboutPanel.show_package_about(_active_package_folder, _active_manifest)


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
