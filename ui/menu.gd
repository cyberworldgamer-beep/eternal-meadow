extends CanvasLayer
var panel = Control.new()
var list = VBoxContainer.new()
var notice = Label.new()
var world
var player
var found = []
var config = ConfigFile.new()
var config_path = "user://meadow.cfg"
var pending = -1
var started = false
var page = ""
var gold = Color("fbd990")
var cream = Color("fff9e9")
var sizes = [Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080),Vector2i(2560,1440)]
var serif = preload("res://assets/LiberationSerif-Italic.ttf")

func _ready():
	world = get_parent()
	player = world.player
	config.load(config_path)
	for i in player.keys.size():player.bind(i,read(player.keys[i],player.bindings[i]))
	player.sensitivity = read("sensitivity",0.002)
	player.invert = read("invert",false)
	quality(read("quality",1))
	volume(read("volume",0.68))
	if config.has_section_key("game","size"):resize(read("size",0))
	if read("full",false):fullscreen(true)
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var layer = TextureRect.new()
	var gradient = GradientTexture2D.new()
	gradient.gradient = Gradient.new()
	gradient.gradient.offsets = PackedFloat32Array([0,0.28,0.67,1])
	gradient.gradient.colors = PackedColorArray([Color("101c19e8"),Color("142521b2"),Color("121f1d0a"),Color("151f1800")])
	layer.texture = gradient
	panel.add_child(layer)
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.add_child(list)
	list.position = Vector2(145,150)
	list.add_theme_constant_override("separation",10)
	add_child(notice)
	notice.position = Vector2(0,875)
	notice.size.x = 1920
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.add_theme_font_size_override("font_size",32)
	notice.add_theme_color_override("font_shadow_color",Color.BLACK)
	notice.add_theme_constant_override("shadow_offset_y",2)
	show_page("")

func read(k,d):
	return config.get_value("game",k,d)

func save(k,v):
	config.set_value("game",k,v)
	config.save(config_path)

func quality(q):
	world.grass.quality = q
	world.grass.last = Vector2i(999,999)
	var env = world.day.environment
	env.volumetric_fog_enabled = q>=1
	env.ssao_enabled = q>=1
	env.ssil_enabled = q>=2
	env.glow_enabled = q>=1
	world.day.sun.directional_shadow_max_distance = [38,62,90,135][q]
	get_viewport().scaling_3d_scale = [0.65,0.84,1.0,1.0][q]
	get_viewport().msaa_3d = Viewport.MSAA_2X if q==3 else Viewport.MSAA_DISABLED
	RenderingServer.directional_shadow_atlas_set_size([1024,2048,4096,4096][q],true)
	save("quality",q)

func resize(i):
	get_window().size = sizes[i]
	get_window().move_to_center()
	save("size",i)

func fullscreen(on):
	get_window().mode = Window.MODE_FULLSCREEN if on else Window.MODE_WINDOWED
	save("full",on)

func volume(v):
	AudioServer.set_bus_volume_db(0,linear_to_db(max(v,0.0001)))
	save("volume",v)

func label(text,sz,fancy=false):
	var l = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size",sz)
	l.add_theme_color_override("font_color",cream if fancy else gold)
	if fancy:l.add_theme_font_override("font",serif)
	list.add_child(l)
	return l

func button(title,action):
	var b = Button.new()
	b.flat = true
	b.text = title
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size",32)
	b.custom_minimum_size = Vector2(420,58)
	for k in ["normal","hover","pressed","focus"]:
		b.add_theme_stylebox_override(k,StyleBoxEmpty.new())
	b.add_theme_color_override("font_color",cream)
	for k in ["font_hover_color","font_focus_color","font_pressed_color"]:
		b.add_theme_color_override(k,gold)
	b.pressed.connect(action)
	b.mouse_entered.connect(b.grab_focus)
	b.focus_entered.connect(func():b.text="✦   "+title)
	b.focus_exited.connect(func():b.text=title)
	list.add_child(b)
	return b

