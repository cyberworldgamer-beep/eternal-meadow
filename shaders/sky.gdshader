shader_type sky;
uniform sampler2D clouds : repeat_enable, filter_linear_mipmap;
uniform vec3 zenith : source_color;
uniform vec3 horizon : source_color;
uniform float daylight;
uniform float drift;
void sky(){
	vec3 ray = EYEDIR;
	float h = max(0.0,ray.y);
	vec3 sky_color = mix(horizon,zenith,pow(smoothstep(0.0,0.84,h),0.38));
	float d = distance(ray,LIGHT0_DIRECTION);
	vec3 warmth = mix(vec3(0.43,0.59,0.95),vec3(1.0,0.66,0.26),daylight);
	sky_color += warmth*(0.04+daylight)*(0.28*exp(-3.8*d)+1.2*exp(-21.0*d));
	sky_color += warmth*(1.0-smoothstep(0.011,0.014,d))*(1.1+daylight*10.0);
	vec2 uv = ray.xz/(h+0.045)*vec2(0.105,0.18)+vec2(drift,0.0);
	float field = texture(clouds,uv).r*0.78+texture(clouds,uv*3.1).r*0.22;
	float cover = smoothstep(0.53,0.74,field)*smoothstep(0.025,0.25,h);
	vec3 cloud = mix(horizon,vec3(1.0,0.92,0.81),0.68*daylight)*(1.26-field*0.63);
	COLOR = mix(sky_color,cloud+warmth*exp(-d*6.0)*daylight,cover*0.86);
}
