extends Node
var wind
var rustle
var insects = []
var birds = []
var time = 0.0

func source(id,spatial=false):
	var node = AudioStreamPlayer3D.new() if spatial else AudioStreamPlayer.new()
	node.stream = load("res://audio/"+id+".wav")
	node.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	node.volume_db = -40
	add_child(node)
	if AudioServer.get_driver_name() != "Dummy": node.play(randf()*14)
	return node

func _ready():
	wind = source("wind")
	rustle = source("rustle")
	for i in 3:
		birds.append(source("finch"+str(i),true))
		insects.append(source("insects",true))
		insects[i].pitch_scale = 0.88+i*0.095

func _process(dt):
	time += dt
	var p = get_parent().player
	var light = smoothstep(-0.15,0.42,sin((get_parent().day.hour-6)*PI/12))
	var movement = min(1.0,p.velocity.length()/4) if p.is_on_floor() and p.active else 0
	wind.volume_db = -21+3*sin(time*0.6)+clamp(p.position.y*0.3,-4,4)
	rustle.volume_db = lerpf(rustle.volume_db,-57+movement*(34+4*sin(p.stride)),min(1.0,dt*11))
	for i in 3:
		var offset = Vector3.RIGHT.rotated(Vector3.UP,i*2.1+0.41)
		birds[i].position = p.position+offset*16+Vector3.UP*6
		birds[i].volume_db = -40+light*25+3*sin(p.position.z*0.08+i)
		insects[i].position = p.position-offset*9
		insects[i].volume_db = -25-light*12+sin(time+i)*2
