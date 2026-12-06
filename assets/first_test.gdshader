shader_type canvas_item;

int subtract(int bigger, int smaller){
	
	return bigger - smaller;
}
uniform float speed: hint_range(0.,10.) = 1.;

void vertex() {
	float leftover = TIME;
	int lol = subtract(100,5);
	VERTEX += vec2(cos(leftover* speed)*500.,sin(leftover*speed)* 100.);
	//VERTEX = vec2(TIME);

	
	// Called for every vertex the material is visible on.
}

void fragment() {
	
	COLOR.rb = COLOR.rb * 1.2;
	COLOR.ga = vec2(sin(TIME) * .7,sin(TIME) + 1. );
	COLOR.r -= cos(TIME) * .5;
	
	
	float mix_pct = (sin(TIME * 3.0));
	vec4 out_col = mix( vec4(0.3,0.3,0.6,1.), vec4(0.3,0.6,0.3,1.), mix_pct );
	COLOR = texture(TEXTURE,UV) * out_col;
	//COLOR = texture(TEXTURE,vec2((UV.x*sin(TIME)), (UV.y)));
}

//void light() {
	// Called for every pixel for every light affecting the CanvasItem.
	// Uncomment to replace the default light processing function with this one.
//}
