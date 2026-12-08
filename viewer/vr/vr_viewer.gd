extends Node3D

const Launch = preload("res://viewer/vr/vr_launch.gd")
const Pointer = preload("res://viewer/vr/vr_pointer.gd")
const Loader = preload("res://core/content_package_loader.gd")
const PANEL_SIZE := Vector2(0.95, 0.58)
const PIXELS := Vector2i(960, 586)

@onready var manager: ComponentManager = $ComponentManager
@onready var panel: MeshInstance3D = $Panel
@onready var display: SubViewport = $PanelDisplay
@onready var controller: XRController3D = $XROrigin3D/RightHand
var _trigger_down := false
var _panel_pressed := false
var _panel_hover := false
var _info: Label
var _status: Label
var _lesson: LessonLibrary
var _runtime: OpenXRInterface

func _ready() -> void:
	_runtime = XRServer.find_interface("OpenXR") as OpenXRInterface
	_build_panel()
	manager.component_info_changed.connect(_on_info)
	manager.component_focus_ready.connect(_on_lesson_focus)
	$LessonPointer.hide()
	if _runtime == null or not _runtime.is_initialized():
		call_deferred("_return_to_desktop")
		return
	_runtime.session_begun.connect(func(): print("VR_SESSION_BEGUN"))
	_runtime.session_focussed.connect(func(): print("VR_SESSION_FOCUSSED"))
	_runtime.session_loss_pending.connect(_return_to_desktop, CONNECT_DEFERRED)
	_runtime.instance_exiting.connect(_return_to_desktop, CONNECT_DEFERRED)
	get_viewport().use_xr = true
	if not _load_package():
		return
	var timeout := get_tree().create_timer(15.0)
	timeout.timeout.connect(_check_session)

func _check_session() -> void:
	if _runtime.get_session_state() < OpenXRInterface.SESSION_STATE_VISIBLE:
		_return_to_desktop()

func _return_to_desktop() -> void:
	if not is_inside_tree() or get_tree().current_scene != self:
		return
	get_viewport().use_xr = false
	get_tree().set_meta(Launch.NOTICE, Launch.FALLBACK)
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _load_package() -> bool:
	var base := ProjectSettings.globalize_path("res://") if OS.has_feature("editor") else OS.get_executable_path().get_base_dir()
	var folder := base.path_join("content/open-car")
	var result: Dictionary = Loader.new().load_package(folder)
	if not result.ok:
		_status.text = "Could not load open-car. Check the content folder."
		push_error("\n".join(result.errors))
		return false
	manager.model_bounds_ready.connect(_place_model, CONNECT_ONE_SHOT)
	manager.accept_package(result.model, result.components, result.folder, result.focus_groups)
	_lesson.package_folder = result.folder
	_lesson.set_lessons(result.lessons, result.components)
	_status.text = String(result.manifest.name)
	return true

func _place_model(bounds: AABB) -> void:
	var slot: Node3D = $ModelSlot
	var size := maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z))
	var ratio := 1.35 / maxf(size, 0.01)
	slot.scale = Vector3.ONE * ratio
	slot.position = Vector3(0.48, 1.02, -2.05) - bounds.get_center() * ratio

func _build_panel() -> void:
	display.size = PIXELS
	var quad := QuadMesh.new()
	quad.size = PANEL_SIZE
	panel.mesh = quad
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_texture = display.get_texture()
	panel.material_override = material

	var background := ColorRect.new()
	background.color = Color("#142533")
	display.add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var column := VBoxContainer.new()
	background.add_child(column)
	column.position = Vector2(24, 18)
	column.size = Vector2(912, 550)
	var buttons := HBoxContainer.new()
	column.add_child(buttons)
	for title in ["Tutorial", "Experience"]:
		var button := Button.new()
		button.text = title
		button.custom_minimum_size = Vector2(0, 62)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 36)
		buttons.add_child(button)
		button.pressed.connect(_set_mode.bind(title == "Tutorial"))

	_status = Label.new()
	_status.add_theme_font_size_override("font_size", 30)
	column.add_child(_status)
	_info = Label.new()
	_info.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	_info.add_theme_font_size_override("font_size", 32)
	_info.text = component_text({})
	column.add_child(_info)
	_lesson = LessonLibrary.new()
	background.add_child(_lesson)
	_lesson.position = Vector2(24, 95)
	_lesson.size = Vector2(912, 470)
	_lesson.hide()
	_lesson.enable_handover()
	_lesson.hands_on_requested.connect(_set_mode.bind(false))
	_lesson.lesson_component_selected.connect(manager.select_component)
	_lesson.lesson_focus_requested.connect(manager.focus_component)
	_lesson.closed.connect(func(): _info.show(); $LessonPointer.hide())

func _set_mode(tutorial: bool) -> void:
	if tutorial:
		_info.hide()
		_lesson.open_library()
	else:
		_lesson._on_close_pressed()
		_info.show()
		$LessonPointer.hide()

func _on_lesson_focus(bounds: AABB) -> void:
	var marker: Label3D = $LessonPointer
	marker.global_position = bounds.get_center() + Vector3.UP * (bounds.size.y * 0.5 + 0.12)
	marker.show()

func _on_info(record: Dictionary, _folder: String) -> void:
	_info.text = component_text(record)

static func component_text(record: Dictionary) -> String:
	if record.is_empty():
		return "Point at a component and press the trigger."
	var description := String(record.get("description", "")).strip_edges()
	if description.to_lower() == "pending approval" or description.is_empty() \
			or String(record.get("source_url", "")).strip_edges().is_empty() \
			or String(record.get("approver", "")).strip_edges().is_empty() \
			or String(record.get("approval_date", "")).strip_edges().is_empty():
		description = "No approved data"
	return "%s\nID: %s\n%s" % [
		record.get("name", ""), record.get("component_id", record.get("id", "")), description
	]

func _process(_delta: float) -> void:
	if _runtime == null or not controller.get_is_active():
		return
	var point: Variant = Pointer.panel_point(controller.global_transform, panel.global_transform, PANEL_SIZE, Vector2(PIXELS))
	if point is Vector2 and not _panel_hover:
		display.notify_mouse_entered()
	if point == null and _panel_hover and not _panel_pressed:
		display.notify_mouse_exited()
	_panel_hover = point is Vector2
	var pressed := controller.get_float("vr_select") > 0.55
	if pressed == _trigger_down:
		return
	_trigger_down = pressed
	if pressed and point is Vector2:
		_panel_pressed = true
		_send_click(point, true)
	elif pressed:
		Pointer.select(manager, controller.global_transform)
	elif _panel_pressed:
		_send_click(point if point is Vector2 else Vector2(-1, -1), false)
		_panel_pressed = false
		if not _panel_hover:
			display.notify_mouse_exited()

func _send_click(point: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = point
	event.global_position = point
	event.pressed = pressed
	display.push_input(event, true)
