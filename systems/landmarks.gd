extends Node3D
var rng = RandomNumberGenerator.new()
var builder = preload("res://models/plants.gd").new()
var swing = Node3D.new()
var time = 0.0
var sites = {}

func spot(x,z):
	return Vector3(x,get_parent().ground(x,z),z)

func put(mesh,p,scale_factor=1.0,limit=0):
	var obj = MeshInstance3D.new()
	obj.mesh = mesh
	obj.position = p
	obj.scale = Vector3.ONE*scale_factor
	obj.rotation.y = rng.randf()*TAU
	obj.visibility_range_end = limit
	add_child(obj)
	return obj

func solid(p,size):
	var body = StaticBody3D.new()
	var shape = CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	body.add_child(shape)
	body.position = p
	add_child(body)

func plank(p,size,angle=0.0,parent=self,color="895737"):
	var node = MeshInstance3D.new()
	node.mesh = BoxMesh.new()
	node.mesh.size = size
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://materials/wood.gdshader")
	mat.set_shader_parameter("base",Color(color)*rng.randf_range(0.75,1.12))
	node.material_override = mat
	node.position = p
	node.rotation.z = angle
	node.visibility_range_end = 145
	parent.add_child(node)

func bench(p):
	for i in 4:
		plank(p+Vector3(0,0.54,i*0.14-0.21),Vector3(2,0.085,0.13))
	for i in 3:
		plank(p+Vector3(0,0.74+i*0.15,-0.28),Vector3(2,0.13,0.07))
	for side in [-0.75,0.75]:
		for z in [-0.22,0.22]:
			plank(p+Vector3(side,0.15,z),Vector3(0.105,0.8,0.105))
		plank(p+Vector3(side,0.8,-0.32),Vector3(0.1,0.7,0.1))
	solid(p+Vector3.UP*0.45,Vector3(2,0.9,0.61))

func hut(p):
	for side in [-1,1]:
		for i in 14:
			plank(p+Vector3(2*side,1.05,i*0.29-1.9),Vector3(0.16,3.8,0.28))
			if i<5 or i>8:
				plank(p+Vector3(i*0.29-1.9,1.05,2),Vector3(0.28,3.8,0.16))
		solid(p+Vector3(2*side,1,0),Vector3(0.2,4,4))
		solid(p+Vector3(1.3*side,1,2),Vector3(1.46,4,0.2))
		for i in 17:
			plank(p+Vector3(1.14*side,3.54,i*0.3-2.4),Vector3(2.68,0.15,0.299),-side*0.53,self,"593329")
	for i in 14:
		var x = i*0.29-1.9
		var h = 5.05-abs(x)*0.57
		plank(p+Vector3(x,h/2-0.85,-2),Vector3(0.28,h,0.15))
		plank(p+Vector3(x,3.48-abs(x)*0.29,2),Vector3(0.28,1.48-abs(x)*0.57,0.15))
	solid(p+Vector3(0,1,-2),Vector3(4,4,0.2))

func _ready():
	rng.seed = 5729
	var trees = [builder.tree(false),builder.tree(false)]
	var distant = builder.tree(true)
	var blooms = [builder.flowers(Color("fffbe6")),builder.flowers(Color("ae84ff")),builder.flowers(Color("ffb516")),builder.flowers(Color("ed4b26"))]
	for i in 95:
		var center = Vector2(rng.randf_range(-187,187),rng.randf_range(-187,187))
		for j in 6:
			var v = center+Vector2(rng.randfn()*7,rng.randfn()*7)
			if v.length()<29 or abs(v.x)>195 or abs(v.y)>195: continue
			grow(spot(v.x,v.y),trees[i%2],distant,rng.randf_range(0.58,1.65))
	for v in [Vector2(7,-7),Vector2(-13,-15),Vector2(-17,-18),Vector2(16,-28),Vector2(8,-38)]:
		grow(spot(v.x,v.y),trees[0],distant,1.25)
	for i in 270:
		var x = rng.randf_range(-175,175)
		var z = rng.randf_range(-175,175)
		put(distant,spot(x,z)-Vector3.UP*0.52,0.29,90)
		var stone = SphereMesh.new()
		stone.radial_segments = 8
		stone.rings = 4
		var rock = put(stone,spot(x+2,z),rng.randf_range(0.4,1.7),102)
		rock.scale *= Vector3(1.5,0.55,1.1)
		rock.rotation.x = rng.randf_range(-0.3,0.3)
		rock.material_override = StandardMaterial3D.new()
		rock.material_override.albedo_color = Color("837a67")
		solid(rock.position,rock.scale*0.75)
	for i in 480:
		var center = Vector2(rng.randf_range(-183,183),rng.randf_range(-183,183))
		if i<10: center = Vector2(rng.randf_range(-8,8),rng.randf_range(-10,6))
		for j in 6:
			var v = center+Vector2(rng.randfn()*2,rng.randfn()*2)
			put(blooms[i%4],spot(v.x,v.y),rng.randf_range(0.7,1.27),32)
	var p = spot(3.9,-4)
	sites = {"The swing":p,"Old shelter":spot(-8,-21),"Hilltop":spot(52,26),"Forester’s hut":spot(-65,58),"West ridge":spot(-114,-91)}
	bench(spot(-3.2,-2))
	bench(sites["Hilltop"])
	bench(sites["West ridge"])
	hut(sites["Old shelter"])
	hut(sites["Forester’s hut"])
	plank(p+Vector3.UP*3.1,Vector3(3.5,0.19,0.19))
	swing.position = p+Vector3.UP*3.1
	add_child(swing)
	for sign_x in [-1,1]:
		var post = p+Vector3(sign_x*1.41,1.3,0)
		plank(post,Vector3(0.2,3.65,0.2))
		solid(post,Vector3(0.2,3.65,0.2))
		plank(Vector3(sign_x*0.47,-1.23,0),Vector3(0.032,2.46,0.032),0,swing,"cba772")
	plank(Vector3(0,-2.46,0),Vector3(1.12,0.09,0.45),0,swing)

func grow(p,mesh,lod,h):
	var obj = put(mesh,p,h,48)
	var far_tree = put(lod,p,h,270)
	far_tree.rotation = obj.rotation
	far_tree.visibility_range_begin = 48
	far_tree.cast_shadow = 0
	solid(p+Vector3.UP*2*h,Vector3(0.43,4,0.43)*h)

func _process(dt):
	time += dt
	swing.rotation.x = sin(time*1.98)*0.13
