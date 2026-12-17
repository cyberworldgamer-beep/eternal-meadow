extends SceneTree
func _initialize():
	change_scene_to_file("res://scenes/Meadow.tscn")
	for i in 4:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://capture.png")
	quit()
