extends GutTest

const SIZES := ["1920x1080", "1366x768"]
var _runs := {}

func before_all() -> void:
	for resolution in SIZES:
		var output_dir := ProjectSettings.globalize_path("user://presenter-rehearsal/" + resolution)
		var output: Array = []
		var args := PackedStringArray([
			"--path", ProjectSettings.globalize_path("res://"),
			"--resolution", resolution, "--quit-after", "2400",
			"--script", "res://tests/unit/presenter_rehearsal_driver.gd", "--", output_dir
		])
		var result := OS.execute(OS.get_executable_path(), args, output, true)
		var transcript := "".join(PackedStringArray(output))
		_runs[resolution] = {"exit": result, "text": transcript}
		print("PRESENTER_REHEARSAL ", resolution, " exit=", result, "\n", transcript)

func _check_moment(markers: Array[String]) -> void:
	for resolution in SIZES:
		var run: Dictionary = _runs[resolution]
		assert_eq(run.exit, 0, resolution)
		assert_true(run.text.contains("FINAL_FAILURES=[]"), resolution)
		assert_false(run.text.contains("SCRIPT ERROR"), resolution)
		for marker in markers:
			assert_true(run.text.contains("PASS " + marker + " "), "%s: %s" % [resolution, marker])

func test_presenter_orbit_and_zoom() -> void:
	_check_moment(["orbit-zoom"])

func test_presenter_tree_selection() -> void:
	_check_moment(["tree-pick"])

func test_presenter_viewport_selection() -> void:
	_check_moment(["viewport-pick"])

func test_presenter_hide_selected_assemblies() -> void:
	_check_moment(["hide"])

func test_presenter_isolate_and_restore() -> void:
	_check_moment(["isolation-active", "isolation-restored"])

func test_presenter_explode_and_reset() -> void:
	_check_moment(["explode-fits", "explode-reset"])

func test_presenter_guided_lesson() -> void:
	_check_moment(["layout-active-panels", "lesson-step"])

func test_presenter_package_swap() -> void:
	_check_moment(["picker-open", "swap"])

func test_presenter_credits() -> void:
	_check_moment(["about"])

func test_presenter_return_to_opening() -> void:
	_check_moment(["return"])
