extends GutTest


func test_menu_start_action_is_wired_to_loadable_viewer() -> void:
	var menu: Control = (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	add_child_autofree(menu)
	var start_button: Button = menu.get_node("StartButton")
	assert_true(start_button.pressed.is_connected(Callable(menu, "_on_start_button_pressed")))
	assert_not_null(load("res://scenes/viewer.tscn"))


func test_main_menu_displays_configured_project_version() -> void:
	var menu: Control = (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	add_child_autofree(menu)
	assert_eq(menu.get_node("VersionLabel").text, "Version 0.1.0")


func test_viewer_has_a_folder_picker_for_runtime_packages() -> void:
	var viewer: Node3D = (load("res://scenes/viewer.tscn") as PackedScene).instantiate()
	add_child_autofree(viewer)
	var picker: FileDialog = viewer.get_node("PackagePicker")
	var choose_button: Button = viewer.get_node("Overlay/ChoosePackageButton")
	assert_eq(picker.file_mode, FileDialog.FILE_MODE_OPEN_DIR)
	assert_true(choose_button.pressed.is_connected(Callable(viewer, "_on_choose_package_pressed")))
	assert_true(picker.dir_selected.is_connected(Callable(viewer, "_on_package_folder_selected")))
	var about_button: Button = viewer.get_node("Overlay/AboutButton")
	assert_true(about_button.pressed.is_connected(Callable(viewer, "_on_about_pressed")))
	assert_not_null(viewer.get_node("Overlay/AboutPanel"))
