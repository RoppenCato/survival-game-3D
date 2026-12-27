shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
/* a foot's mark in the sand */
varying vec2 vQ; varying float vK;
void vertex(){ vQ=VERTEX.xz; vK=INSTANCE_CUSTOM.r; POSITION=PROJECTION_MATRIX*(MODELVIEW_MATRIX*vec4(VERTEX,1.)); POSITION.z+=POSITION.w*.0004; }
void fragment(){ float h=length((vQ-vec2(0.,-.55))*vec2(1.5,2.4)), f=length((vQ-vec2(0.,.34))*vec2(1.12,1.7)), w=length((vQ-vec2(.10,-.08))*vec2(1.75,1.30)); float d=min(min(h,f),w), a=1.-smoothstep(.72,1.,d); float rim=smoothstep(.72,.95,d)*(1.-smoothstep(.98,1.18,d)); if(a+rim<.02) discard; ALBEDO=mix(vec3(.80,.66,.46),vec3(.20,.14,.09),a); ALPHA=max(a*.50,rim*.28)*vK; }
