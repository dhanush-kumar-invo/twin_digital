extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var path := OS.get_cmdline_user_args()[0]
	var player := VideoStreamPlayer.new()
	var stream := VideoStreamTheora.new()
	stream.file = path
	player.stream = stream
	root.add_child(player)
	player.play()
	for i in 3:
		await create_timer(1.0).timeout
		await RenderingServer.frame_post_draw
		var texture := player.get_video_texture()
		if texture == null or texture.get_width() == 0:
			quit(2)
			return
		var image := texture.get_image()
		var result := image.save_png(path.get_base_dir().path_join("movie-frame-%d.png" % i))
		print("FRAME ", i, " ", image.get_size(), " SAVE=", result)
	quit(0)
