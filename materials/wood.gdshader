shader_type spatial;
uniform vec3 base : source_color;
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
	float strand=local.x+local.z+0.006*sin(12.0*local.y+local.x*39.0);
	float grain=sin(strand*211.0+sin(strand*54.0)*2.8+1.6*sin(local.y*3.4));
	ALBEDO=base*(0.92+0.13*grain+0.07*sin(553.0*strand));
	ROUGHNESS=0.82;
}
