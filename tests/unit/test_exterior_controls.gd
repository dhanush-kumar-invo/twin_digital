extends GutTest

const ExteriorControlsScript = preload("res://ui/exterior_controls.gd")


func test_explode_slider_emits_amount_request() -> void:
	var controls: ExteriorControls = ExteriorControlsScript.new()
	add_child_autofree(controls)
	var requested: Array[float] = []
	controls.explode_amount_requested.connect(func(amount: float) -> void: requested.append(amount))
	controls._slider.value = 0.65
	assert_eq(requested.size(), 1)
	assert_almost_eq(requested[0], 0.65, 0.01)


func test_exterior_control_uses_only_the_assembly_ids_selected_in_its_list() -> void:
	var controls: ExteriorControls = ExteriorControlsScript.new()
	add_child_autofree(controls)
	controls.set_hideable_assemblies([{"id": "outer-a", "name": "Assembly A"}, {"id": "outer-b", "name": "Assembly B"}])
	assert_eq(controls._hide_toggle.text, "Hide selected assembly nodes")
	var requests: Array = []
	controls.exterior_visibility_requested.connect(func(ids: Array, hidden: bool) -> void: requests.append({"ids": ids, "hidden": hidden}))
	controls._assemblies.select(1, false)
	controls._on_hide_toggled(true)
	assert_eq(requests.size(), 1)
	assert_eq(requests[0].ids, ["outer-b"])
	assert_true(requests[0].hidden)
	controls._on_hide_toggled(false)
	assert_eq(requests.size(), 2)
	assert_eq(requests[1].ids, ["outer-b"])
	assert_false(requests[1].hidden)
