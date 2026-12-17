shader_type spatial;
render_mode cull_disabled, world_vertex_coords, specular_disabled;
varying vec3 tint;
uniform vec4 trail[12];
void vertex(){
	vec2 p = VERTEX.xz;
	float patchiness = sin(p.x*0.74+cos(p.y*0.6))*sin(p.y*0.46);
	float gust = sin(dot(p,vec2(0.55,0.38))-TIME*1.94)+0.4*sin(p.y*1.7-TIME*3.0);
	vec2 force = vec2(0.085+gust*0.066,0.032*sin(TIME*3.2+p.x*2.7));
	float press = 0.0;
	vec2 away = vec2(0.0);
	if(distance(p,trail[0].xz)<13.0){
		for(int i=0;i<12;i++){
			vec2 delta = p-trail[i].xz;
			float f = (1.0-smoothstep(0.1,1.35,length(delta)))*(1.0-float(i)/12.0)*trail[i].w*(1.0-smoothstep(0.35,1.35,trail[i].y-VERTEX.y));
			if(f>press){press=f;away=delta/max(0.12,length(delta));}
		}
	}
	VERTEX.xz += (force+away*press*0.39)*UV.y*UV.y;
	VERTEX.y -= press*0.29*UV.y;
	NORMAL = normalize(NORMAL+vec3(force.x,0.0,force.y));
	tint = mix(vec3(0.033,0.066,0.008),mix(vec3(0.2,0.39,0.046),vec3(0.61,0.61,0.15),0.48+0.45*patchiness),UV.y);
}
void fragment(){
	ALBEDO = tint;
	BACKLIGHT = tint*0.65;
	ROUGHNESS = 0.88;
}
