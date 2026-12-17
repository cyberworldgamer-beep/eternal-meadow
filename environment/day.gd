extends WorldEnvironment
var sun = DirectionalLight3D.new()
var hour = 17.12
var sky_mat = ShaderMaterial.new()
var timer = 0.0

func _ready():
	environment = Environment.new()
	var env = environment
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	sky_mat.shader = preload("res://shaders/sky.gdshader")
	sky_mat.set_shader_parameter("clouds",preload("res://textures/clouds.tres"))
	env.sky.sky_material = sky_mat
	env.sky.radiance_size = Sky.RADIANCE_SIZE_128
	env.fog_sky_affect = 0.22
	env.volumetric_fog_sky_affect = 0.35
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.09
	env.fog_enabled = true
	env.fog_density = 0.0025
	env.fog_sun_scatter = 0.18
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.002
	env.volumetric_fog_length = 65
	env.volumetric_fog_anisotropy = 0.72
	env.volumetric_fog_ambient_inject = 0.1
	env.glow_enabled = true
	env.glow_intensity = 0.48
	env.ssao_enabled = true
	env.ssil_enabled = true
	add_child(sun)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 85
	sun.light_angular_distance = 0.68
	sun.light_volumetric_fog_energy = 0.22
	update_light()

func _process(dt):
	if not get_parent().player.active:return
	var fast = Input.is_physical_key_pressed(KEY_T) or Input.is_joy_button_pressed(0,JOY_BUTTON_LEFT_SHOULDER)
	hour = fmod(hour+dt*(1.4 if fast else 1.0/90.0),24)
	timer += dt
	if timer>0.15:
		timer = 0
		update_light()

func update_light():
	var a = (hour-6)*PI/12
	var elevation = sin(a)
	var daylight = smoothstep(-0.15,0.22,elevation)
	var gold = 1.0-smoothstep(0.0,0.56,abs(elevation))
	var horizon = Color("bedced").lerp(Color("ffb178"),gold)*daylight+Color("172541")
	sky_mat.set_shader_parameter("zenith",Color("101530").lerp(Color("316eaa"),daylight))
	sky_mat.set_shader_parameter("horizon",horizon)
	sky_mat.set_shader_parameter("daylight",daylight)
	sky_mat.set_shader_parameter("drift",hour*0.09)
	environment.ambient_light_color = Color("405782").lerp(Color("d4e4ff"),daylight)
	environment.ambient_light_energy = 0.23+daylight*0.22
	environment.fog_light_color = horizon
	sun.rotation = Vector3(-asin(abs(elevation)*0.92),PI+0.38+cos(a)*0.54+(PI if hour<12 else 0.0),0)
	sun.light_color = Color("fff5dc").lerp(Color("ff974b"),gold) if elevation>0 else Color("8baaff")
	sun.light_energy = smoothstep(0,0.25,abs(elevation))*(1.94 if elevation>0 else 0.14)
