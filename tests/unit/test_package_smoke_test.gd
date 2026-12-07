extends GutTest

const SmokeTest = preload("res://core/package_smoke_test.gd")


func test_smoke_arguments_without_flag_leave_normal_startup_enabled() -> void:
	var parsed: Dictionary = SmokeTest.parse_arguments(PackedStringArray(["--other-option"]))
	assert_false(parsed.requested)
	assert_true(parsed.valid)


func test_smoke_arguments_accept_flag_and_package_folder() -> void:
	var parsed: Dictionary = SmokeTest.parse_arguments(PackedStringArray(["--smoke-test", "content/open-car"]))
	assert_true(parsed.requested)
	assert_true(parsed.valid)
	assert_eq(parsed.folder, "content/open-car")


func test_smoke_arguments_reject_missing_folder() -> void:
	var parsed: Dictionary = SmokeTest.parse_arguments(PackedStringArray(["--smoke-test"]))
	assert_true(parsed.requested)
	assert_false(parsed.valid)
	assert_eq(parsed.error, "Usage: --smoke-test <package-folder>")


func test_smoke_arguments_reject_extra_or_misordered_values() -> void:
	var extra: Dictionary = SmokeTest.parse_arguments(PackedStringArray(["--smoke-test", "content/open-car", "unexpected"]))
	var misplaced: Dictionary = SmokeTest.parse_arguments(PackedStringArray(["content/open-car", "--smoke-test"]))
	assert_false(extra.valid)
	assert_false(misplaced.valid)
