shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
/* a raven's feather: black with a cold sheen of blue along its vane, a quill down its middle and a dark edge. UV.x across it (-1 to 1), UV.y from root to tip */
varying vec2 q; varying float s;
void vertex(){ q=UV; s=COLOR.r; }
void fragment(){
	float a=abs(q.x), barb=.5+.5*sin((q.y*34.-a*7.)*3.);
	vec3 c=mix(vec3(.020,.021,.030),vec3(.036,.046,.080),smoothstep(.1,.75,a)*(1.-smoothstep(.75,1.,a))*(.55+.45*s));
	c=mix(c,vec3(.062,.084,.140),(1.-smoothstep(.0,.55,abs(a-.42)))*smoothstep(.25,.9,q.y)*(.35+.25*barb)*s);
	c=mix(c,vec3(.13,.13,.15),(1.-smoothstep(.03,.09,a))*.8);
	ALBEDO=mix(c,vec3(.006,.006,.010),smoothstep(.86,.97,a)); if(!FRONT_FACING) NORMAL=-NORMAL; }
void light(){ DIFFUSE_LIGHT+=(.35+.65*clamp(dot(NORMAL,LIGHT)*.5+.5,0.,1.))*ATTENUATION*LIGHT_COLOR/PI; }
