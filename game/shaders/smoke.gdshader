/* Smoke over a fire or out of a roof: soft puffs that rise, widen and go with the wind. After world.js smoke. CUSTOM0: when it is born 0..1, three chances */
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/smoke.gdshaderinc"
uniform vec3 smoke_col = vec3(.6);
uniform float busy = 1.;           /* how many hearths are kept up at this hour (Flame.tick) */
instance uniform float turn = 0.;  /* its own chance */
instance uniform float much = 1.;
instance uniform float over_fire = 0.; /* a fire under it lights its foot by night */
varying vec2 v; varying float k; varying float nr; varying flat float q; varying flat vec3 burnt; varying float high; varying flat float far;
void vertex(){
  vec4 a=CUSTOM0, m=fireOf(turn); float gale=length(uWind);
  float tall=mix(17.,42.,m.x*.55+m.x*m.x*.45), rate=mix(.46,.95,m.y)/tall, t=fract(a.x+uTime*rate+turn), born=uTime-t/rate; /* (how fast it rises must never go by the wind: after an hour of play the least gust would throw every puff elsewhere) */
  float flat_=smoothstep(.55,.9,m.z)*(1.-smoothstep(.5,1.1,gale)), h=tall/(1.+.28*gale)*mix(t*(.68+.32*t),1.-pow(1.-t,2.1),flat_); /* in still air some of them go up to a height and lie out there */
  k=t; q=a.y; v=VERTEX.xy; high=h; burnt=burntOf(m);
  vec2 way=windsOf(m,born)*pow(t,1.25)*mix(.9,3.0,m.w)+uWind*(h*h*.012*mix(.65,1.6,m.z)+flat_*t*t*7.);
  vec3 p=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz+vec3(way.x,h,way.y);
  vec4 c=VIEW_MATRIX*vec4(p,1.); float r=(.30+t*2.8*mix(.62,1.5,m.y*.5+m.x*.5))+a.z*.35, s=a.w*6.28+t*1.4;
  far=smoothstep(90.,260.,-c.z); r=r*(1.+.25*far*t)+.35*far; /* it is what a place is found by from the sea (Robin) */
  nr=smoothstep(1.5,7.,-c.z)*letOut(m,born)*mix(keptIn(m,busy),1.,over_fire); if(nr<.01) r=0.;
  VERTEX=c.xyz+vec3(mat2(vec2(cos(s),sin(s)),vec2(-sin(s),cos(s)))*VERTEX.xy*r,0.);
}
void fragment(){
  float n=texture(uN,v*.12+q).r, n2=texture(uN,v*.31+q*3.).g, r=length(v)+(n-.5)*.55+(n2-.5)*.35; if(r>.92) discard;
  vec3 c=mix(smoke_col*vec3(.62,.64,.70),smoke_col*.95,smoothstep(-.35,.45,v.y+v.x*-.4+(n-.5)*.9))*burnt;
  c*=1.-.68*uNight; c+=vec3(.62,.25,.07)*over_fire*uNight*exp(-high*.55)*(.5+n); ALBEDO=mix(c,uFogC,k*.28);
  ALPHA=smoothstep(0.,.05,k)*(1.-smoothstep(.55,1.,k))*(.36+.12*far)*nr*much*(1.-smoothstep(.18,.92,r))*mix(1.,smoothstep(.30,.62,n+.18*n2),k*.65); /* old smoke is torn */
}
