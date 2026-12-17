shader_type spatial;
render_mode cull_disabled, world_vertex_coords, specular_disabled;
varying vec3 tint;
void vertex(){
	vec2 p = VERTEX.xz;
	float patchiness = sin(p.x*0.74+cos(p.y*0.6))*sin(p.y*0.46);
	tint = mix(vec3(0.033,0.066,0.008),mix(vec3(0.2,0.39,0.046),vec3(0.61,0.61,0.15),0.48+0.45*patchiness),UV.y);
}
void fragment(){
	ALBEDO = tint;
	BACKLIGHT = tint*0.65;
	ROUGHNESS = 0.88;
}