func slider(value,action):
	var s = HSlider.new()
	s.max_value = 1
	s.step = 0.01
	s.value = value
	s.custom_minimum_size = Vector2(420,60)
	s.value_changed.connect(action)
	list.add_child(s)

func show_page(id):
	if id!="Settings":pending = -1
	page = id
	panel.show()
	player.active = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()
	label("E  T  E  R  N  A  L",29)
	label("Meadow" if id=="" else id,154 if id=="" else 86,true)
	var line = ColorRect.new()
	line.color = gold
	line.custom_minimum_size = Vector2(0,2)
	list.add_child(line)
	label(" ",16)
	match id:
		"":
			button("Resume" if started else "Play",play)
			for item in ["Settings","Graphics","Audio"]:
				button(item,show_page.bind(item))
			button("Exit",get_tree().quit)
		"Settings":
			label("MOUSE SENSITIVITY",20)
			slider(player.sensitivity/0.006,func(v):
				player.sensitivity = maxf(0.0002,v*0.006)
				save("sensitivity",player.sensitivity))
			button("Invert Y    "+("On" if player.invert else "Off"),func():
				player.invert = not player.invert
				save("invert",player.invert)
				show_page(id))
			for i in player.keys.size():
				var title = player.keys[i].capitalize()+"     "+OS.get_keycode_string(player.bindings[i])
				button("Press a key…" if pending==i else title,rebind.bind(i))
		"Graphics":
			var q = read("quality",1)
			var n = read("size",0)
			button("Quality     "+["Low","Medium","High","Ultra"][q],func():
				quality((q+1)%4)
				show_page(id))
			button("Window     %d × %d"%[sizes[n].x,sizes[n].y],func():
				fullscreen(false)
				resize((n+1)%4)
				show_page(id))
			button("Fullscreen     "+("On" if read("full",false) else "Off"),func():
				fullscreen(not read("full",false))
				show_page(id))
		"Audio":
			label("MASTER VOLUME",20)
			slider(read("volume",0.68),volume)
	if id!="":button("Back",show_page.bind(""))
	for child in list.get_children():
		if child.focus_mode == Control.FOCUS_ALL:
			child.grab_focus()
			break
	list.reset_size()

func rebind(i):
	pending = i
	show_page(page)

func play():
	panel.hide()
	started = true
	player.active = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(e):
	if pending>=0 and e is InputEventKey and e.pressed:
		if e.keycode not in [KEY_ESCAPE,KEY_TAB,KEY_T]:
			var other = player.bindings.find(e.physical_keycode)
			if other>=0:
				player.bind(other,player.bindings[pending])
				save(player.keys[other],player.bindings[other])
			player.bind(pending,e.physical_keycode)
			save(player.keys[pending],e.physical_keycode)
		pending = -1
		show_page(page)
		get_viewport().set_input_as_handled()
	elif (e.is_action_pressed("ui_cancel") and (panel.visible or e is InputEventKey)) or e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_START:
		if not panel.visible or page!="": show_page("")
		elif started:play()
		get_viewport().set_input_as_handled()

func _process(dt):
	if panel.visible:return
	if Input.is_physical_key_pressed(KEY_TAB) or Input.is_joy_button_pressed(0,JOY_BUTTON_RIGHT_SHOULDER):
		var nearest = INF
		for id in world.props.sites:
			var delta = world.props.sites[id]-player.position
			if id not in found and delta.length()<nearest:
				nearest = delta.length()
				var angle = rad_to_deg(atan2(delta.dot(player.basis.x),delta.dot(-player.basis.z)))
				var heading = "Ahead" if abs(angle)<8 else ("Right" if angle>0 else "Left")
				notice.text = "%s     ·     %d m     ·     %s  %d°" % [id,nearest,heading,abs(angle)]
				notice.modulate.a = 1
	notice.modulate.a = max(0,notice.modulate.a-dt*0.23)
	for id in world.props.sites:
		if id not in found and player.position.distance_to(world.props.sites[id])<5:
			found.append(id)
			notice.text = id+"     ·     %d / 5"%found.size()
			if found.size()==5:notice.text += "     ·     All landmarks discovered"
			notice.modulate.a = 1
