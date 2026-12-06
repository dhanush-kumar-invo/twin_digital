extends SceneTree

const AuditorScript = preload("res://tools/package_auditor.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var json_output := args.has("--json")
	args.erase("--json")
	if args.size() != 1 or args[0] == "--help":
		print("Usage: godot --headless --path . --script res://tools/audit_package.gd -- [--json] <package-folder>")
		quit(0 if args.size() == 1 and args[0] == "--help" else 2)
		return
	var auditor = AuditorScript.new()
	var report: Dictionary = auditor.audit_package(args[0])
	if json_output:
		print(JSON.stringify(report, "\t"))
	else:
		print(auditor.format_report(report))
	quit(auditor.exit_code_for_report(report))
