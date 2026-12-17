extends StaticBody3D

func _ready():
	var heights = PackedFloat32Array()
	for z in range(-200,201):
		for x in range(-200,201):
			heights.append(get_parent().ground(x,z))
	var collision = CollisionShape3D.new()
	collision.shape = HeightMapShape3D.new()
	collision.shape.map_width = 401
	collision.shape.map_depth = 401
	collision.shape.map_data = heights
	add_child(collision)
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color("657832")
	# Shared edge normals keep the boundaries of adjacent tiles invisible.
	for row in 10:
		for col in 10:
			var st = SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for z in 41:
				for x in 41:
					var gx = col*40+x
					var gz = row*40+z
					var k = gz*401+gx
					var dx = heights[k-int(gx>0)]-heights[k+int(gx<400)]
					var dz = heights[k-401*int(gz>0)]-heights[k+401*int(gz<400)]
					st.set_normal(Vector3(dx,2,dz).normalized())
					st.add_vertex(Vector3(gx-200,heights[k],gz-200))
					if x<40 and z<40:
						for j in [0,1,41,1,42,41]:st.add_index(z*41+x+j)
			var tile = MeshInstance3D.new()
			tile.mesh = st.commit()
			tile.material_override = mat
			add_child(tile)
