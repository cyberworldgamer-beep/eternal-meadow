extends Node3D
var rng = RandomNumberGenerator.new()
var types = []
var tiles = {}
var quality = 1
var last = Vector2i(999,999)
var mat = ShaderMaterial.new()
var history = PackedVector4Array()
var elapsed = 0.0

func _ready():
	rng.seed = 871
	history.resize(12)
	mat.shader = preload("res://shaders/grass.gdshader")
	for lod in 3:
		var s = SurfaceTool.new()
		s.begin(Mesh.PRIMITIVE_TRIANGLES)
		var steps = [4,2,1][lod]
		for b in [34,20,12][lod]:
			var axis = Vector3.RIGHT.rotated(Vector3.UP,rng.randf()*TAU)
			var bend = axis.cross(Vector3.UP)*rng.randf_range(-0.25,0.25)
			var base = Vector3(rng.randf()-0.5,-0.09,rng.randf()-0.5)
			var h = rng.randf_range(0.28,0.82)
			var width = rng.randf_range(0.007,0.017)*[1.0,1.8,3.8][lod]
			for j in steps:
				for p in [0,1,2,1,3,2]:
					var t = (j+floor(p/2.0))/steps
					s.set_uv(Vector2(p%2,t))
					s.set_normal((Vector3.UP+bend*t).normalized())
					s.add_vertex(base+Vector3.UP*h*t+bend*t*t+axis*width*(p%2*2-1)*(1.02-t*t))
		types.append(s.commit())
		types.back().surface_set_material(0,mat)

func chunk(k):
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = types[2]
	mm.instance_count = 208
	rng.seed = hash(k)
	var origin = Vector3(k.x*8,0,k.y*8)
	for i in mm.instance_count:
		var p = Vector3(rng.randf()*8,0,rng.randf()*8)
		var x = origin.x+p.x
		var z = origin.z+p.z
		p.y = get_parent().ground(x,z)
		var h = (0.92+0.29*sin(x*0.8+cos(z))+0.18*sin(z*1.6))*rng.randf_range(0.6,1.24)
		for hut in [Vector2(-8,-21),Vector2(-65,58)]:
			if abs(x-hut.x)<2.35 and abs(z-hut.y)<2.35:h = 0.02
		mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3(1,h,1)),p))
	var node = MultiMeshInstance3D.new()
	node.multimesh = mm
	node.position = origin
	node.extra_cull_margin = 1.4
	add_child(node)
	tiles[k] = node

func _process(_dt):
	var pos = get_parent().player.position
	elapsed += _dt
	if elapsed >= 0.095:
		elapsed = 0.0
		for i in range(11,0,-1):history[i] = history[i-1]
	history[0] = Vector4(pos.x,pos.y,pos.z,1)
	mat.set_shader_parameter("trail",history)
	var center = Vector2i(floor(pos.x/8),floor(pos.z/8))
	if last == center:return
	last = center
	var radius = [4,6,8,10][quality]
	for k in tiles.keys():
		if k.distance_to(center)>radius:
			tiles[k].queue_free()
			tiles.erase(k)
	for x in range(-radius,radius+1):
		for z in range(-radius,radius+1):
			var k = center+Vector2i(x,z)
			var d = k.distance_to(center)
			if d>radius:continue
			if not tiles.has(k):chunk(k)
			var lod = 0 if d<1.5 else (1 if d<3.5 else 2)
			var node = tiles[k]
			node.multimesh.mesh = types[lod]
			node.multimesh.visible_instance_count = int([142,84,53][lod]*[0.62,1.0,1.23,1.46][quality])
			node.cast_shadow = 1 if lod==0 and quality>0 else 0
