shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
/* A piece of building for its picture on the board: its own colours in the same morning light at every hour, the shadow cooler than the light. */
instance uniform vec4 tint = vec4(1.0);   // what is white and has its colour from the game
varying vec3 vC;
varying vec3 vN;
void vertex() {
	vC = pow(CUSTOM0.rgb, vec3(2.2)) * tint.rgb;
	vN = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}
void fragment() {
	vec3 n = normalize(vN);
	float l = dot(n, normalize(vec3(0.42, 0.78, 0.55)));
	float lit = smoothstep(0.20, 0.34, l) * 0.62 + smoothstep(0.62, 0.78, l) * 0.38;
	vec3 shade = vC * vec3(0.50, 0.54, 0.74);
	vec3 light = vC * vec3(1.50, 1.38, 1.14);
	ALBEDO = mix(shade, light, lit);
}
