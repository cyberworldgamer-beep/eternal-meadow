extends CharacterBody3D

@onready var cam = $Camera
var sensitivity = 0.002
var invert = false
var stride = 0.0
var active = true
var bindings = [KEY_W,KEY_S,KEY_A,KEY_D,KEY_SPACE,KEY_SHIFT,KEY_CTRL]
var keys = ["forward","back","left","right","jump","run","duck"]

func _ready():
	var c = CollisionShape3D.new()
	c.shape = CapsuleShape3D.new()
	c.shape.radius = 0.32
	c.shape.height = 1.75
	c.position.y = 0.88
	add_child(c)
	floor_snap_length = 0.45
	for i in keys.size():
		InputMap.add_action(keys[i])
		bind(i,bindings[i])
		var e = InputEventJoypadMotion.new()
		e.axis = [1,1,0,0][i] if i<4 else 0
		e.axis_value = [-1,1,-1,1][i] if i<4 else 0
		if i<4:
			InputMap.action_add_event(keys[i],e)
		else:
			var b = InputEventJoypadButton.new()
			b.button_index = [JOY_BUTTON_A,JOY_BUTTON_LEFT_STICK,JOY_BUTTON_B][i-4]
			InputMap.action_add_event(keys[i],b)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func bind(i,k):
	bindings[i] = k
	for old in InputMap.action_get_events(keys[i]):
		if old is InputEventKey:
			InputMap.action_erase_event(keys[i],old)
	var e = InputEventKey.new()
	e.physical_keycode = k
	InputMap.action_add_event(keys[i],e)

func look(v):
	rotate_y(-v.x)
	cam.rotation.x = clamp(cam.rotation.x+v.y*(1 if invert else -1),-1.48,1.48)

func _unhandled_input(e):
	if active and e is InputEventMouseMotion:
		look(e.relative*sensitivity)

func _physics_process(dt):
	if not active: return
	var stick = Vector2(Input.get_joy_axis(0,2),Input.get_joy_axis(0,3))
	if stick.length()>0.16: look(stick*dt*2.2)
	var move = Input.get_vector("left","right","forward","back")
	var low = Input.is_action_pressed("duck")
	var speed = 1.65 if low else (6.6 if Input.is_action_pressed("run") else 3.4)
	var target = basis*Vector3(move.x,0,move.y)*speed
	velocity.x = move_toward(velocity.x,target.x,dt*22)
	velocity.z = move_toward(velocity.z,target.z,dt*22)
	if is_on_floor():
		stride += move.length()*dt*speed*2.8
		velocity.y = 5.3 if Input.is_action_just_pressed("jump") else 0.0
	else: velocity.y -= dt*15
	move_and_slide()
	position.x = clampf(position.x,-185,185)
	position.z = clampf(position.z,-185,185)
	var capsule = get_child(1)
	capsule.shape.height = 1.12 if low else 1.75
	capsule.position.y = capsule.shape.height*0.5+0.005
	cam.position.y = lerpf(cam.position.y,(0.99 if low else 1.63)+sin(stride)*0.032*move.length(),1-exp(-12*dt))
