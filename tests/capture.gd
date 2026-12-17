extends SceneTree
func _initialize():
	change_scene_to_file("res://scenes/Meadow.tscn")
	await process_frame
	await process_frame
	if "--play" in OS.get_cmdline_user_args():current_scene.get_child(-1).play()
	for i in 5:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://capture.png")
	quit()
