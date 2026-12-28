shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
/* a puff of dust off the ground: soft, ragged, it rolls out and thins away; as dark as the hour (smoke.gdshader's way) */
#include "res://shaders/common.gdshaderinc"
uniform float t=0.; uniform float s=0.; uniform float size=.5; uniform float white=0.; varying vec2 vQ;
void vertex(){ vQ=UV*2.-1.; float o=1.-pow(1.-t,3.); vec4 p=MODELVIEW_MATRIX*vec4(0.,(.12+.40*o)*size,0.,1.); p.xy+=VERTEX.xy*vec2(2.9,2.0)*size*mix(.5,1.,o); p.z+=.10; POSITION=PROJECTION_MATRIX*p; }
void fragment(){
	float n=texture(uN,vQ*.13+s).r, n2=texture(uN,vQ*.33+s*3.+t*.05).g, r=length(vQ)+(n-.5)*.75+(n2-.5)*.45;
	vec3 c=mix(vec3(.50,.41,.28),vec3(.86,.77,.58),smoothstep(-.5,.45,-vQ.y+(n2-.5)*1.1));
	c=mix(c,vec3(.74,.80,.86)+.24*c,white);
	ALBEDO=c*(1.-.72*uNight);
	ALPHA=(1.-smoothstep(.40,.86,r))*.70*(1.-smoothstep(.20,1.,t));
}
