extends RefCounted
var r = RandomNumberGenerator.new()
var s = SurfaceTool.new()
var mat = StandardMaterial3D.new()

func _init():
	r.seed = 420
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.94

func start():
	s = SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	s.set_material(mat)

func tri(a,b,c,col,n):
	for v in [a,b,c]:
		s.set_color(col)
		s.set_normal(n)
		s.add_vertex(v)

func branch(a,b,w,col):
	var dir = (b-a).normalized()
	var side = dir.cross(Vector3.RIGHT).normalized()*w
	for i in 7:
		var u = side.rotated(dir,TAU*i/7)
		var v = side.rotated(dir,TAU*(i+1)/7)
		var n = (u+v).normalized()
		tri(a+u,a+v,b+u*0.52,col,n)
		tri(b+u*0.52,a+v,b+v*0.52,col,n)

func tree(far):
	start()
	var bark = Color("594134")
	branch(Vector3.DOWN*0.6,Vector3.UP*5,0.31,bark)
	for i in 24:
		var a = Vector3.UP*(1.55+i*0.134)
		var b = a+Vector3(r.randf_range(1.0,3.3)*(1.0-i*0.024),r.randf_range(1.4,3.5),0).rotated(Vector3.UP,i*2.4)
		branch(a,b,0.12,bark)
		var base = Color("48651c").lerp(Color("94a13b"),r.randf())
		for j in (20 if far else 310):
			var offset = Vector3(r.randfn(),r.randfn()*0.7,r.randfn()).limit_length(1.65)
			var p = b+offset
			var x = Vector3.RIGHT.rotated(Vector3.UP,r.randf()*TAU)*(0.65 if far else 0.16)
			var y = Vector3(r.randf_range(-1,1),r.randf_range(-0.65,0.95),r.randf_range(-1,1))*x.length()
			var n = (offset+Vector3.UP*0.7).normalized()
			var col = base*r.randf_range(0.52,1.18)
			tri(p-x,p+y,p+x,col,n)
			tri(p-x,p+x,p-y,col,n)
	return s.commit()

func flowers(col):
	start()
	for i in 7:
		var p = Vector3(r.randf()-0.5,0,r.randf()-0.5)
		var top = p+Vector3(r.randf()*0.18,r.randf_range(0.42,0.92),0)
		branch(p-Vector3.UP*0.12,top,0.005,Color("748332"))
		for j in 8:
			var u = Vector3(0.055,0.018,0).rotated(Vector3.UP,j*TAU/8)
			var v = u.cross(Vector3.UP)*0.41
			var n = Vector3.UP
			tri(top,top+u-v,top+u+v,col,n)
			tri(top+v,top-v,top+u*0.38+n*0.012,Color("ffb217"),n)
	return s.commit()
