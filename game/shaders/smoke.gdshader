/* Smoke over a fire or out of a roof: soft puffs that rise, widen and go with the wind. After world.js smoke. CUSTOM0: when it is born 0..1, three chances */
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "res://shaders/common.gdshaderinc"
uniform vec3 smoke_col = vec3(.6);
instance uniform float turn = 0.;
instance uniform float much = 1.;
instance uniform float over_fire = 0.; /* a fire under it lights its foot by night */
varying vec2 v; varying float k; varying float nr; varying flat float q;
void vertex(){
  vec4 a=CUSTOM0; float t=fract(a.x+uTime*.021+turn), h=t*26.; k=t; q=a.y; v=VERTEX.xy;
  vec3 p=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz+vec3(uWind.x*h*h*.012+sin(uTime*.4+t*7.)*t*.8,h,uWind.y*h*h*.012+cos(uTime*.33+t*6.)*t*.7);
  vec4 c=VIEW_MATRIX*vec4(p,1.); float r=.28+t*2.5+a.z*.35, s=a.w*6.28+t*1.4; nr=smoothstep(1.5,7.,-c.z);
  VERTEX=c.xyz+vec3(mat2(vec2(cos(s),sin(s)),vec2(-sin(s),cos(s)))*VERTEX.xy*r,0.);
}
void fragment(){
  float n=texture(uN,v*.12+q).r, n2=texture(uN,v*.31+q*3.).g, r=length(v)+(n-.5)*.55+(n2-.5)*.35; if(r>.92) discard;
  vec3 c=mix(smoke_col*vec3(.62,.64,.70),smoke_col*.95,smoothstep(-.35,.45,v.y+v.x*-.4+(n-.5)*.9));
  c*=1.-.50*uNight; c+=vec3(.62,.25,.07)*over_fire*uNight*exp(-k*26.*.55)*(.5+n); ALBEDO=mix(c,uFogC,k*.4); ALPHA=smoothstep(0.,.05,k)*(1.-smoothstep(.45,1.,k))*.34*nr*much*(1.-smoothstep(.18,.92,r));
}
