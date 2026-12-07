extends SceneTree

const LoaderScript = preload("res://core/content_package_loader.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1:
		push_error("Usage: --script res://tools/verify_external_package.gd -- <package-folder>")
		quit(2)
		return
	var folder := args[0]
	var result: Dictionary = LoaderScript.new().load_package(folder)
	if not result.get("ok", false):
		for error in result.get("errors", []):
			push_error(String(error))
		quit(1)
		return
	var model: Node3D = result.model
	print("PASS: external package loaded through ContentPackageLoader")
	print("PACKAGE_FOLDER=%s" % folder)
	print("PACKAGE_NAME=%s" % String(result.manifest.get("name", "")))
	print("ROOT_NODE_COUNT=%d" % model.get_child_count())
	model.free()
	quit(0)
