/* The thin smoke of a burnt place (src/bolt.gd): a burst as it is struck, then a thread that dies in half a minute. CUSTOM0: when each puff is born 0..1, three chances */
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "res://shaders/common.gdshaderinc"
instance uniform float age = 0.;
instance uniform float much = 1.;
varying vec2 v; varying float k; varying flat float q; varying float on;
void vertex(){
  vec4 a=CUSTOM0; float life=3.6, x=age/life-a.x, t=fract(x), turn=floor(x); on=step(0.,x)*exp(-max(turn,0.)*.42)*step(a.y,.35+1.4*exp(-age*.10)); k=t; q=a.y; v=VERTEX.xy;
  float h=t*(1.5+a.z*1.2)*much*2.; vec3 p=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz+vec3((a.z-.5)*.7*much+uWind.x*h*.16+sin(uTime*.9+t*6.+a.w*6.)*t*.22,.08+h,(a.w-.5)*.7*much+uWind.y*h*.16);
  vec4 c=VIEW_MATRIX*vec4(p,1.); float r=(.13+t*.62+a.z*.10)*much, s=a.w*6.28+t*1.2; VERTEX=c.xyz+vec3(mat2(vec2(cos(s),sin(s)),vec2(-sin(s),cos(s)))*VERTEX.xy*r,0.);
}
void fragment(){
  float n=texture(uN,v*.15+q).r, n2=texture(uN,v*.37+q*3.).g, r=length(v)+(n-.5)*.6+(n2-.5)*.4; if(r>.9||on<.02) discard;
  vec3 c=mix(vec3(.30,.31,.34),vec3(.62,.62,.62),smoothstep(-.4,.5,v.y+(n-.5)*.8)); c*=dot(uHemS,vec3(.3))/PI+.06+uFlash.z*.8; ALBEDO=mix(c,uFogC,k*.35); ALPHA=on*smoothstep(0.,.10,k)*(1.-smoothstep(.40,1.,k))*(1.-smoothstep(.2,.9,r))*.42;
}
