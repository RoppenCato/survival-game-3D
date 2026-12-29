shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
/* over a figure: him as a shade, dark as a shape against the dusk with a pale line round him (the Shadow) */
uniform float k=0.; uniform vec3 deep=vec3(.010,.012,.022); uniform vec3 pale=vec3(.20,.25,.34);
void vertex(){ VERTEX+=NORMAL*.004; }
void fragment(){ float e=1.-abs(dot(normalize(NORMAL),normalize(VIEW))); ALBEDO=mix(deep,pale,smoothstep(.72,.98,e)*.75); ALPHA=k*mix(.80,.95,e); }
