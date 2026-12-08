extends GutTest

const Launch = preload("res://viewer/vr/vr_launch.gd")
const Pointer = preload("res://viewer/vr/vr_pointer.gd")
const Viewer = preload("res://viewer/vr/vr_viewer.gd")

func test_only_exact_vr_user_flag_requests_vr() -> void:
	assert_false(Launch.requested([]))
	assert_false(Launch.requested(["--vr=false", "vr"]))
	assert_true(Launch.requested(["--presenter", "--vr"]))

func test_headless_launch_uses_readable_desktop_fallback() -> void:
	assert_false(Launch.initialize_runtime())
	get_tree().set_meta(Launch.NOTICE, Launch.FALLBACK)
	var menu := preload("res://scenes/main_menu.tscn").instantiate()
	add_child_autofree(menu)
	assert_eq(menu.get_node("VRNotice").text, Launch.FALLBACK)
	assert_true(menu.get_node("StartButton").visible)
	assert_false(get_tree().has_meta(Launch.NOTICE))

func test_panel_uses_pending_state_until_source_and_approval_exist() -> void:
	assert_eq(Viewer.component_text({}), "Point at a component and press the trigger.")
	var data := {"name": "Wheel", "component_id": "wheel", "description": "pending approval"}
	assert_eq(Viewer.component_text(data), "Wheel\nID: wheel\nNo approved data")
	data.merge({"description": "Fixture text", "source_url": "https://example.invalid", "approver": "Fixture", "approval_date": "2026-12-08"}, true)
	assert_eq(Viewer.component_text(data), "Wheel\nID: wheel\nFixture text")

func test_panel_projection_uses_viewport_pixels() -> void:
	var panel := Transform3D(Basis.IDENTITY, Vector3(0, 0, -1))
	assert_eq(Pointer.panel_point(Transform3D.IDENTITY, panel, Vector2.ONE, Vector2(960, 600)), Vector2(480, 300))
	var miss := Transform3D(Basis.IDENTITY, Vector3.RIGHT)
	assert_null(Pointer.panel_point(miss, panel, Vector2.ONE, Vector2(960, 600)))

func test_fake_controller_ray_selects_real_manager_mesh() -> void:
	var root := Node3D.new()
	var slot := Node3D.new()
	slot.name = "ModelSlot"
	root.add_child(slot)
	var manager := ComponentManager.new()
	root.add_child(manager)
	add_child_autofree(root)
	var model := Node3D.new()
	var mesh := MeshInstance3D.new()
	mesh.name = "Wheel"
	mesh.mesh = BoxMesh.new()
	mesh.position = Vector3(1, 0, -3)
	model.add_child(mesh)
	manager.accept_package(model, [{"id":"wheel", "kind":"part", "name":"Wheel", "node_path":"Wheel"}], "")
	watch_signals(manager)
	Pointer.select(manager, Transform3D(Basis.IDENTITY, Vector3.RIGHT))
	assert_eq(manager.selected_component_id, "wheel")
	assert_signal_emitted_with_parameters(manager, "selection_changed", ["wheel"])
