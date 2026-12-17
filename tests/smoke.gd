extends SceneTree

func _initialize():
	var t = Time.get_ticks_msec()
	change_scene_to_file("res://scenes/Meadow.tscn")
	await process_frame
	await process_frame
	var w = current_scene
	var ui = w.get_child(-1)
	var p = w.player
	print("Scene ready ms ", Time.get_ticks_msec()-t)
	for name in ["Audio","Settings","Graphics",""]:
		ui.show_page(name)
		assert(ui.page==name)
	for q in [0,2,3,1]:
		ui.quality(q)
		await process_frame
		await process_frame
		print("Preset ",q," tiles ",w.grass.tiles.size())
		assert(w.grass.tiles.size()>40)
	ui.play()
	for i in 12:await physics_frame
	assert(p.is_on_floor())
	var z = p.position.z
	Input.action_press("forward")
	for i in 60:await physics_frame
	Input.action_release("forward")
	print("Moved ",z-p.position.z," m")
	assert(z-p.position.z>2.0)
	Input.action_press("jump")
	await physics_frame
	await physics_frame
	assert(p.velocity.y>1)
	Input.action_release("jump")
	print("PASS")
	quit()
