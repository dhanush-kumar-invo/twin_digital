extends RefCounted

const FALLBACK := "VR unavailable. Start Meta Horizon Link and check the active OpenXR runtime. Desktop mode is available."
const NOTICE := &"vr_desktop_notice"

static func requested(args: PackedStringArray) -> bool:
	return args.has("--vr")

static func initialize_runtime() -> bool:
	if DisplayServer.get_name() == "headless":
		return false
	var runtime := XRServer.find_interface("OpenXR")
	return runtime != null and (runtime.is_initialized() or runtime.initialize())
