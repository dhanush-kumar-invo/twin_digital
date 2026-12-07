extends Node3D

const ContentPackageLoaderScript = preload("res://core/content_package_loader.gd")

signal package_ready(model_root: Node3D, components: Array, package_folder: String, focus_groups: Array)
signal lessons_ready(lessons: Array, components: Array)
signal package_status_ready(status: String)

var _active_package_folder := ""
var _active_manifest: Dictionary = {}

@onready var _package_picker: FileDialog = $PackagePicker
@onready var _package_status: Label = $Overlay/PackageStatus
@onready var _camera: ModelCamera = $Camera3D


func _ready() -> void:
	_camera.look_at(Vector3.ZERO)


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
