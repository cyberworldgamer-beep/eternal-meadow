extends Node3D
@onready var player = $Walker
var day
var grass
var props
var noise = FastNoiseLite.new()

func ground(x,z):
	return 4.0*sin(x*0.045)*sin(z*0.06)+2.4*sin(z*0.063)+noise.get_noise_2d(x,z)*3.2+smoothstep(70,200,Vector2(x,z).length())*21

func _ready():
	noise.seed = 5729
	noise.frequency = 0.026
	noise.fractal_octaves = 3
	player.position = Vector3(0,ground(0,6)+0.1,6)
	add_child(preload("res://systems/terrain.gd").new())
	day = preload("res://environment/day.gd").new()
	add_child(day)
	grass = preload("res://systems/grass.gd").new()
	add_child(grass)
	props = preload("res://systems/landmarks.gd").new()
	add_child(props)
	add_child(preload("res://audio/field.gd").new())
	add_child(preload("res://ui/menu.gd").new())
